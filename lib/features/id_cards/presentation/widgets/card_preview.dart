import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/card_type.dart';

/// A finished card side shown at card proportions with rounded corners.
class CardPreview extends StatelessWidget {
  const CardPreview({
    super.key,
    required this.image,
    required this.aspect,
    this.label,
    this.busy = false,
    this.onTap,
    this.selected = false,
  });

  final Uint8List? image;
  final double aspect;
  final String? label;
  final bool busy;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[Text(label!, style: theme.textTheme.labelSmall), const SizedBox(height: AppSpacing.xs)],
        AspectRatio(
          aspectRatio: aspect,
          child: Material(
            color: scheme.surfaceContainerHigh,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10 * cr80CornerRadiusMm / 3.18),
              side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (image != null)
                    Image.memory(image!, fit: BoxFit.fill, gaplessPlayback: true)
                  else
                    Center(child: Icon(Icons.add_photo_alternate_outlined, color: scheme.onSurfaceVariant)),
                  if (busy)
                    const ColoredBox(
                      color: Color(0x55FFFFFF),
                      child: Center(
                        child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
