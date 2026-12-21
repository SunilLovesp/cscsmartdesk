import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../services/imaging/photo_pipeline.dart';
import '../../../../services/imaging/target_size_encoder.dart';
import '../../../../widgets/ui_bits.dart';
import '../../data/presets_repository.dart';
import '../../domain/image_preset.dart';
import '../../domain/output_settings.dart';
import 'crop_canvas.dart';

/// "Unverified" / "Verified 12 Dec 2026" / "Re-check" badge.
class VerificationBadge extends StatelessWidget {
  const VerificationBadge(this.preset, {super.key});
  final ImagePreset preset;

  @override
  Widget build(BuildContext context) {
    if (preset.placeholder) return const StatusPill('Not set up', tone: PillTone.neutral, icon: Icons.edit_note);
    if (!preset.isVerified) return const StatusPill('Unverified', tone: PillTone.warning, icon: Icons.help_outline);
    final date = MaterialLocalizations.of(context).formatShortDate(preset.lastVerified!);
    if (preset.isStale(DateTime.now())) {
      return StatusPill('Re-check · $date', tone: PillTone.warning, icon: Icons.history);
    }
    return StatusPill('Verified $date', tone: PillTone.success, icon: Icons.verified_outlined);
  }
}

/// Explains a preset's provenance; shown wherever a preset is applied.
class PresetProvenance extends StatelessWidget {
  const PresetProvenance(this.preset, {super.key});
  final ImagePreset preset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final warn = preset.placeholder || !preset.isVerified || preset.isStale(DateTime.now());
    final text = preset.placeholder
        ? 'This preset has no values yet. An administrator can fill it in under Presets.'
        : !preset.isVerified
        ? 'Unverified starter values. Check the portal\'s current requirements before uploading.'
        : preset.isStale(DateTime.now())
        ? 'Last verified over 6 months ago. Portal rules may have changed.'
        : 'Verified against: ${preset.source ?? 'source not recorded'}';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: warn ? c.warningContainer : c.successContainer, borderRadius: AppRadius.mdAll),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(warn ? Icons.info_outline : Icons.verified_outlined, size: 18, color: warn ? c.warning : c.success),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface)),
          ),
        ],
      ),
    );
  }
}

/// Dropdown of presets grouped by portal, with a "Custom" option (null).
class PresetPicker extends ConsumerWidget {
  const PresetPicker({super.key, required this.value, required this.onChanged, this.kinds, this.allowCustom = true});

  final ImagePreset? value;
  final ValueChanged<ImagePreset?> onChanged;

  /// Restricts the list, e.g. to photos for the sheet maker.
  final Set<PresetKind>? kinds;
  final bool allowCustom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = (ref.watch(presetsProvider).value ?? const <ImagePreset>[])
        .where((p) => kinds == null || kinds!.contains(p.kind))
        .toList();
    final selected = presets.where((p) => p.id == value?.id).firstOrNull;
    return DropdownButtonFormField<String>(
      initialValue: selected?.id ?? (allowCustom ? '' : null),
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Portal preset'),
      items: [
        if (allowCustom) const DropdownMenuItem(value: '', child: Text('Custom (no preset)')),
        for (final p in presets)
          DropdownMenuItem(
            value: p.id,
            child: Row(
              children: [
                Expanded(child: Text(p.displayName, overflow: TextOverflow.ellipsis)),
                if (!p.isVerified) Icon(Icons.help_outline, size: 14, color: context.appColors.warning),
              ],
            ),
          ),
      ],
      onChanged: (id) => onChanged(presets.where((p) => p.id == id).firstOrNull),
    );
  }
}

/// Number input that reports null when empty.
class NumberField extends StatefulWidget {
  const NumberField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.suffix,
    this.decimals = true,
    this.signed = false,
    this.hint,
  });

  final String label;
  final num? value;
  final ValueChanged<double?> onChanged;
  final String? suffix;
  final String? hint;
  final bool decimals;

  /// Allows a leading minus sign (e.g. offsets).
  final bool signed;

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  late final _controller = TextEditingController(text: _format(widget.value));

  static String _format(num? v) => v == null
      ? ''
      : (v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), ''));

  @override
  void didUpdateWidget(NumberField old) {
    super.didUpdateWidget(old);
    // Reflect outside changes (e.g. a preset was applied) unless equal.
    final parsed = double.tryParse(_controller.text);
    if (widget.value != old.value && parsed != widget.value) _controller.text = _format(widget.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    keyboardType: TextInputType.numberWithOptions(decimal: widget.decimals, signed: widget.signed),
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        RegExp(
          widget.signed ? (widget.decimals ? r'^-?[0-9.]*' : r'^-?[0-9]*') : (widget.decimals ? r'[0-9.]' : r'[0-9]'),
        ),
      ),
    ],
    decoration: InputDecoration(labelText: widget.label, suffixText: widget.suffix, hintText: widget.hint),
    onChanged: (t) => widget.onChanged(t.trim().isEmpty ? null : double.tryParse(t)),
  );
}

