import '../navigation/app_sections.dart';

/// Route paths. Section paths come from [AppSections].
abstract final class AppRoutes {
  static const lock = '/lock';
  static final dashboard = AppSections.dashboard.path;
  static final documents = AppSections.documentStudio.path;
  static final scanner = AppSections.scanner.path;
  static final security = AppSections.security.path;
  static final settings = AppSections.settings.path;

  static String documentPreview(String id) => '$documents/$id';

  /// Opens a Document Studio image in the photo editor.
  static String editPhoto(String documentId) => '${AppSections.photoResizer.path}?doc=$documentId';
}
