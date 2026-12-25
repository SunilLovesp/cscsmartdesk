import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_messenger.dart';
import '../../data/repositories/browser_settings_repository.dart';
import '../../data/repositories/site_permissions_repository.dart';
import '../../domain/ad_block_list.dart';
import '../../domain/browser_url_policy.dart';
import '../../domain/models/browser_tab.dart';
import '../../services/download_service.dart';
import '../../services/native_web_views.dart';
import '../providers/browser_tabs_provider.dart';
import '../providers/downloads_provider.dart';

final _log = Logger('SmartBrowser');

/// macOS: requests to ad networks are refused, except on government sites
/// and sites where ad blocking is paused.
List<ContentBlocker> adContentBlockers(Set<String> paused) => [
  for (final domain in adHosts)
    ContentBlocker(
      trigger: ContentBlockerTrigger(
        urlFilter: adHostPattern(domain),
        unlessDomain: ['*gov.in', '*nic.in', for (final h in paused) '*$h'],
      ),
      action: ContentBlockerAction(type: ContentBlockerActionType.BLOCK),
    ),
];

/// The script that hides ad slots, as a user script.
UserScript adHidingUserScript(Set<String> paused) => UserScript(
  groupName: 'smartdesk-adblock',
  source: adHidingScript(paused),
  injectionTime: UserScriptInjectionTime.AT_DOCUMENT_END,
  forMainFrameOnly: true,
);

/// What Safari 18 on macOS sends (Apple keeps the macOS version at 10_15_7).
const safariUserAgent =
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Safari/605.1.15';

/// Settings for a page; [private] keeps its cookies and site data in
/// memory, apart from other tabs, dropped when it closes.
InAppWebViewSettings browserSettings({bool private = false, bool blockAds = false, Set<String> paused = const {}}) =>
    InAppWebViewSettings(
      incognito: private,
      // Ad blocking: WebKit content rules (macOS); request checks (Windows).
      contentBlockers: defaultTargetPlatform == TargetPlatform.macOS && blockAds ? adContentBlockers(paused) : null,
      useShouldInterceptRequest: defaultTargetPlatform == TargetPlatform.windows && blockAds,
      // macOS: identify as Safari. WKWebView's own name lacks the Safari part,
      // and sites such as WhatsApp Web then refuse it ("works with Safari 15+").
      userAgent: defaultTargetPlatform == TargetPlatform.macOS ? safariUserAgent : null,
      // Every navigation goes through [decideUrl].
      useShouldOverrideUrlLoading: true,
      // Files go to Downloads and the Document Studio (see onDownloadStarting).
      useOnDownloadStart: true,
      // Pop-ups only from a click, never opened by a script on its own.
      javaScriptCanOpenWindowsAutomatically: false,
      mediaPlaybackRequiresUserGesture: true,
      allowsBackForwardNavigationGestures: true,
      // Web Inspector only in debug builds.
      isInspectable: kDebugMode,
      // WebView2: SmartDesk shows its own error page, and never saves
      // passwords or form entries (Aadhaar numbers, OTPs) in the profile.
      disableDefaultErrorPage: true,
      generalAutofillEnabled: false,
      passwordAutosaveEnabled: false,
    );

/// One tab's page: the system web view plus SmartDesk's error page. Each
/// tab has its own, so each keeps its own history.
class BrowserWebView extends ConsumerStatefulWidget {
  const BrowserWebView({super.key, required this.tabId, this.environment});

  final String tabId;

  /// WebView2 environment on Windows (see browserEngineProvider).
  final WebViewEnvironment? environment;

  @override
  ConsumerState<BrowserWebView> createState() => _BrowserWebViewState();
}

/// The toolbar's commands, carried out by the web view.
class _WebPageCommands implements PageCommands {
  _WebPageCommands(this._web, this._find);
  final InAppWebViewController _web;
  final FindInteractionController _find;

