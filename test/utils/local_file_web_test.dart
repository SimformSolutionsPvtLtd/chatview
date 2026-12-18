@TestOn('browser')
library;

import 'package:chatview/src/utils/local_file/local_file.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// On web, a picked or recorded file is a blob URL: it loads as a network
/// image and there is nothing to delete.
///
/// The conditional import picks the web version only on a browser:
/// `flutter test --platform chrome test/utils/local_file_web_test.dart`
void main() {
  const path = 'blob:http://localhost/1234';

  test('localImage loads the path from the network', () {
    final image = localImage(path);
    expect(image, isA<NetworkImage>());
    expect((image as NetworkImage).url, path);
  });

  test('deleteLocalFile completes without doing anything', () async {
    await expectLater(deleteLocalFile(path), completes);
  });
}
