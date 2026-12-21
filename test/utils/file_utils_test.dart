import 'package:cscsmartdesk/utils/file_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('extension handling is case-insensitive', () {
    expect(FileUtils.extensionOf('C:\\Scans\\PAGE.JPG'), 'jpg');
    expect(FileUtils.isImage('/x/photo.PNG'), isTrue);
    expect(FileUtils.isPdf('form.pdf'), isTrue);
    expect(FileUtils.isImportable('notes.docx'), isFalse);
    expect(FileUtils.extensionOf('README'), '');
  });

  test('formatBytes', () {
    expect(FileUtils.formatBytes(512), '512 B');
    expect(FileUtils.formatBytes(1536), '1.5 KB');
    expect(FileUtils.formatBytes(5 * 1024 * 1024), '5.0 MB');
  });

  test('sanitizeFileName removes characters invalid on Windows', () {
    expect(FileUtils.sanitizeFileName('a<b>:c"d/e\\f|g?h*.pdf'), 'a_b__c_d_e_f_g_h_.pdf');
    expect(FileUtils.sanitizeFileName('   '), 'file');
  });

  test('mimeTypeFor', () {
    expect(mimeTypeFor('x.jpeg'), 'image/jpeg');
    expect(mimeTypeFor('x.pdf'), 'application/pdf');
    expect(mimeTypeFor('x.bin'), 'application/octet-stream');
  });
}
