import 'package:drift/drift.dart';

import '../../../database/app_database.dart';
import '../../crm/domain/crm_models.dart';
import '../domain/wallet_models.dart';

/// Starter accounts. Balances start at zero from the day they are created;
/// the operator enters each opening balance. UPI payments land in the bank
/// account, so it takes both modes; the UPI balance account is for entries
/// made by hand (e.g. a UPI wallet app).
/// (id, name, kind, billing modes, portal id).
const starterWallets = <(String, String, WalletKind, List<PaymentMethod>, String?)>[
  ('wallet-digitalseva', 'Digital Seva wallet', WalletKind.serviceWallet, [], 'p-digitalseva'),
  ('wallet-digipay', 'DigiPay wallet', WalletKind.aeps, [], 'p-digipay'),
  ('wallet-aeps', 'AEPS wallet', WalletKind.aeps, [], null),
  ('wallet-bank', 'Bank account', WalletKind.bank, [PaymentMethod.bank, PaymentMethod.upi], null),
  ('wallet-cash', 'Cash in hand', WalletKind.cash, [PaymentMethod.cash], null),
  ('wallet-upi', 'UPI balance', WalletKind.upi, [], null),
];

List<(WalletAccountsCompanion, String?)> walletSeedRows({DateTime? now}) {
  final at = now ?? DateTime.now();
  return [
    for (final (i, (id, name, kind, methods, portal)) in starterWallets.indexed)
      (
        WalletAccountsCompanion.insert(
          id: id,
          name: name,
          kind: kind.name,
          linkedMethods: Value(methods.map((m) => m.name).join(',')),
          openedOn: DateTime(at.year, at.month, at.day),
          sortOrder: Value(i),
          builtIn: const Value(true),
          createdAt: at,
          updatedAt: at,
        ),
        portal,
      ),
  ];
}