  @override
  Future<void> findAll(String text) => _find.findAll(find: text);
  @override
  Future<void> findNext({bool forward = true}) => _find.findNext(forward: forward);
  @override
  Future<void> clearFind() => _find.clearMatches();
  @override
  Future<void> setZoom(double zoom) => _web.setSettings(settings: InAppWebViewSettings(pageZoom: zoom));
  @override
  Future<Uint8List?> createPdf() => _web.createPdf();
  @override
  Future<void> printPage() async {
    await _web.printCurrentPage();
  }

  @override
  Future<Object?> evaluate(String js) => _web.evaluateJavascript(source: js);

  @override
  Future<void> applyAdBlocking({required bool on, required Set<String> paused, bool reload = false}) async {
    await _web.setSettings(
      settings: InAppWebViewSettings(
        contentBlockers: defaultTargetPlatform == TargetPlatform.macOS ? (on ? adContentBlockers(paused) : []) : null,
        useShouldInterceptRequest: defaultTargetPlatform == TargetPlatform.windows ? on : null,
      ),
    );
    await _web.removeUserScriptsByGroupName(groupName: 'smartdesk-adblock');
    if (on) await _web.addUserScript(userScript: adHidingUserScript(paused));
    if (reload) await _web.reload();
  }

  /// Builds the files in the page; then drops them on WhatsApp's open chat
  /// (its own drop handling shows the send preview), or puts them in the
  /// page's upload field (the focused one, else the only one) and fires the
  /// events a real choice fires.
  static const _attachJs = r'''
const dt = new DataTransfer();
for (const f of files) {
  const bin = atob(f.data);
  const bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  dt.items.add(new File([bytes], f.name, {type: f.type}));
}
if (whatsapp) {
  const main = document.querySelector('#main');
  if (!main) return 'no-chat';
  for (const type of ['dragenter', 'dragover', 'drop']) {
    main.dispatchEvent(new DragEvent(type, {bubbles: true, cancelable: true, composed: true, dataTransfer: dt}));
  }
  return 'dropped';
}
const shown = (el) => !!(el.offsetWidth || el.offsetHeight || el.getClientRects().length);
const inputs = [...document.querySelectorAll('input[type=file]')].filter((i) => !i.disabled);
let input = document.activeElement && document.activeElement.type === 'file' ? document.activeElement : null;
if (!input) {
  const visible = inputs.filter(shown);
  input = visible.length === 1 ? visible[0] : (inputs.length === 1 ? inputs[0] : null);
}
if (!input) return inputs.length ? 'many-inputs' : 'no-input';
if (!input.multiple && dt.files.length > 1) return 'single-only';
input.files = dt.files;
input.dispatchEvent(new Event('input', {bubbles: true}));
input.dispatchEvent(new Event('change', {bubbles: true}));
return 'set:' + dt.files.length;
''';

  @override
  Future<String?> attachFiles(List<AttachedFile> files, {required bool whatsapp}) async {
    try {
      final result = await _web.callAsyncJavaScript(
        functionBody: _attachJs,
        arguments: {
          'whatsapp': whatsapp,
          'files': [
            for (final f in files) {'name': f.name, 'type': f.mimeType, 'data': base64.encode(f.bytes)},
          ],
        },
      );
      if (result?.error != null) _log.info('Attach failed in page: ${result!.error}');
      final value = result?.value;
      return value is String ? value : null;
    } catch (e) {
      _log.info('Attach failed: $e');
      return null;
    }
  }

  @override
  Future<void> load(Uri url) => _web.loadUrl(urlRequest: URLRequest(url: WebUri.uri(url)));
  @override
  Future<void> goBack() => _web.goBack();
  @override
  Future<void> goForward() => _web.goForward();
  @override
  Future<void> reload() => _web.reload();
  @override
  Future<void> stopLoading() => _web.stopLoading();
  @override
  Future<void> releaseFocus() async {
    try {
      await _web.clearFocus();
    } catch (_) {
      // Not supported everywhere; focus then moves on the next click.
    }
  }

