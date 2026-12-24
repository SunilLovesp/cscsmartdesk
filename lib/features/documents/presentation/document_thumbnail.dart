import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

/// A small picture of a document: the first page of a PDF (or [page]), or
/// the image itself, decoded at thumbnail size.
class DocumentThumbnail extends StatelessWidget {
  const DocumentThumbnail({super.key, required this.file, required this.isPdf, this.page = 1, this.width = 160});
  final File file;
  final bool isPdf;
  final int page;
  final double width;

  Widget _fallback(BuildContext context) => Center(
    child: Icon(
      isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
      size: width / 4,
      color: Theme.of(context).colorScheme.outline,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Widget child;
    if (!file.existsSync()) {
      child = _fallback(context);
    } else if (isPdf) {
      child = PdfDocumentViewBuilder.file(
        file.path,
        builder: (context, doc) => doc == null
            ? _fallback(context)
            : PdfPageView(document: doc, pageNumber: page.clamp(1, doc.pages.length), maximumDpi: 72),
        errorBuilder: (context, _, _) => _fallback(context),
      );
    } else {
      final dpr = MediaQuery.devicePixelRatioOf(context);
      child = Image.file(
        file,
        fit: BoxFit.contain,
        cacheWidth: (width * dpr).round(),
        errorBuilder: (context, _, _) => _fallback(context),
      );
    }
    return Container(color: scheme.surfaceContainerHighest.withValues(alpha: 0.4), child: child);
  }
}

/// Thumbnails of every page of a PDF, for the details panel.
class PdfPagesStrip extends StatelessWidget {
  const PdfPagesStrip({super.key, required this.file, this.onPage});
  final File file;
  final ValueChanged<int>? onPage;

  @override
  Widget build(BuildContext context) => PdfDocumentViewBuilder.file(
    file.path,
    builder: (context, doc) {
      if (doc == null) return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
      final n = doc.pages.length;
      return SizedBox(
        height: 140,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: n,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) => InkWell(
            onTap: onPage == null ? null : () => onPage!(i + 1),
            child: Column(
              children: [
                SizedBox(
                  width: 90,
                  height: 116,
                  child: DecoratedBox(
                    decoration: BoxDecoration(border: Border.all(color: Theme.of(context).colorScheme.outlineVariant)),
                    child: PdfPageView(document: doc, pageNumber: i + 1, maximumDpi: 48),
                  ),
                ),
                const SizedBox(height: 4),
                Text('${i + 1} / $n', style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
        ),
      );
    },
    errorBuilder: (context, _, _) => const Text('Could not read the pages.'),
  );
}
