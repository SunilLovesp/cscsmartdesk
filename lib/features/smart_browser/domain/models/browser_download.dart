import 'package:flutter/foundation.dart';

enum DownloadStatus { running, paused, done, failed, cancelled }

/// What happened in the Document Studio for a finished download.
enum StudioResult {
  /// Added as a new document.
  added,

  /// The same file was already there (nothing added).
  duplicate,

  /// Not a type the Studio keeps (only PDFs and images); in Downloads only.
  notADocument,

  /// Adding it failed (the file is still in Downloads).
  failed,
}

/// One file downloaded in the Smart Browser.
@immutable
class BrowserDownload {
  const BrowserDownload({
    required this.id,
    required this.fileName,
    required this.url,
    required this.startedAt,
    this.status = DownloadStatus.running,
    this.received = 0,
    this.total,
    this.savedPath,
    this.studio,
    this.documentId,
    this.error,
  });

  final String id;
  final String fileName;

  /// Where it came from (not shown for `blob:` / `data:` files).
  final Uri url;
  final DateTime startedAt;
  final DownloadStatus status;
  final int received;

  /// Size, when the site says it.
  final int? total;

  /// The file in the Downloads folder, once saved.
  final String? savedPath;
  final StudioResult? studio;

  /// The Document Studio entry (added, or the existing duplicate).
  final String? documentId;
  final String? error;

  /// 0–1 when the size is known.
  double? get fraction => total == null || total! <= 0 ? null : (received / total!).clamp(0.0, 1.0);

  bool get running => status == DownloadStatus.running;

  bool get done => status == DownloadStatus.done;

  /// Running or paused: not finished yet.
  bool get active => status == DownloadStatus.running || status == DownloadStatus.paused;

  BrowserDownload copyWith({
    String? fileName,
    DownloadStatus? status,
    int? received,
    int? total,
    String? savedPath,
    StudioResult? studio,
    String? documentId,
    String? error,
  }) => BrowserDownload(
    id: id,
    fileName: fileName ?? this.fileName,
    url: url,
    startedAt: startedAt,
    status: status ?? this.status,
    received: received ?? this.received,
    total: total ?? this.total,
    savedPath: savedPath ?? this.savedPath,
    studio: studio ?? this.studio,
    documentId: documentId ?? this.documentId,
    error: error ?? this.error,
  );
}
