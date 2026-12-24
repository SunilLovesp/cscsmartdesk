import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../services/files/file_service.dart';
import '../../../../services/imaging/card_detector.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../../widgets/empty_state.dart';
import '../../../../widgets/pdf_password_dialog.dart';
import '../../../../widgets/ui_bits.dart';
import '../../../documents/presentation/widgets/file_drop_zone.dart';
import '../../../photo_tools/presentation/widgets/crop_canvas.dart';
import '../../../photo_tools/presentation/widgets/photo_widgets.dart';
import '../../domain/card_type.dart';
import '../id_cards_controller.dart';
import '../widgets/card_preview.dart';

/// Prepare cards: import front/back, detect and crop, adjust.
class CardsTab extends ConsumerWidget {
  const CardsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(idCardsProvider);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(width: 300, child: _CardList()),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: s.selected == null
              ? const AppCard(
                  child: EmptyState(
                    icon: Icons.badge_outlined,
                    title: 'Add a card to start',
                    message: 'Choose the card type, then import the front and back from a scan, photo or PDF.',
                    action: _AddCardButton(filled: true),
                  ),
                )
              : _SideEditor(card: s.selected!),
        ),
      ],
    );
  }
}

class _AddCardButton extends ConsumerWidget {
  const _AddCardButton({this.filled = false});
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MenuAnchor(
      menuChildren: [
        for (final t in CardType.all)
          MenuItemButton(onPressed: () => ref.read(idCardsProvider.notifier).addCard(t), child: Text(t.name)),
      ],
      builder: (context, menu, _) {
        void open() => menu.isOpen ? menu.close() : menu.open();
        const icon = Icon(Icons.add, size: 18);
        const label = Text('Add card');
        return filled
            ? FilledButton.icon(onPressed: open, icon: icon, label: label)
            : OutlinedButton.icon(onPressed: open, icon: icon, label: label);
      },
    );
  }
}

