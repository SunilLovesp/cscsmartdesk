import 'package:cscsmartdesk/features/smart_browser/data/repositories/browser_settings_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/ad_block_list.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'browser_test_helpers.dart';

void main() {
  test('ad networks and their subdomains are recognised; look-alikes are not', () {
    expect(isAdHost('securepubads.g.doubleclick.net'), isTrue);
    expect(isAdHost('pagead2.googlesyndication.com'), isTrue);
    expect(isAdHost('cdn.taboola.com'), isTrue);
    expect(isAdHost('TAG.criteo.com'), isTrue);
    expect(isAdHost('notdoubleclick.net'), isFalse);
    expect(isAdHost('doubleclick.net.example.org'), isFalse);
  });

  test('sign-in, payments, YouTube itself and government sites are never on the list', () {
    for (final host in [
      'accounts.google.com',
      'www.google.com',
      'www.youtube.com',
      'i.ytimg.com',
      'rr1---sn-abc.googlevideo.com',
      'fonts.googleapis.com',
      'www.facebook.com',
      'connect.facebook.net',
      'checkout.razorpay.com',
      'secure.paytm.in',
      'web.whatsapp.com',
      'saralharyana.gov.in',
      'pmkisan.gov.in',
    ]) {
      expect(isAdHost(host), isFalse, reason: host);
    }
    expect(isProtectedHost('saralharyana.gov.in'), isTrue);
    expect(isProtectedHost('edistrict.hr.nic.in'), isTrue);
    expect(isProtectedHost('www.google.com'), isFalse);
  });

  test('every WebKit rule pattern is valid and matches only its site', () {
    for (final domain in adHosts) {
      final pattern = adHostPattern(domain);
      expect(pattern, isNot(contains('|')), reason: 'WebKit patterns have no alternation');
      final re = RegExp(pattern);
      expect(re.hasMatch('https://$domain/x.js'), isTrue, reason: domain);
      expect(re.hasMatch('https://sub.$domain:443/x'), isTrue, reason: domain);
      expect(re.hasMatch('https://evil-$domain.example.org/'), isFalse, reason: domain);
      expect(re.hasMatch('https://example.org/?u=https://$domain/'), isFalse, reason: domain);
    }
  });

  test('the hiding script skips paused and government sites', () {
    final script = adHidingScript({'example.org'});
    expect(script, contains('"example.org"'));
    expect(script, contains('ytd-ad-slot-renderer'));
    expect(script, contains('gov|nic'));
    expect(script, contains('display:none!important'));
  });

  test('settings: on by default, pausing a site is kept, and open pages follow', () async {
    final c = await browserContainer();
    addTearDown(c.dispose);
    expect(c.read(browserSettingsProvider).blockAds, isTrue);
    final tabs = c.read(browserTabsProvider.notifier);
    final front = FakePage();
    final behind = FakePage();
    tabs.attach(c.read(browserProvider).id, behind);
    final id = tabs.newTab(url: Uri.parse('https://news.example.org/'));
    tabs.attach(id, front);

    await c.read(browserSettingsProvider.notifier).setAdBlockPaused('news.example.org', paused: true);
    tabs.applyAdBlocking();
    expect(front.calls.last, 'ads on paused:news.example.org reload', reason: 'the page in front reloads');
    expect(behind.calls.last, 'ads on paused:news.example.org', reason: 'others update without reloading');

    await c.read(browserSettingsProvider.notifier).setBlockAds(false);
    tabs.applyAdBlocking();
    expect(front.calls.last, startsWith('ads off'));
    final saved = BrowserSettings.fromJson(c.read(browserSettingsProvider).toJson());
    expect(saved.blockAds, isFalse);
    expect(saved.adBlockPaused, {'news.example.org'});
  });
}
