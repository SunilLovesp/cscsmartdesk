import 'package:cscsmartdesk/core/constants/app_constants.dart';
import 'package:cscsmartdesk/core/providers/core_providers.dart';
import 'package:cscsmartdesk/security/app_lock_controller.dart';
import 'package:cscsmartdesk/security/secure_storage_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

void main() {
  late InMemorySecureStorage secure;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    secure = InMemorySecureStorage();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        secureStorageProvider.overrideWithValue(secure),
      ],
    );
  });
  tearDown(() => container.dispose());

  AppLockController lock() => container.read(appLockProvider.notifier);

  test('PIN validation', () {
    expect(AppLockController.isValidPin('1234'), isTrue);
    expect(AppLockController.isValidPin('123'), isFalse);
    expect(AppLockController.isValidPin('123456789'), isFalse);
    expect(AppLockController.isValidPin('12a4'), isFalse);
  });

  test('lock is a no-op without a PIN', () {
    lock().lock();
    expect(container.read(appLockProvider).locked, isFalse);
  });

  test('set PIN, lock, unlock; raw PIN is never stored', () async {
    await lock().setPin('4321');
    expect(secure.values.values, isNot(contains('4321')));
    expect(secure.values.keys, containsAll([SecureKeys.pinHash, SecureKeys.pinSalt]));

    lock().lock();
    expect(container.read(appLockProvider).locked, isTrue);
    expect(await lock().unlockWithPin('0000'), 'Incorrect PIN');
    expect(container.read(appLockProvider).locked, isTrue);
    expect(await lock().unlockWithPin('4321'), isNull);
    expect(container.read(appLockProvider).locked, isFalse);
  });

  test('locks out after repeated wrong PINs', () async {
    await lock().setPin('4321');
    lock().lock();
    for (var i = 0; i < 4; i++) {
      await lock().unlockWithPin('0000');
    }
    expect(await lock().unlockWithPin('0000'), contains('Locked for'));
    expect(container.read(appLockProvider).isLockedOut, isTrue);
    // Even the right PIN is refused during the lockout.
    expect(await lock().unlockWithPin('4321'), contains('Too many attempts'));
  });

  test('removing the PIN unlocks and clears secure storage', () async {
    await lock().setPin('4321');
    await lock().removePin();
    expect(container.read(appLockProvider).pinConfigured, isFalse);
    expect(secure.values, isEmpty);
  });
}
