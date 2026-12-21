import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AutofillTab {
  fill('Fill a form', Icons.edit_note),
  templates('Form templates', Icons.view_list_outlined),
  browser('Browser', Icons.extension_outlined);

  const AutofillTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

@immutable
class AutofillNav {
  const AutofillNav({this.tab = AutofillTab.fill, this.customerId});
  final AutofillTab tab;

  /// Pre-selects this customer on the Fill tab.
  final String? customerId;
}

class AutofillNavController extends Notifier<AutofillNav> {
  @override
  AutofillNav build() => const AutofillNav();
  void show(AutofillTab tab) => state = AutofillNav(tab: tab, customerId: state.customerId);
  void fillFor(String customerId) => state = AutofillNav(customerId: customerId);
}

final autofillNavProvider = NotifierProvider<AutofillNavController, AutofillNav>(AutofillNavController.new);