  /// Reads the file in the page (with its sign-in) and hands it over as a
  /// data URL.
  static const _fetchJs = '''
const r = await fetch(url, {credentials: 'include'});
if (!r.ok) throw new Error('HTTP ' + r.status);
const b = await r.blob();
const data = await new Promise((resolve, reject) => {
  const f = new FileReader();
  f.onload = () => resolve(f.result);
  f.onerror = () => reject(f.error);
  f.readAsDataURL(b);
});
return {data: data, type: b.type};
''';

  @override
  Future<({Uint8List bytes, String? mimeType})?> fetchInPage(Uri url) async {
    try {
      final result = await _web.callAsyncJavaScript(functionBody: _fetchJs, arguments: {'url': url.toString()});
      final value = result?.value;
      if (result?.error != null || value is! Map || value['data'] is! String) {
        _log.info('Page could not fetch ${url.scheme}: ${result?.error}');
        return null;
      }
      final decoded = decodeDataUrlString(value['data'] as String);
      final type = value['type'];
      return (bytes: decoded.bytes, mimeType: type is String && type.isNotEmpty ? type : decoded.mimeType);
    } catch (e) {
      _log.info('Page fetch failed: $e');
      return null;
    }
  }

  @override
  Future<Map<String, String>> requestHeaders(Uri url) async {
    final headers = <String, String>{};
    try {
      final cookies = await CookieManager.instance().getCookies(url: WebUri.uri(url), webViewController: _web);
      if (cookies.isNotEmpty) headers['Cookie'] = [for (final c in cookies) '${c.name}=${c.value}'].join('; ');
      final agent = await _web.evaluateJavascript(source: 'navigator.userAgent');
      if (agent is String && agent.isNotEmpty) headers['User-Agent'] = agent;
      final page = await _web.getUrl();
      if (page != null && (page.scheme == 'https' || page.scheme == 'http')) headers['Referer'] = page.toString();
    } catch (e) {
      _log.fine('Some download headers unavailable: $e');
    }
    return headers;
  }
}

class _BrowserWebViewState extends ConsumerState<BrowserWebView> {
  _WebPageCommands? _commands;
  late final BrowserTabsController _tabs = ref.read(browserTabsProvider.notifier);
  late final BrowserTab _initial = ref.read(browserTabProvider(widget.tabId))!;

  String get _id => widget.tabId;

  late final FindInteractionController _find = FindInteractionController(
    onFindResultReceived: (_, active, matches, done) {
      if (mounted) _tabs.findResult(_id, active: matches == 0 ? 0 : active + 1, matches: matches);
    },
  );

  /// Ad-blocking settings when this page was created.
  late final BrowserSettings _ads = ref.read(browserSettingsProvider);

  /// Windows: refuses requests to ad networks (macOS uses content rules).
  WebResourceResponse? _onRequest(InAppWebViewController c, WebResourceRequest request) {
    final settings = ref.read(browserSettingsProvider);
    if (!settings.blockAds || !isAdHost(request.url.host)) return null;
    final page = ref.read(browserTabProvider(_id))?.url.host ?? '';
    if (isProtectedHost(page) || settings.adBlockPaused.contains(page)) return null;
    return WebResourceResponse(statusCode: 403, reasonPhrase: 'Blocked', contentType: 'text/plain', data: Uint8List(0));
  }

  void _created(InAppWebViewController c) {
    _tabs.attach(_id, _commands = _WebPageCommands(c, _find));
    final zoom = ref.read(browserTabProvider(_id))?.zoom ?? 1.0;
    if (zoom != 1.0) _commands!.setZoom(zoom);
    // A new native view starts visible: match the browser's current state.
    NativeWebViews.sync(ref.read(webViewsVisibleProvider));
    // An address set between the first frame and now.
    final tab = ref.read(browserTabProvider(_id));
    if (tab != null && tab.loadRequest != _initial.loadRequest) _commands!.load(tab.url);
  }

  @override
  void dispose() {
    final commands = _commands;
    if (commands != null) _tabs.detach(_id, commands);
    super.dispose();
  }

