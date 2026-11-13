import 'dart:io';

import 'package:flutter_app_packager/src/makers/appimage/app_package_maker_appimage.dart';
import 'package:flutter_app_packager/src/makers/appimage/make_appimage_config.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:pubspec_parse/pubspec_parse.dart';
import 'package:test/test.dart';

void main() {
  test('the C++ runtime and the graphics stack come from the host', () {
    expect(isBundledLibrary('/lib64/libstdc++.so.6'), isFalse);
    expect(isBundledLibrary('/lib/x86_64-linux-gnu/libgcc_s.so.1'), isFalse);
    expect(isBundledLibrary('/usr/lib64/libEGL.so.1'), isFalse);
    expect(isBundledLibrary('/usr/lib64/libkeybinder-3.0.so.0'), isTrue);
  });

  test("AppRun puts the bundled libraries ahead of the caller's path", () {
    final originalCurrent = Directory.current;
    final tempDir = Directory.systemTemp.createTempSync('appimage_test_');
    addTearDown(() {
      Directory.current = originalCurrent;
      tempDir.deleteSync(recursive: true);
    });
    Directory('${tempDir.path}/linux').createSync(recursive: true);
    File('${tempDir.path}/linux/CMakeLists.txt')
        .writeAsStringSync('set(BINARY_NAME "test_app")\n');
    Directory.current = tempDir;

    final config = MakeAppImageConfig(displayName: 'App', icon: 'icon.png')
      ..pubspec = Pubspec('test_app', version: Version.parse('1.0.0'));

    expect(
      config.appRunContent,
      contains(
        r'export LD_LIBRARY_PATH="$PWD/usr/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"',
      ),
    );
    expect(config.appRunContent, contains(r'exec ./test_app "$@"'));
  });
}
