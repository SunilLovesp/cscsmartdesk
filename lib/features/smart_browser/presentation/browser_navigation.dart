import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/router/app_router.dart';
import '../domain/browser_url_policy.dart';
import 'providers/browser_tabs_provider.dart';

/// Opens [url] in the Smart Browser and switches to it. Any dialog the
/// request came from (wallet, portal verification) is closed so the page
/// is not hidden behind it. Only web addresses are opened; returns false
/// for anything else.
bool showInSmartBrowser(Ref ref, Uri url) {
  if (decideUrl(url, mainFrame: true) != UrlDecision.load || url.host.isEmpty) return false;
  ref.read(browserTabsProvider.notifier).open(url);
  rootNavigatorKey.currentState?.popUntil((route) => route is! PopupRoute);
  ref.read(routerProvider).go(AppSections.smartBrowser.path);
  return true;
}