  Future<void> _refreshHistory(InAppWebViewController c) async {
    try {
      final back = await c.canGoBack();
      final forward = await c.canGoForward();
      if (mounted) _tabs.historyChanged(_id, canGoBack: back, canGoForward: forward);
    } catch (e) {
      _log.fine('History state unavailable: $e');
    }
  }

  Future<void> _loadFavicon(InAppWebViewController c, Uri? pageUrl) async {
    if (pageUrl == null || !(pageUrl.scheme == 'https' || pageUrl.scheme == 'http')) return;
    try {
      final icons = await c.getFavicons();
      if (!mounted || ref.read(browserTabProvider(_id))?.url.host != pageUrl.host) return;
      _tabs.faviconChanged(_id, pickFavicon([for (final f in icons) (url: f.url, width: f.width)]));
    } catch (e) {
      _log.fine('No favicon for ${pageUrl.host}: $e');
    }
  }

  Future<NavigationActionPolicy> _onNavigate(InAppWebViewController c, NavigationAction action) async {
    final uri = action.request.url;
    if (uri == null) return NavigationActionPolicy.ALLOW;
    final mainFrame = action.isForMainFrame;
    switch (decideUrl(uri, mainFrame: mainFrame)) {
      case UrlDecision.load:
        return NavigationActionPolicy.ALLOW;
      case UrlDecision.askExternal:
        await _askOpenExternally(uri);
        return NavigationActionPolicy.CANCEL;
      case UrlDecision.block:
        _log.info('Blocked navigation to ${uri.scheme}: (main frame: $mainFrame)');
        if (mainFrame) showAppMessage('Blocked a "${uri.scheme}:" link for your safety.', error: true);
        return NavigationActionPolicy.CANCEL;
    }
  }

  /// A file the page wants to download: saved in Downloads and, if it is a
  /// PDF or image, added to the Document Studio. On Windows WebView2 saves
  /// it itself (to the path SmartDesk picks); on macOS the web view hands
  /// it over and SmartDesk fetches it with the page's sign-in.
  Future<DownloadStartResponse?> _onDownload(InAppWebViewController c, DownloadStartRequest req) async {
    final r = (
      url: Uri.parse(req.url.toString()),
      suggestedName: req.suggestedFilename,
      mimeType: req.mimeType,
      contentDisposition: req.contentDisposition,
      contentLength: req.contentLength,
    );
    final downloads = ref.read(downloadsProvider.notifier);
    final private = ref.read(browserTabProvider(_id))?.private ?? false;
    if (defaultTargetPlatform == TargetPlatform.windows) {
      return DownloadStartResponse(
        handled: true,
        resultFilePath: await downloads.nativeDownloadPath(r, private: private),
      );
    }
    final page = _commands;
    if (page != null) unawaited(downloads.downloadFromPage(r, page, private: private));
    return DownloadStartResponse(handled: true, action: DownloadStartResponseAction.CANCEL);
  }

  /// Camera and microphone: the remembered answer for the site, or ask.
  /// Location and other device access are always refused.
  Future<PermissionResponse> _onPermission(InAppWebViewController c, PermissionRequest request) async {
    PermissionResponse answer(bool allow) => PermissionResponse(
      resources: request.resources,
      action: allow ? PermissionResponseAction.GRANT : PermissionResponseAction.DENY,
    );
    final wanted = <SitePermission>{};
    for (final r in request.resources) {
      if (r == PermissionResourceType.CAMERA) {
        wanted.add(SitePermission.camera);
      } else if (r == PermissionResourceType.MICROPHONE) {
        wanted.add(SitePermission.microphone);
      } else {
        _log.info('Refused ${r.toNativeValue()} for ${request.origin.host}');
        return answer(false);
      }
    }
    if (wanted.isEmpty) return answer(false);
    final host = request.origin.host;
    final rules = ref.read(sitePermissionsProvider.notifier);
    final known = [for (final p in wanted) rules.decision(host, p)];
    if (known.contains(false)) return answer(false);
    if (known.every((d) => d == true)) return answer(true);
    if (!mounted) return answer(false);
    final private = ref.read(browserTabProvider(_id))?.private ?? false;
    final choice = await showSitePermissionDialog(context, host: host, wanted: wanted, canRemember: !private);
    if (choice == null) return answer(false);
    if (choice.remember) {
      for (final p in wanted) {
        await rules.remember(host, p, allowed: choice.allow);
      }
    }
    return answer(choice.allow);
  }