/// Common background colours for ID photos.
const backgroundSwatches = <(String, int)>[
  ('White', 0xFFFFFFFF),
  ('Light blue', 0xFFB9D9F5),
  ('Blue', 0xFF1E66D0),
  ('Light grey', 0xFFE5E7EB),
];

class ColorSwatchPicker extends StatelessWidget {
  const ColorSwatchPicker({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final isCustom = !backgroundSwatches.any((s) => s.$2 == value);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (name, argb) in backgroundSwatches)
          _Swatch(color: Color(argb), label: name, selected: argb == value, onTap: () => onChanged(argb)),
        _Swatch(
          color: isCustom ? Color(value) : null,
          label: 'Custom…',
          selected: isCustom,
          onTap: () async {
            final picked = await showHexColorDialog(context, value);
            if (picked != null) onChanged(picked);
          },
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.label, required this.selected, required this.onTap});
  final Color? color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color ?? scheme.surfaceContainerHigh,
            shape: BoxShape.circle,
            border: Border.all(color: selected ? scheme.primary : scheme.outline, width: selected ? 3 : 1),
          ),
          child: color == null ? Icon(Icons.colorize, size: 16, color: scheme.onSurfaceVariant) : null,
        ),
      ),
    );
  }
}

Future<int?> showHexColorDialog(BuildContext context, int initial) {
  final controller = TextEditingController(text: (initial & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase());
  return showDialog<int>(
    context: context,
    builder: (context) {
      int? parse() {
        final hex = controller.text.replaceAll('#', '').trim();
        if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
        return 0xFF000000 | int.parse(hex, radix: 16);
      }

      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Custom background colour'),
          content: SizedBox(
            width: 300,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Color(parse() ?? 0x00000000),
                    borderRadius: AppRadius.smAll,
                    border: Border.all(color: Theme.of(context).colorScheme.outline),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TextField(
                    controller: controller,
                    autofocus: true,
                    maxLength: 7,
                    decoration: const InputDecoration(labelText: 'Hex colour', prefixText: '#', counterText: ''),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: parse() == null ? null : () => Navigator.pop(context, parse()),
              child: const Text('Use colour'),
            ),
          ],
        ),
      );
    },
  );
}

/// Before/after statistics and preview for a processed image.
class ResultPanel extends StatelessWidget {
  const ResultPanel({
    super.key,
    required this.result,
    this.actions = const [],
    this.previewHeight = 220,
    this.horizontal = false,
  });

  final AsyncValue<PhotoResult>? result;
  final List<Widget> actions;
  final double previewHeight;

  /// Preview beside the stats instead of above them.
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = result;
    if (r == null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Text('The result appears here.', style: theme.textTheme.bodySmall),
      );
    }
    final value = r.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.isLoading) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
        if (r.hasError && !r.isLoading)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text('${r.error}', style: TextStyle(color: context.appColors.danger)),
          )
        else if (value != null)
          AnimatedOpacity(
            duration: AppDurations.fast,
            opacity: r.isLoading ? 0.5 : 1,
            child: _ResultBody(result: value, previewHeight: previewHeight, actions: actions, horizontal: horizontal),
          )
        else
          const Padding(
            padding: EdgeInsets.all(AppSpacing.xxl),
            child: Center(child: Text('Processing…')),
          ),
      ],
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({
    required this.result,
    required this.previewHeight,
    required this.actions,
    required this.horizontal,
  });
  final PhotoResult result;
  final double previewHeight;
  final List<Widget> actions;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = result.encoded;
    final pct = result.compressionPercent;
    final tone = switch (e.status) {
      EncodeStatus.ok => PillTone.success,
      EncodeStatus.downscaled => PillTone.info,
      _ => PillTone.danger,
    };
    final statusLabel = switch (e.status) {
      EncodeStatus.ok => 'Within limits',
      EncodeStatus.downscaled => 'Within limits (resized)',
      EncodeStatus.aboveMaximum => 'Over maximum',
      EncodeStatus.belowMinimum => 'Under minimum',
    };

    Widget stat(String label, String before, String after) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 92, child: Text(label, style: theme.textTheme.bodySmall)),
          Expanded(child: Text(before, style: theme.textTheme.bodyMedium)),
          Icon(Icons.arrow_forward, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(after, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    final preview = SizedBox(
      height: previewHeight,
      width: horizontal ? previewHeight : null,
      child: Checkerboard(
        child: Center(child: Image.memory(e.bytes, fit: BoxFit.contain, gaplessPlayback: true)),
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            StatusPill(statusLabel, tone: tone),
            const Spacer(),
            Text(
              pct >= 0 ? '${pct.toStringAsFixed(1)}% smaller' : '${(-pct).toStringAsFixed(1)}% larger',
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        stat('File size', formatKb(result.originalBytes), formatKb(e.bytes.length)),
        stat('Dimensions', '${result.originalWidth}×${result.originalHeight}', '${e.width}×${e.height} px'),
        if (e.quality != null) stat('JPEG quality', '—', '${e.quality}'),
        const SizedBox(height: AppSpacing.sm),
        Text(e.message, style: theme.textTheme.bodySmall),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: actions),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: horizontal
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                preview,
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: details),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                preview,
                const SizedBox(height: AppSpacing.md),
                details,
              ],
            ),
    );
  }
}

