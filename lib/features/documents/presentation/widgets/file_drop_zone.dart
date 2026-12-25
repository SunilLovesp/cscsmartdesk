import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../services/imaging/heic_converter.dart';
import '../../../../widgets/app_messenger.dart';

/// Files dropped on the app outside any drop zone and sent to a zone by the
/// "Open with" chooser: the zone with [id] receives them when it is shown.
class PendingDrop {
  const PendingDrop(this.id, this.paths);
  final String id;
  final List<String> paths;
}

class PendingDropController extends Notifier<PendingDrop?> {
  @override
  PendingDrop? build() => null;

  void deliver(String id, List<String> paths) => state = PendingDrop(id, paths);

  /// Hands the files to zone [id] once.
  List<String>? take(String id) {
    final p = state;
    if (p == null || p.id != id) return null;
    state = null;
    return p.paths;
  }
}

final pendingDropProvider = NotifierProvider<PendingDropController, PendingDrop?>(PendingDropController.new);

/// Every mounted drop zone, so the app-wide catcher can leave drops on them
/// alone (each drop target sees every drop inside its bounds).
abstract final class DropZoneRegistry {
  static final _zones = <GlobalKey>{};

  static bool covers(Offset globalPosition) => innermostAt(globalPosition) != null;

  /// The smallest zone under [globalPosition]: with zones inside zones, only
  /// the innermost one takes the drop.
  static GlobalKey? innermostAt(Offset globalPosition) {
    GlobalKey? best;
    var bestArea = double.infinity;
    for (final k in _zones) {
      final box = k.currentContext?.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) {
        if (box.paintBounds.contains(box.globalToLocal(globalPosition))) {
          final area = box.size.width * box.size.height;
          if (area < bestArea) {
            bestArea = area;
            best = k;
          }
        }
      }
    }
    return best;
  }
}

/// Wraps [child] so files (and folders) can be dragged in from Explorer /
/// Finder. Shows a highlighted overlay while a drag hovers over it.
class FileDropZone extends ConsumerStatefulWidget {
  const FileDropZone({
    super.key,
    required this.onFiles,
    required this.child,
    this.label = 'Drop files to import',
    this.dropId,
  });

  final void Function(List<String> paths) onFiles;
  final Widget child;
  final String label;

  /// Lets the "Open with" chooser route files dropped elsewhere to this zone.
  final String? dropId;

  @override
  ConsumerState<FileDropZone> createState() => _FileDropZoneState();
}

class _FileDropZoneState extends ConsumerState<FileDropZone> {
  final _key = GlobalKey();
  bool _hovering = false;

  @override
  void initState() {
    super.initState();
    DropZoneRegistry._zones.add(_key);
    SchedulerBinding.instance.addPostFrameCallback((_) => _takePending());
  }

  @override
  void dispose() {
    DropZoneRegistry._zones.remove(_key);
    super.dispose();
  }

  void _takePending() {
    final id = widget.dropId;
    if (id == null || !mounted) return;
    final paths = ref.read(pendingDropProvider.notifier).take(id);
    if (paths != null && paths.isNotEmpty) _deliver(paths);
  }

  /// Hands the files to the drop area, iPhone (HEIC) photos as JPEGs.
  Future<void> _deliver(List<String> paths) async {
    final ready = await prepareIncomingPaths(
      paths,
      converter: ref.read(heicConverterProvider),
      supportDir: ref.read(appDirectoriesProvider).support,
      report: (problem) => showAppMessage(problem, error: true),
    );
    if (ready.isNotEmpty && mounted) widget.onFiles(ready);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.dropId != null) {
      ref.listen(pendingDropProvider, (_, next) {
        if (next?.id == widget.dropId) SchedulerBinding.instance.addPostFrameCallback((_) => _takePending());
      });
    }
    final scheme = Theme.of(context).colorScheme;
    return DropTarget(
      key: _key,
      onDragEntered: (d) => setState(() => _hovering = DropZoneRegistry.innermostAt(d.globalPosition) == _key),
      onDragUpdated: (d) {
        final mine = DropZoneRegistry.innermostAt(d.globalPosition) == _key;
        if (mine != _hovering) setState(() => _hovering = mine);
      },
      onDragExited: (_) => setState(() => _hovering = false),
      onDragDone: (details) {
        setState(() => _hovering = false);
        if (DropZoneRegistry.innermostAt(details.globalPosition) != _key) return;
        final paths = [
          for (final f in details.files)
            if (f.path.isNotEmpty) f.path,
        ];
        if (paths.isNotEmpty) _deliver(paths);
      },
      child: Stack(
        children: [
          widget.child,
          if (_hovering)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: scheme.primary, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.file_download_outlined, size: 48, color: scheme.onPrimaryContainer),
                      const SizedBox(height: 8),
                      Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