  /// A link with target="_blank", window.open() or "Open link in new
  /// window": a new tab that takes over the engine's new window, so the
  /// page and its pop-up stay connected (sign-in and payment windows).
  Future<bool> _onCreateWindow(InAppWebViewController c, CreateWindowAction action) async {
    final url = action.request.url;
    if (url != null && url.toString() != 'about:blank' && decideUrl(url, mainFrame: true) != UrlDecision.load) {
      // Let the normal checks (block / ask) handle it in this tab.
      return false;
    }
    _tabs.openPopup(fromId: _id, windowId: action.windowId, url: url);
    return true;
  }

  Future<void> _askOpenExternally(Uri uri) async {
    final app = switch (uri.scheme.toLowerCase()) {
      'mailto' => 'your email app',
      'tel' => 'your phone app',
      _ => 'another app',
    };
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Open in another app?'),
        content: Text('This page wants to open $app:\n${uri.toString()}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Open')),
        ],
      ),
    );
    if (open == true && !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      showAppMessage('No app on this computer can open this link.', error: true);
    }
  }

  void _onError(InAppWebViewController c, WebResourceRequest request, WebResourceError error) {
    // Iframes and images failing is the page's business, not a failed page.
    if (request.isForMainFrame == false || _isBenign(error)) return;
    _log.warning('Load failed: ${error.type} ${error.description} (${request.url.host})');
    _tabs.failed(_id, BrowserLoadError(url: request.url, kind: errorKindFor(error.type), detail: error.description));
  }

  /// Not failures: the operator clicked on before the page finished, a
  /// download took over the navigation, or a link was blocked above.
  static bool _isBenign(WebResourceError error) =>
      error.type == WebResourceErrorType.CANCELLED ||
      // WebKit "Frame load interrupted" (downloads, cancelled navigations).
      error.description.contains('WebKitErrorDomain, code=102');

  @override
  Widget build(BuildContext context) {
    final error = ref.watch(browserTabProvider(_id).select((t) => t?.error));
    // An address set while this tab's page exists (a retry, a typed address
    // before the page was ready).
    ref.listen(browserTabProvider(_id).select((t) => t?.loadRequest), (_, _) {
      final tab = ref.read(browserTabProvider(_id));
      if (tab != null) _commands?.load(tab.url);
    });
    final windowId = _initial.windowId;
    return Stack(
      fit: StackFit.expand,
      children: [
        InAppWebView(
          webViewEnvironment: widget.environment,
          // A pop-up takes over the engine's window; otherwise start at the tab's address.
          windowId: windowId,
          initialUrlRequest: windowId == null ? URLRequest(url: WebUri.uri(_initial.url)) : null,
          initialSettings: browserSettings(
            private: _initial.private,
            blockAds: _ads.blockAds,
            paused: _ads.adBlockPaused,
          ),
          initialUserScripts: UnmodifiableListView([if (_ads.blockAds) adHidingUserScript(_ads.adBlockPaused)]),
          shouldInterceptRequest: _onRequest,
          findInteractionController: _find,
          onWebViewCreated: _created,
          shouldOverrideUrlLoading: _onNavigate,
          onCreateWindow: _onCreateWindow,
          onDownloadStarting: _onDownload,
          onCloseWindow: (_) => _tabs.closeTab(_id),
          onLoadStart: (_, url) => _tabs.loadStarted(_id, url),
          onProgressChanged: (_, p) => _tabs.progressChanged(_id, p),
          onLoadStop: (c, url) {
            _tabs.loadStopped(_id, url);
            _refreshHistory(c);
            _loadFavicon(c, url);
          },
          onTitleChanged: (_, title) => _tabs.titleChanged(_id, title),
          onUpdateVisitedHistory: (c, url, _) {
            _tabs.urlChanged(_id, url);
            _refreshHistory(c);
          },
          onReceivedError: _onError,
          onPermissionRequest: _onPermission,
          // The page's process crashed (memory pressure): load it again.
          onWebContentProcessDidTerminate: (c) => c.reload(),
        ),
        if (error != null) _ErrorPage(error: error, onRetry: () => _tabs.reloadTab(_id)),
      ],
    );
  }
}

