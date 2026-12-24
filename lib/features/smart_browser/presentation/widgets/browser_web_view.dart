import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_messenger.dart';
import '../../domain/browser_url_policy.dart';
import '../../domain/models/browser_tab.dart';
import '../providers/browser_provider.dart';

final _log = Logger('SmartBrowser');

/// Settings shared by every page.
InAppWebViewSettings browserSettings() => InAppWebViewSettings(
  // Every navigation goes through [decideUrl].
  useShouldOverrideUrlLoading: true,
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

/// The page itself: the system web view plus SmartDesk's error page.
class BrowserWebView extends ConsumerStatefulWidget {
  const BrowserWebView({super.key, this.environment});

  /// WebView2 environment on Windows (see browserEngineProvider).
  final WebViewEnvironment? environment;

  @override
  ConsumerState<BrowserWebView> createState() => _BrowserWebViewState();
}

class _BrowserWebViewState extends ConsumerState<BrowserWebView> {
  InAppWebViewController? _web;
  late final Uri _initialUrl = ref.read(browserProvider).url;

  BrowserController get _page => ref.read(browserProvider.notifier);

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
    _page.failed(BrowserLoadError(url: request.url, kind: errorKindFor(error.type), detail: error.description));
  }

  /// Not failures: the operator clicked on before the page finished, a
  /// download took over the navigation, or a link was blocked above.
  static bool _isBenign(WebResourceError error) =>
      error.type == WebResourceErrorType.CANCELLED ||
      // WebKit "Frame load interrupted" (downloads, cancelled navigations).
      error.description.contains('WebKitErrorDomain, code=102');

  @override
  Widget build(BuildContext context) {
    final error = ref.watch(browserProvider.select((t) => t.error));
    return Stack(
      fit: StackFit.expand,
      children: [
        InAppWebView(
          webViewEnvironment: widget.environment,
          initialUrlRequest: URLRequest(url: WebUri.uri(_initialUrl)),
          initialSettings: browserSettings(),
          onWebViewCreated: (c) => _web = c,
          shouldOverrideUrlLoading: _onNavigate,
          onLoadStart: (_, url) => _page.loadStarted(url),
          onProgressChanged: (_, p) => _page.progressChanged(p),
          onLoadStop: (_, url) => _page.loadStopped(url),
          onTitleChanged: (_, title) => _page.titleChanged(title),
          onUpdateVisitedHistory: (_, url, _) => _page.urlChanged(url),
          onReceivedError: _onError,
          // Camera, microphone and location are refused until the browser has
          // per-site permission settings (a later phase).
          onPermissionRequest: (_, request) async =>
              PermissionResponse(resources: request.resources, action: PermissionResponseAction.DENY),
          // The page's process crashed (memory pressure): load it again.
          onWebContentProcessDidTerminate: (c) => c.reload(),
        ),
        if (error != null)
          _ErrorPage(
            error: error,
            onRetry: () => _web?.loadUrl(urlRequest: URLRequest(url: WebUri.uri(error.url))),
          ),
      ],
    );
  }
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
