import 'package:flutter/material.dart';

import '../../crm/domain/crm_models.dart';

/// What kind of account a balance is kept for.
enum WalletKind {
  serviceWallet('Portal wallet', Icons.account_balance_wallet_outlined),
  aeps('AEPS wallet', Icons.fingerprint),
  bank('Bank account', Icons.account_balance_outlined),
  upi('UPI', Icons.qr_code_2),
  cash('Cash in hand', Icons.payments_outlined),
  other('Other', Icons.savings_outlined);

  const WalletKind(this.label, this.icon);
  final String label;
  final IconData icon;

  static WalletKind parse(String name) => values.firstWhere((k) => k.name == name, orElse: () => other);
}

enum WalletEntryKind {
  deposit('Deposit'),
  withdrawal('Withdrawal'),
  transfer('Transfer'),
  adjustment('Adjustment');

  const WalletEntryKind(this.label);
  final String label;

  static WalletEntryKind parse(String name) => values.firstWhere((k) => k.name == name, orElse: () => adjustment);
}

/// Why money went in or out. [inbound] null: any direction.
enum WalletPurpose {
  topUp('Top-up / load', true),
  commission('Commission received', true),
  refund('Refund or reversal', true),
  settlement('Settlement received', true),
  servicePayment('Service / government fee paid', false),
  charges('Charges and fees', false),
  cashPaidOut('Cash paid to a customer', false),
  other('Other', null);

  const WalletPurpose(this.label, this.inbound);
  final String label;
  final bool? inbound;

  static WalletPurpose parse(String name) => values.firstWhere((p) => p.name == name, orElse: () => other);

  static List<WalletPurpose> forKind(WalletEntryKind kind) => switch (kind) {
    WalletEntryKind.deposit => [
      for (final p in values)
        if (p.inbound != false) p,
    ],
    WalletEntryKind.withdrawal => [
      for (final p in values)
        if (p.inbound != true) p,
    ],
    _ => const [other],
  };
}

@immutable
class WalletAccount {
  const WalletAccount({
    required this.id,
    required this.name,
    required this.kind,
    required this.openedOn,
    this.linkedMethods = const [],
    this.portalId,
    this.openingPaise = 0,
    this.notes = '',
    this.archived = false,
    this.sortOrder = 0,
    this.builtIn = false,
  });

  final String id;
  final String name;
  final WalletKind kind;

  /// Billing payments received and expenses paid these ways count here
  /// (e.g. bank transfer and UPI for a bank account that receives UPI).
  final List<PaymentMethod> linkedMethods;
  final String? portalId;
  final int openingPaise;

  /// Movements from this moment on make up the balance.
  final DateTime openedOn;
  final String notes;
  final bool archived;
  final int sortOrder;
  final bool builtIn;

  /// The cash drawer: its balance comes from the Cashbook (opening, counts).
  bool get followsCashbook => linkedMethods.contains(PaymentMethod.cash);

  bool takes(PaymentMethod m) => linkedMethods.contains(m);

  /// "Bank transfer + UPI".
  String get linkedLabel => linkedMethods.map((m) => m.label).join(' + ');

  WalletAccount copyWith({
    String? name,
    WalletKind? kind,
    List<PaymentMethod>? linkedMethods,
    String? Function()? portalId,
    int? openingPaise,
    DateTime? openedOn,
    String? notes,
    bool? archived,
    int? sortOrder,
  }) => WalletAccount(
    id: id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    linkedMethods: linkedMethods ?? this.linkedMethods,
    portalId: portalId == null ? this.portalId : portalId(),
    openingPaise: openingPaise ?? this.openingPaise,
    openedOn: openedOn ?? this.openedOn,
    notes: notes ?? this.notes,
    archived: archived ?? this.archived,
    sortOrder: sortOrder ?? this.sortOrder,
    builtIn: builtIn,
  );
}

@immutable
class WalletEntry {
  const WalletEntry({
    required this.id,
    required this.accountId,
    required this.kind,
    required this.amountPaise,
    required this.at,
    this.toAccountId,
    this.purpose = WalletPurpose.other,
    this.reference = '',
    this.note = '',
  });

  final String id;
  final String accountId;
  final String? toAccountId;
  final WalletEntryKind kind;
  final WalletPurpose purpose;

  /// Positive; adjustments carry their sign.
  final int amountPaise;
  final DateTime at;
  final String reference;
  final String note;

  /// The effect on [account].
  int effectOn(String account) => switch (kind) {
    WalletEntryKind.deposit => amountPaise,
    WalletEntryKind.withdrawal => -amountPaise,
    WalletEntryKind.adjustment => amountPaise,
    WalletEntryKind.transfer => account == toAccountId ? amountPaise : -amountPaise,
  };
}

/// A manual reconciliation.
@immutable
class WalletCheck {
  const WalletCheck({
    required this.id,
    required this.accountId,
    required this.at,
    required this.bookPaise,
    required this.actualPaise,
    this.note = '',
    this.adjustmentId,
  });

  final String id;
  final String accountId;
  final DateTime at;

  /// Balance in the records at [at].
  final int bookPaise;

  /// Balance seen on the portal, statement or counted.
  final int actualPaise;
  final String note;
  final String? adjustmentId;

  /// Actual minus records: negative means less money than recorded.
  int get differencePaise => actualPaise - bookPaise;
  bool get matched => differencePaise == 0;
  bool get adjusted => adjustmentId != null;
}

/// How a statement line moves the balance.
enum MovementBucket {
  deposit('Deposits'),
  withdrawal('Withdrawals'),
  transferIn('Transfers in'),
  transferOut('Transfers out'),
  adjustment('Adjustments');

  const MovementBucket(this.label);
  final String label;
}

enum MovementSource { entry, payment, expense, cashbook }

/// One line of an account statement.
@immutable
class WalletMovement {
  const WalletMovement({
    required this.at,
    required this.amountPaise,
    required this.bucket,
    required this.source,
    required this.title,
    this.detail = '',
    this.entry,
    this.expenseId,
  });

  final DateTime at;

  /// Signed effect on the account.
  final int amountPaise;
  final MovementBucket bucket;
  final MovementSource source;
  final String title;
  final String detail;

  /// Set for lines entered in the wallet module (editable there).
  final WalletEntry? entry;

  /// Set for lines that come from the Cashbook's money out.
  final String? expenseId;
}

@immutable
class WalletStatement {
  const WalletStatement({
    required this.account,
    required this.from,
    required this.to,
    required this.openingPaise,
    required this.movements,
  });

  final WalletAccount account;
  final DateTime from;

  /// Exclusive.
  final DateTime to;
  final int openingPaise;

  /// Oldest first.
  final List<WalletMovement> movements;

  int total(MovementBucket b) => movements.where((m) => m.bucket == b).fold(0, (s, m) => s + m.amountPaise);
  int get closingPaise => movements.fold(openingPaise, (s, m) => s + m.amountPaise);

  /// Balance after each movement, in order.
  List<int> get runningBalances {
    var b = openingPaise;
    return [for (final m in movements) b += m.amountPaise];
  }
}

/// An account with its balance now and its last reconciliation.
@immutable
class AccountBalance {
  const AccountBalance(this.account, this.balancePaise, this.lastCheck);
  final WalletAccount account;
  final int balancePaise;
  final WalletCheck? lastCheck;
}
