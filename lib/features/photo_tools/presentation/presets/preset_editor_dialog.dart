import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/image_preset.dart';
import '../widgets/photo_widgets.dart';

/// Create or edit a preset. Returns the saved preset, or null if cancelled.
///
/// Verification is explicit: the administrator ticks "I checked these values
/// today" to stamp the date. Changing any requirement without ticking it
/// clears an earlier verification, because the old check no longer applies.
Future<ImagePreset?> showPresetEditor(BuildContext context, {ImagePreset? preset}) => showDialog<ImagePreset>(
  context: context,
  builder: (_) => _PresetEditor(original: preset),
);

class _PresetEditor extends StatefulWidget {
  const _PresetEditor({this.original});
  final ImagePreset? original;

  @override
  State<_PresetEditor> createState() => _PresetEditorState();
}

class _PresetEditorState extends State<_PresetEditor> {
  late ImagePreset _p = widget.original ?? ImagePreset(id: const Uuid().v4(), portal: '', name: '');
  late final _portal = TextEditingController(text: _p.portal);
  late final _name = TextEditingController(text: _p.name);
  late final _source = TextEditingController(text: _p.source ?? '');
  late final _notes = TextEditingController(text: _p.notes ?? '');
  late final _verifiedBy = TextEditingController(text: _p.verifiedBy ?? '');
  bool _verifyNow = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_portal, _name, _source, _notes, _verifiedBy]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The values that define the requirement (not the bookkeeping).
  static List<Object?> _spec(ImagePreset p) => [
    p.width,
    p.height,
    p.unit,
    p.dpi,
    p.aspectWidth,
    p.aspectHeight,
    p.format,
    p.maxKb,
    p.minKb, //
    p.jpegQuality, p.backgroundColor, p.cropPosition, p.kind, p.headMinPercent, p.headMaxPercent,
  ];

  void _save() {
    if (_portal.text.trim().isEmpty || _name.text.trim().isEmpty) {
      return setState(() => _error = 'Portal and name are required');
    }
    if (_p.minKb != null && _p.maxKb != null && _p.minKb! > _p.maxKb!) {
      return setState(() => _error = 'Minimum KB is larger than maximum KB');
    }
    if ((_p.headMinPercent == null) != (_p.headMaxPercent == null)) {
      return setState(() => _error = 'Enter both head-size percentages, or neither');
    }
    if (_p.headMinPercent != null &&
        (_p.headMinPercent! <= 0 || _p.headMaxPercent! > 100 || _p.headMinPercent! >= _p.headMaxPercent!)) {
      return setState(() => _error = 'Head size: minimum must be below maximum, between 0 and 100%');
    }
    if ((_p.width == null) != (_p.height == null)) {
      return setState(() => _error = 'Enter both width and height, or neither');
    }
    if (_verifyNow && _source.text.trim().isEmpty) {
      return setState(() => _error = 'Record the source (link or notice) you verified against');
    }
    final specChanged = widget.original != null && !_listEquals(_spec(widget.original!), _spec(_p));
    String? text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final hasValues = _p.width != null || _p.maxKb != null || _p.minKb != null;
    Navigator.pop(
      context,
      _p.copyWith(
        portal: _portal.text.trim(),
        name: _name.text.trim(),
        source: text(_source),
        notes: text(_notes),
        verifiedBy: _verifyNow ? text(_verifiedBy) : (specChanged ? null : _p.verifiedBy),
        lastVerified: _verifyNow ? DateTime.now() : (specChanged ? null : _p.lastVerified),
        placeholder: _p.placeholder && !hasValues,
      ),
    );
  }

  static bool _listEquals(List<Object?> a, List<Object?> b) =>
      a.length == b.length && [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gap = SizedBox(width: AppSpacing.md, height: AppSpacing.md);
    Widget row(List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, c) in children.indexed) ...[if (i > 0) gap, Expanded(child: c)],
        ],
      ),
    );
    Widget section(String t) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.md),
      child: Text(t.toUpperCase(), style: theme.textTheme.labelSmall),
    );

    return AlertDialog(
      title: Text(widget.original == null ? 'New preset' : 'Edit preset'),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              row([
                TextField(
                  controller: _portal,
                  decoration: const InputDecoration(labelText: 'Portal *'),
                ),
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Name * (e.g. Photo, Signature)'),
                ),
              ]),
              row([
                DropdownButtonFormField<PresetKind>(
                  initialValue: _p.kind,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: PresetKind.photo, child: Text('Photo')),
                    DropdownMenuItem(value: PresetKind.signature, child: Text('Signature')),
                    DropdownMenuItem(value: PresetKind.thumbImpression, child: Text('Thumb impression')),
                    DropdownMenuItem(value: PresetKind.document, child: Text('Document scan')),
                  ],
                  onChanged: (v) => setState(() => _p = _p.copyWith(kind: v!)),
                ),
                DropdownButtonFormField<CropPosition>(
                  initialValue: _p.cropPosition,
                  decoration: const InputDecoration(labelText: 'Crop position'),
                  items: [for (final c in CropPosition.values) DropdownMenuItem(value: c, child: Text(c.label))],
                  onChanged: (v) => setState(() => _p = _p.copyWith(cropPosition: v!)),
                ),
              ]),
              if (_p.kind == PresetKind.photo)
                row([
                  NumberField(
                    label: 'Head height min %',
                    hint: 'of photo height',
                    value: _p.headMinPercent,
                    onChanged: (v) => setState(() => _p = _p.copyWith(headMinPercent: v)),
                  ),
                  NumberField(
                    label: 'Head height max %',
                    hint: 'top of hair to chin',
                    value: _p.headMaxPercent,
                    onChanged: (v) => setState(() => _p = _p.copyWith(headMaxPercent: v)),
                  ),
                ]),
              section('Size'),
              row([
                NumberField(
                  label: 'Width',
                  value: _p.width,
                  onChanged: (v) => setState(() => _p = _p.copyWith(width: v)),
                ),
                NumberField(
                  label: 'Height',
                  value: _p.height,
                  onChanged: (v) => setState(() => _p = _p.copyWith(height: v)),
                ),
                DropdownButtonFormField<SizeUnit>(
                  initialValue: _p.unit,
                  decoration: const InputDecoration(labelText: 'Unit'),
                  items: [for (final u in SizeUnit.values) DropdownMenuItem(value: u, child: Text(u.label))],
                  onChanged: (v) => setState(() => _p = _p.copyWith(unit: v!)),
                ),
                NumberField(
                  label: 'DPI',
                  value: _p.dpi,
                  decimals: false,
                  onChanged: (v) => setState(() => _p = _p.copyWith(dpi: (v ?? 300).round())),
                ),
              ]),
              row([
                NumberField(
                  label: 'Aspect width',
                  hint: 'from size',
                  value: _p.aspectWidth,
                  onChanged: (v) => setState(() => _p = _p.copyWith(aspectWidth: v)),
                ),
                NumberField(
                  label: 'Aspect height',
                  hint: 'from size',
                  value: _p.aspectHeight,
                  onChanged: (v) => setState(() => _p = _p.copyWith(aspectHeight: v)),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    _p.widthPx != null ? '= ${_p.widthPx} × ${_p.heightPx} px' : 'Size kept as cropped',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ]),
              section('File'),
              row([
                DropdownButtonFormField<OutputFormat>(
                  initialValue: _p.format,
                  decoration: const InputDecoration(labelText: 'Format'),
                  items: [for (final f in OutputFormat.values) DropdownMenuItem(value: f, child: Text(f.label))],
                  onChanged: (v) => setState(() => _p = _p.copyWith(format: v!)),
                ),
                NumberField(
                  label: 'Min KB',
                  value: _p.minKb,
                  onChanged: (v) => setState(() => _p = _p.copyWith(minKb: v)),
                ),
                NumberField(
                  label: 'Max KB',
                  value: _p.maxKb,
                  onChanged: (v) => setState(() => _p = _p.copyWith(maxKb: v)),
                ),
                NumberField(
                  label: 'JPEG quality',
                  value: _p.jpegQuality,
                  decimals: false,
                  onChanged: (v) => setState(() => _p = _p.copyWith(jpegQuality: (v ?? 90).round().clamp(1, 100))),
                ),
              ]),
              Text('Background colour', style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  ColorSwatchPicker(
                    value: _p.backgroundColor ?? 0x00000000,
                    onChanged: (v) => setState(() => _p = _p.copyWith(backgroundColor: v)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  if (_p.backgroundColor != null)
                    TextButton(
                      onPressed: () => setState(() => _p = _p.copyWith(backgroundColor: null)),
                      child: const Text('No requirement'),
                    ),
                ],
              ),
              section('Source & verification'),
              TextField(
                controller: _source,
                decoration: const InputDecoration(
                  labelText: 'Source',
                  hintText: 'Link to the portal page or notice the values come from',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _notes,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
              const SizedBox(height: AppSpacing.md),
              // Material (not a coloured Container) so the checkbox tile's
              // highlight and ripple stay visible.
              Material(
                color: context.appColors.infoContainer,
                shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _p.lastVerified == null
                            ? 'Not verified.'
                            : 'Last verified ${MaterialLocalizations.of(context).formatMediumDate(_p.lastVerified!)}'
                                  '${_p.verifiedBy == null ? '' : ' by ${_p.verifiedBy}'}.',
                        style: theme.textTheme.bodySmall,
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('I checked these values on the official portal today'),
                        subtitle: const Text('Changing requirements without ticking this clears the old verification.'),
                        value: _verifyNow,
                        onChanged: (v) => setState(() => _verifyNow = v ?? false),
                      ),
                      if (_verifyNow)
                        TextField(
                          controller: _verifiedBy,
                          decoration: const InputDecoration(labelText: 'Verified by (optional)'),
                        ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(_error!, style: TextStyle(color: context.appColors.danger)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save preset')),
      ],
    );
  }
}
