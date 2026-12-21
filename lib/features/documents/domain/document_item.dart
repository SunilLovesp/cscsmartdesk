import 'package:freezed_annotation/freezed_annotation.dart';

part 'document_item.freezed.dart';

enum DocumentSource { picker, drop, scanner, photoTools }

@freezed
abstract class DocumentItem with _$DocumentItem {
  const DocumentItem._();

  const factory DocumentItem({
    required String id,
    required String displayName,
    required String relativePath,
    required String mimeType,
    required int sizeBytes,
    required DocumentSource source,
    required DateTime createdAt,
    String? originalPath,
  }) = _DocumentItem;

  bool get isPdf => mimeType == 'application/pdf';
  bool get isImage => mimeType.startsWith('image/');
}
