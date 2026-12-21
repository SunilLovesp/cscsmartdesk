import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';

/// A wrapping grid of page thumbnails that can be reordered by dragging.
/// Each tile also gets move-left/right buttons on hover, so reordering
/// works without a mouse drag (and for keyboard users via focus).
class ReorderableThumbGrid extends StatelessWidget {
  const ReorderableThumbGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.onMove,
    this.tileWidth = 150,
    this.tileHeight = 210,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final void Function(int from, int to) onMove;
  final double tileWidth;
  final double tileHeight;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          for (var i = 0; i < itemCount; i++)
            _Tile(
              key: ValueKey('tile-$i'),
              index: i,
              count: itemCount,
              width: tileWidth,
              height: tileHeight,
              onMove: onMove,
              child: itemBuilder(context, i),
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatefulWidget {
  const _Tile({
    super.key,
    required this.index,
    required this.count,
    required this.width,
    required this.height,
    required this.onMove,
    required this.child,
  });

  final int index;
  final int count;
  final double width;
  final double height;
  final void Function(int from, int to) onMove;
  final Widget child;

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tile = SizedBox(width: widget.width, height: widget.height, child: widget.child);
    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != widget.index,
      onAcceptWithDetails: (d) => widget.onMove(d.data, widget.index),
      builder: (context, candidates, _) => MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Stack(
          children: [
            Draggable<int>(
              data: widget.index,
              feedback: Material(
                elevation: 8,
                borderRadius: AppRadius.mdAll,
                child: Opacity(opacity: 0.9, child: tile),
              ),
              childWhenDragging: Opacity(opacity: 0.3, child: tile),
              child: tile,
            ),
            if (candidates.isNotEmpty)
              Positioned(left: 0, top: 0, bottom: 0, child: Container(width: 4, color: scheme.primary)),
            if (_hover)
              Positioned(
                bottom: 4,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _MoveButton(
                      icon: Icons.chevron_left,
                      tooltip: 'Move earlier',
                      onPressed: widget.index > 0 ? () => widget.onMove(widget.index, widget.index - 1) : null,
                    ),
                    const SizedBox(width: 24),
                    _MoveButton(
                      icon: Icons.chevron_right,
                      tooltip: 'Move later',
                      onPressed: widget.index < widget.count - 1
                          ? () => widget.onMove(widget.index, widget.index + 1)
                          : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MoveButton extends StatelessWidget {
  const _MoveButton({required this.icon, required this.tooltip, required this.onPressed});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(
        tooltip: tooltip,
        constraints: const BoxConstraints.tightFor(width: 30, height: 30),
        padding: EdgeInsets.zero,
        iconSize: 18,
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }
}
