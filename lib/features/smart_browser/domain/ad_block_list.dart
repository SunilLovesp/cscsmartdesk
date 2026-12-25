/// Smart Browser ad blocking: ad networks and ad trackers whose requests
/// are refused, and ad slots that are hidden. Kept short on purpose: only
/// services that exist to serve or measure ads, never sign-in, payment or
/// content services, and nothing on government sites.
library;

/// Requests to these sites (and their subdomains) are refused.
const adHosts = <String>[
  // Google ad serving and ad measurement (not Google sign-in or YouTube itself).
  'doubleclick.net',
  'googlesyndication.com',
  'googleadservices.com',
  'adservice.google.com',
  'googletagservices.com',
  'imasdk.googleapis.com',
  // Ad exchanges and networks.
  'adnxs.com',
  'adsrvr.org',
  'advertising.com',
  'amazon-adsystem.com',
  'adform.net',
  'rubiconproject.com',
  'pubmatic.com',
  'openx.net',
  'casalemedia.com',
  'indexww.com',
  'smartadserver.com',
  'yieldmo.com',
  'sharethrough.com',
  'triplelift.com',
  '33across.com',
  'teads.tv',
  'bidswitch.net',
  'contextweb.com',
  'gumgum.com',
  'criteo.com',
  'criteo.net',
  'contextual.media.net',
  'adcolony.com',
  'inmobi.com',
  'an.facebook.com',
  'ads.linkedin.com',
  'ads-twitter.com',
  'static.ads-twitter.com',
  // "Recommended for you" ad widgets.
  'taboola.com',
  'outbrain.com',
  'mgid.com',
  'revcontent.com',
  'adskeeper.com',
  'adblade.com',
  // Pop-up and redirect ad networks.
  'popads.net',
  'popcash.net',
  'propellerads.com',
  'adsterra.com',
  'onclickads.net',
  'exoclick.com',
  'zedo.com',
  // Indian ad and push-spam networks.
  'colombiaonline.com',
  'vdo.ai',
  'izooto.com',
  // Ad verification and audience tracking.
  'moatads.com',
  'adsafeprotected.com',
  'doubleverify.com',
  'scorecardresearch.com',
  'quantserve.com',
  'quantcount.com',
];

/// Ad slots hidden on pages (the boxes ads leave behind), including
/// YouTube's banner, sponsored-card and overlay ads. Video ads YouTube
/// serves with the video itself are not removed.
const adSelectors = <String>[
  'ins.adsbygoogle',
  '.adsbygoogle',
  '[id^="google_ads_iframe"]',
  '[id^="div-gpt-ad"]',
  'iframe[src*="doubleclick.net"]',
  'iframe[src*="googlesyndication.com"]',
  '.ad-slot',
  '.adslot',
  '.ad-banner',
  '.advertisement',
  '[aria-label="Advertisement"]',
  '[id^="taboola-"]',
  '.trc_related_container',
  '.OUTBRAIN',
  '.ob-widget',
  '#carbonads',
  // YouTube
  '#masthead-ad',
  'ytd-ad-slot-renderer',
  'ytd-banner-promo-renderer',
  'ytd-promoted-sparkles-web-renderer',
  'ytd-promoted-video-renderer',
  'ytd-display-ad-renderer',
  'ytd-in-feed-ad-layout-renderer',
  'ytd-statement-banner-renderer',
  '#player-ads',
  '.ytp-ad-overlay-container',
];

/// Sites where nothing is ever blocked or hidden.
bool isProtectedHost(String host) {
  final h = host.toLowerCase();
  return h.endsWith('.gov.in') || h.endsWith('.nic.in') || h == 'gov.in' || h == 'nic.in' || h.endsWith('.gov');
}

/// Whether a request to [host] is an ad request.
bool isAdHost(String host) {
  final h = host.toLowerCase();
  for (final d in adHosts) {
    if (h == d || h.endsWith('.$d')) return true;
  }
  return false;
}

/// WebKit content-rule pattern for [domain] and its subdomains. WebKit
/// patterns have no "|", so each domain is its own rule.
String adHostPattern(String domain) => '^https?://([^/]*\\.)?${domain.replaceAll('.', '\\.')}[/:]';

/// Hides [adSelectors]: a style element added when the page starts.
/// [pausedHosts]: sites where the operator paused ad blocking.
String adHidingScript(Iterable<String> pausedHosts) {
  final paused = [for (final h in pausedHosts) '"${h.replaceAll('"', '')}"'].join(',');
  final css = '${adSelectors.join(',')}{display:none!important}';
  return '''
(function () {
  var host = location.hostname.toLowerCase();
  if ([$paused].indexOf(host) >= 0) return;
  if (/(^|\\.)(gov|nic)\\.in\$/.test(host) || /\\.gov\$/.test(host)) return;
  var style = document.createElement('style');
  style.textContent = ${_jsString(css)};
  (document.head || document.documentElement).appendChild(style);
})();
''';
}

String _jsString(String s) => "'${s.replaceAll('\\', '\\\\').replaceAll("'", "\\'")}'";