/// Size, DPI, format and file-size controls shared by the editor and the
/// compressor.
class OutputSettingsForm extends StatelessWidget {
  const OutputSettingsForm({super.key, required this.value, required this.onChanged, this.showAspectHint = true});

  final OutputSettings value;
  final ValueChanged<OutputSettings> onChanged;
  final bool showAspectHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = value;
    const gap = SizedBox(width: AppSpacing.sm, height: AppSpacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: NumberField(
                label: 'Width',
                value: v.width,
                onChanged: (n) => onChanged(v.copyWith(width: () => n, aspect: () => _aspect(n, v.height, v.aspect))),
              ),
            ),
            gap,
            Expanded(
              child: NumberField(
                label: 'Height',
                value: v.height,
                onChanged: (n) => onChanged(v.copyWith(height: () => n, aspect: () => _aspect(v.width, n, v.aspect))),
              ),
            ),
            gap,
            SizedBox(
              width: 100,
              child: DropdownButtonFormField<SizeUnit>(
                initialValue: v.unit,
                decoration: const InputDecoration(labelText: 'Unit'),
                items: [for (final u in SizeUnit.values) DropdownMenuItem(value: u, child: Text(u.label))],
                onChanged: (u) => onChanged(v.withUnit(u!)),
              ),
            ),
          ],
        ),
        if (v.unit != SizeUnit.px && v.widthPx != null && v.heightPx != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text('= ${v.widthPx} × ${v.heightPx} px at ${v.dpi} DPI', style: theme.textTheme.bodySmall),
          ),
        gap,
        Row(
          children: [
            Expanded(
              child: NumberField(
                label: 'DPI',
                value: v.dpi,
                decimals: false,
                onChanged: (n) => onChanged(v.copyWith(dpi: (n ?? 300).round())),
              ),
            ),
            gap,
            Expanded(
              child: SegmentedButton<OutputFormat>(
                showSelectedIcon: false,
                segments: [for (final f in OutputFormat.values) ButtonSegment(value: f, label: Text(f.label))],
                selected: {v.format},
                onSelectionChanged: (s) => onChanged(v.copyWith(format: s.first)),
              ),
            ),
          ],
        ),
        gap,
        Row(
          children: [
            Expanded(
              child: NumberField(
                label: 'Min KB',
                value: v.minKb,
                onChanged: (n) => onChanged(v.copyWith(minKb: () => n)),
              ),
            ),
            gap,
            Expanded(
              child: NumberField(
                label: 'Max KB',
                value: v.maxKb,
                onChanged: (n) => onChanged(v.copyWith(maxKb: () => n)),
              ),
            ),
            gap,
            Expanded(
              child: NumberField(
                label: 'Target KB',
                value: v.targetKb,
                onChanged: (n) => onChanged(v.copyWith(targetKb: () => n)),
              ),
            ),
          ],
        ),
        if (v.format == OutputFormat.jpeg) ...[
          gap,
          Row(
            children: [
              Text('Max JPEG quality', style: theme.textTheme.bodyMedium),
              Expanded(
                child: Slider(
                  value: v.quality.toDouble(),
                  min: 30,
                  max: 100,
                  divisions: 70,
                  label: '${v.quality}',
                  onChanged: (q) => onChanged(v.copyWith(quality: q.round())),
                ),
              ),
              SizedBox(width: 28, child: Text('${v.quality}', textAlign: TextAlign.end)),
            ],
          ),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Allow reducing dimensions'),
          subtitle: const Text(
            'Only if size limits cannot be met otherwise. Leave off when the portal needs exact pixels.',
          ),
          value: v.allowDownscale,
          onChanged: (b) => onChanged(v.copyWith(allowDownscale: b)),
        ),
        if (v.validationError != null)
          Text(v.validationError!, style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.danger)),
      ],
    );
  }

  /// Width/height define the crop aspect when both are present.
  static double? _aspect(double? w, double? h, double? fallback) =>
      w != null && h != null && w > 0 && h > 0 ? w / h : fallback;
}