/// The icon closest to 32 px (crisp in the 16 px tab at 2x), else the first.
Uri? pickFavicon(List<({Uri url, int? width})> icons) {
  if (icons.isEmpty) return null;
  final sized = icons.where((i) => i.width != null).toList()
    ..sort((a, b) => (a.width! - 32).abs().compareTo((b.width! - 32).abs()));
  return (sized.isNotEmpty ? sized.first : icons.first).url;
}

/// Maps the engine's error to what the operator is told.
BrowserErrorKind errorKindFor(WebResourceErrorType type) {
  if (type == WebResourceErrorType.NOT_CONNECTED_TO_INTERNET ||
      type == WebResourceErrorType.NETWORK_CONNECTION_LOST ||
      type == WebResourceErrorType.INTERNATIONAL_ROAMING_OFF ||
      type == WebResourceErrorType.DATA_NOT_ALLOWED) {
    return BrowserErrorKind.offline;
  }
  if (type == WebResourceErrorType.HOST_LOOKUP) return BrowserErrorKind.hostNotFound;
  if (type == WebResourceErrorType.TIMEOUT) return BrowserErrorKind.timeout;
  if (type == WebResourceErrorType.SERVER_CERTIFICATE_UNTRUSTED ||
      type == WebResourceErrorType.SERVER_CERTIFICATE_REVOKED ||
      type == WebResourceErrorType.TLS_CERTIFICATE_GENERIC_ERROR ||
      type == WebResourceErrorType.FAILED_SSL_HANDSHAKE ||
      type == WebResourceErrorType.SECURE_CONNECTION_FAILED) {
    return BrowserErrorKind.certificate;
  }
  if (type == WebResourceErrorType.CANNOT_CONNECT_TO_HOST ||
      type == WebResourceErrorType.SERVER_UNREACHABLE ||
      type == WebResourceErrorType.CONNECTION_ABORTED ||
      type == WebResourceErrorType.RESET) {
    return BrowserErrorKind.unreachable;
  }
  return BrowserErrorKind.other;
}

class _ErrorPage extends StatelessWidget {
  const _ErrorPage({required this.error, required this.onRetry});

  final BrowserLoadError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return ColoredBox(
      color: theme.colorScheme.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  error.kind == BrowserErrorKind.certificate ? Icons.gpp_bad_outlined : Icons.cloud_off_outlined,
                  size: 48,
                  color: error.kind == BrowserErrorKind.certificate ? theme.colorScheme.error : muted,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(error.kind.title, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Text(error.kind.advice, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.md),
                SelectableText(error.url.toString(), style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                if (error.detail.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(error.detail, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                ],
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks whether [host] may use the camera / microphone. Null if dismissed.
Future<({bool allow, bool remember})?> showSitePermissionDialog(
  BuildContext context, {
  required String host,
  required Set<SitePermission> wanted,
  required bool canRemember,
}) {
  var remember = canRemember;
  final what = wanted.map((p) => p.label.toLowerCase()).join(' and ');
  return showDialog<({bool allow, bool remember})>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        icon: Icon(wanted.contains(SitePermission.camera) ? Icons.videocam_outlined : Icons.mic_none_rounded),
        title: Text('Allow $host to use your $what?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Only allow sites you trust, such as an official portal asking for a live photo.'),
            if (canRemember)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: remember,
                onChanged: (v) => setState(() => remember = v ?? false),
                title: const Text('Remember for this site'),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, (allow: false, remember: remember)),
            child: const Text('Block'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (allow: true, remember: remember)),
            child: const Text('Allow'),
          ),
        ],
      ),
    ),
  );
}