class _CardList extends ConsumerWidget {
  const _CardList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(idCardsProvider);
    final c = ref.read(idCardsProvider.notifier);
    final theme = Theme.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Expanded(child: Text('Cards', style: theme.textTheme.titleMedium)),
                const _AddCardButton(),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                for (final card in s.cards)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _CardTile(card: card, selected: card.id == s.selectedId),
                  ),
                if (s.cards.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text('No cards yet.', style: theme.textTheme.bodySmall),
                  ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Card size (all cards)', style: theme.textTheme.labelSmall),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: NumberField(
                        label: 'Width',
                        suffix: 'mm',
                        value: s.cardWidthMm,
                        onChanged: (v) => v == null ? null : c.setCardSize(v, s.cardHeightMm),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: NumberField(
                        label: 'Height',
                        suffix: 'mm',
                        value: s.cardHeightMm,
                        onChanged: (v) => v == null ? null : c.setCardSize(s.cardWidthMm, v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                TextButton(
                  onPressed: s.cardWidthMm == cr80WidthMm && s.cardHeightMm == cr80HeightMm
                      ? null
                      : () => c.setCardSize(cr80WidthMm, cr80HeightMm),
                  child: const Text('Reset to CR80 (85.6 × 54 mm)'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardTile extends ConsumerWidget {
  const _CardTile({required this.card, required this.selected});
  final CardItem card;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(idCardsProvider);
    final c = ref.read(idCardsProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.06) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(color: selected ? scheme.primary.withValues(alpha: 0.5) : scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onTap: () => c.select(card.id),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(card.type.name, style: theme.textTheme.titleSmall)),
                  if (card.ready)
                    const StatusPill('Ready', tone: PillTone.success, compact: true)
                  else
                    const StatusPill('Incomplete', tone: PillTone.warning, compact: true),
                  IconButton(
                    tooltip: 'Remove card',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => c.removeCard(card.id),
                    icon: const Icon(Icons.close, size: 16),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: CardPreview(
                      image: card.front.rendered,
                      aspect: s.aspect,
                      busy: card.front.busy,
                      selected: selected && s.face == CardFace.front,
                      onTap: () => c.select(card.id, CardFace.front),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: card.hasBack
                        ? CardPreview(
                            image: card.back.rendered,
                            aspect: s.aspect,
                            busy: card.back.busy,
                            selected: selected && s.face == CardFace.back,
                            onTap: () => c.select(card.id, CardFace.back),
                          )
                        : AspectRatio(
                            aspectRatio: s.aspect,
                            child: Center(child: Text('No back', style: theme.textTheme.bodySmall)),
                          ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Tooltip(
                    message: 'Copies to print',
                    child: Icon(Icons.copy_all_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
                  ),
                  IconButton(
                    tooltip: 'Fewer copies',
                    constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                    padding: EdgeInsets.zero,
                    onPressed: card.copies > 1 ? () => c.setCopies(card.id, card.copies - 1) : null,
                    icon: const Icon(Icons.remove, size: 16),
                  ),
                  Text('${card.copies}'),
                  IconButton(
                    tooltip: 'More copies',
                    constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                    padding: EdgeInsets.zero,
                    onPressed: () => c.setCopies(card.id, card.copies + 1),
                    icon: const Icon(Icons.add, size: 16),
                  ),
                  const Spacer(),
                  Checkbox(
                    visualDensity: VisualDensity.compact,
                    value: card.hasBack,
                    onChanged: (v) => c.setHasBack(card.id, v ?? false),
                  ),
                  Text('Back', style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideEditor extends ConsumerWidget {
  const _SideEditor({required this.card});
  final CardItem card;

  Future<void> _pick(BuildContext context, WidgetRef ref, CardFace face) async {
    final paths = await ref.read(fileServiceProvider).pickImportableFiles();
    if (paths.isEmpty) return;
    if (!context.mounted) return;
    await ref
        .read(idCardsProvider.notifier)
        .loadPath(
          card.id,
          face,
          paths.first,
          askPassword: (n, {required wrong}) => askPdfPassword(context, n, wrong: wrong),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(idCardsProvider);
    final c = ref.read(idCardsProvider.notifier);
    final theme = Theme.of(context);
    final face = s.face;
    final side = card.side(face);
    final pair = frontBackPair(side.detected);
    final other = face == CardFace.front ? card.back : card.front;

    final canvas = AppCard(
      padding: EdgeInsets.zero,
      child: FileDropZone(
        dropId: 'id-cards',
        label: 'Drop the ${face.name} side (image or PDF)',
        onFiles: (paths) => c.loadPath(
          card.id,
          face,
          paths.first,
          askPassword: (n, {required wrong}) => askPdfPassword(context, n, wrong: wrong),
        ),
        child: side.preview == null
            ? (side.busy
                  ? const Center(child: CircularProgressIndicator())
                  : EmptyState(
                      icon: face == CardFace.front ? Icons.badge_outlined : Icons.flip_to_back,
                      title: 'Import the ${face.name} side',
                      message:
                          side.error ??
                          (card.type.hint ??
                              'Drop a scan, photo or PDF here. The card is found and cropped automatically.'),
                      action: Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _pick(context, ref, face),
                            icon: const Icon(Icons.upload_file, size: 18),
                            label: const Text('Choose image or PDF'),
                          ),
                          if (other.source != null && card.hasBack)
                            OutlinedButton.icon(
                              onPressed: () => c.copySourceToOtherSide(
                                card.id,
                                face == CardFace.front ? CardFace.back : CardFace.front,
                              ),
                              icon: const Icon(Icons.content_copy, size: 18),
                              label: Text('Use the ${face == CardFace.front ? 'back' : 'front'}\'s image'),
                            ),
                        ],
                      ),
                    ))
            : Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: CropCanvas(
                  image: side.preview!.png,
                  imageWidth: side.preview!.fullWidth,
                  imageHeight: side.preview!.fullHeight,
                  crop: side.crop,
                  aspect: s.aspect,
                  brightness: side.brightness,
                  contrast: side.contrast,
                  onCropChanged: (r) => c.setCrop(card.id, face, r),
                ),
              ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SegmentedButton<CardFace>(
                    showSelectedIcon: false,
                    segments: [
                      const ButtonSegment(value: CardFace.front, label: Text('Front')),
                      ButtonSegment(value: CardFace.back, label: const Text('Back'), enabled: card.hasBack),
                    ],
                    selected: {face},
                    onSelectionChanged: (v) => c.selectFace(v.first),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  if (side.pages.length > 1)
                    DropdownButton<int>(
                      value: side.pageIndex,
                      items: [
                        for (final pg in side.pages)
                          DropdownMenuItem(value: pg.index, child: Text('Page ${pg.index + 1}')),
                      ],
                      onChanged: (i) => c.selectPdfPage(card.id, face, i!),
                    ),
                  const Spacer(),
                  if (side.busy) const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  if (side.hasImage) ...[
                    IconButton(
                      tooltip: 'Rotate left',
                      onPressed: () => c.rotate(card.id, face, -1),
                      icon: const Icon(Icons.rotate_left),
                    ),
                    IconButton(
                      tooltip: 'Rotate right',
                      onPressed: () => c.rotate(card.id, face, 1),
                      icon: const Icon(Icons.rotate_right),
                    ),
                    IconButton(
                      tooltip: 'Detect the card again',
                      onPressed: () => c.detect(card.id, face),
                      icon: const Icon(Icons.center_focus_strong_outlined),
                    ),
                    IconButton(
                      tooltip: 'Reset crop',
                      onPressed: () => c.resetCrop(card.id, face),
                      icon: const Icon(Icons.crop_free),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _pick(context, ref, face),
                      icon: const Icon(Icons.swap_horiz, size: 18),
                      label: const Text('Change'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (side.hasImage) _DetectionBar(card: card, face: face, side: side, pairFound: pair != null),
              const SizedBox(height: AppSpacing.sm),
              Expanded(child: canvas),
              if (side.hasImage) ...[
                const SizedBox(height: AppSpacing.sm),
                _Slider(
                  label: 'Straighten',
                  icon: Icons.straighten,
                  value: side.orientation.fineRotation,
                  min: -10,
                  max: 10,
                  format: (v) => '${v.toStringAsFixed(1)}°',
                  onChanged: (v) => c.straighten(card.id, face, v),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        SizedBox(
          width: 300,
          child: AppCard(
            padding: EdgeInsets.zero,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text('Card', style: theme.textTheme.labelSmall),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: card.type.id,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Card type'),
                  items: [for (final t in CardType.all) DropdownMenuItem(value: t.id, child: Text(t.name))],
                  onChanged: (id) => c.setType(card.id, CardType.byId(id!)),
                ),
                if (card.type.hint != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(card.type.hint!, style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: AppSpacing.lg),
                CardPreview(image: card.front.rendered, aspect: s.aspect, label: 'FRONT', busy: card.front.busy),
                if (card.hasBack) ...[
                  const SizedBox(height: AppSpacing.md),
                  CardPreview(image: card.back.rendered, aspect: s.aspect, label: 'BACK', busy: card.back.busy),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Rendered at ${s.cardWidthMm} × ${s.cardHeightMm} mm, $cardDpi DPI (${s.pixelWidth} × ${s.pixelHeight} px).',
                  style: theme.textTheme.bodySmall,
                ),
                if (side.hasImage) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text('Adjust ${face.name}', style: theme.textTheme.labelSmall),
                  _Slider(
                    label: 'Brightness',
                    icon: Icons.brightness_6_outlined,
                    value: side.brightness,
                    min: -0.5,
                    max: 0.5,
                    format: (v) => '${(v * 100).round()}',
                    onChanged: (v) => c.setAdjustments(card.id, face, brightness: v),
                  ),
                  _Slider(
                    label: 'Contrast',
                    icon: Icons.contrast,
                    value: side.contrast,
                    min: -0.5,
                    max: 0.5,
                    format: (v) => '${(v * 100).round()}',
                    onChanged: (v) => c.setAdjustments(card.id, face, contrast: v),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    onPressed: () => c.clearSide(card.id, face),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text('Clear ${face.name}'),
                  ),
                ],
                if (side.error != null && side.hasImage)
                  Text(side.error!, style: TextStyle(color: context.appColors.danger)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DetectionBar extends ConsumerWidget {
  const _DetectionBar({required this.card, required this.face, required this.side, required this.pairFound});
  final CardItem card;
  final CardFace face;
  final CardSide side;
  final bool pairFound;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.read(idCardsProvider.notifier);
    final theme = Theme.of(context);
    final colors = context.appColors;
    if (!side.detectionRan) return const SizedBox(height: 32);
    final found = side.detected.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: found == 0 ? colors.warningContainer : colors.infoContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: [
          Icon(
            found == 0 ? Icons.help_outline : Icons.center_focus_strong_outlined,
            size: 18,
            color: found == 0 ? colors.warning : colors.info,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              found == 0
                  ? 'No card found automatically. Drag the frame over the card; corners resize it.'
                  : found == 1
                  ? 'Card found and cropped. Drag the frame to fine-tune.'
                  : pairFound
                  ? 'Front and back found.'
                  : '$found cards found. Pick one, or drag the frame.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
            ),
          ),
          if (found > 1)
            for (var i = 0; i < found; i++)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.xs),
                child: ActionChip(label: Text('${i + 1}'), onPressed: () => c.useDetected(card.id, face, i)),
              ),
          if (pairFound) ...[
            const SizedBox(width: AppSpacing.sm),
            FilledButton.tonal(onPressed: () => c.useDetectedPair(card.id), child: const Text('Use for front & back')),
          ],
        ],
      ),
    );
  }
}

class _Slider extends StatefulWidget {
  const _Slider({
    required this.label,
    required this.icon,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final double value, min, max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;

  @override
  State<_Slider> createState() => _SliderState();
}

class _SliderState extends State<_Slider> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final v = _drag ?? widget.value;
    return Row(
      children: [
        Icon(widget.icon, size: 18),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(width: 76, child: Text(widget.label, style: Theme.of(context).textTheme.bodySmall)),
        Expanded(
          child: Slider(
            value: v.clamp(widget.min, widget.max),
            min: widget.min,
            max: widget.max,
            divisions: 40,
            onChanged: (x) => setState(() => _drag = x),
            onChangeEnd: (x) {
              setState(() => _drag = null);
              widget.onChanged(x);
            },
          ),
        ),
        SizedBox(
          width: 44,
          child: InkWell(
            onTap: v == 0 ? null : () => widget.onChanged(0),
            child: Text(widget.format(v), textAlign: TextAlign.end),
          ),
        ),
      ],
    );
  }
}

/// Exposed for the screen's tab badge.
int readyCards(IdCardsState s) => s.cards.where((c) => c.ready).length;

/// Shows a message when an action needs at least one finished card.
bool requireCards(IdCardsState s) {
  if (s.printable.isNotEmpty) return true;
  showAppMessage('Prepare at least one card (front side) in the Cards tab first.', error: true);
  return false;
}
