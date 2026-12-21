import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';

PillTone statusTone(ApplicationStatus s) => switch (s) {
  ApplicationStatus.draft => PillTone.neutral,
  ApplicationStatus.pending => PillTone.warning,
  ApplicationStatus.submitted || ApplicationStatus.underReview => PillTone.info,
  ApplicationStatus.approved || ApplicationStatus.delivered => PillTone.success,
  ApplicationStatus.rejected || ApplicationStatus.cancelled => PillTone.danger,
};

IconData statusIcon(ApplicationStatus s) => switch (s) {
  ApplicationStatus.draft => Icons.edit_note,
  ApplicationStatus.pending => Icons.hourglass_empty,
  ApplicationStatus.submitted => Icons.send_outlined,
  ApplicationStatus.underReview => Icons.manage_search,
  ApplicationStatus.approved => Icons.verified_outlined,
  ApplicationStatus.rejected => Icons.block,
  ApplicationStatus.delivered => Icons.task_alt,
  ApplicationStatus.cancelled => Icons.cancel_outlined,
};

Color? statusColor(BuildContext context, ApplicationStatus s) {
  final c = context.appColors;
  final scheme = Theme.of(context).colorScheme;
  return switch (statusTone(s)) {
    PillTone.success => c.success,
    PillTone.warning => c.warning,
    PillTone.danger => scheme.error,
    PillTone.info => scheme.primary,
    PillTone.neutral => scheme.onSurfaceVariant,
  };
}

PillTone paymentTone(PaymentStatus s) => switch (s) {
  PaymentStatus.noCharge => PillTone.neutral,
  PaymentStatus.unpaid => PillTone.danger,
  PaymentStatus.partlyPaid => PillTone.warning,
  PaymentStatus.paid => PillTone.success,
};
