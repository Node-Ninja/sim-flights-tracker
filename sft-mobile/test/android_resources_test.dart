import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Android resources that Dart looks up by name (notification icons and the
/// like) are invisible to the release build's resource shrinker, which then
/// strips them. 6.0.0 shipped that way and hung on the splash screen. Every
/// such name must exist and be listed in res/raw/keep.xml.
void main() {
  test('resources referenced by name from Dart are kept in release', () {
    final names = <String>{};
    final patterns = [
      RegExp(r"AndroidInitializationSettings\('([a-z0-9_]+)'\)"),
      RegExp(r"icon: '([a-z0-9_]+)'"),
      RegExp(r"DrawableResourceAndroidBitmap\('([a-z0-9_]+)'\)"),
      RegExp(r"RawResourceAndroidNotificationSound\('([a-z0-9_]+)'\)"),
    ];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      for (final p in patterns) {
        names.addAll(p.allMatches(src).map((m) => m.group(1)!));
      }
    }
    expect(names, isNotEmpty, reason: 'the reminder icon should be found');

    const res = 'android/app/src/main/res';
    final keep = File('$res/raw/keep.xml').readAsStringSync();
    for (final name in names) {
      final exists = Directory(res).listSync().whereType<Directory>().any(
        (d) => d.listSync().any(
          (f) => f.uri.pathSegments.last.split('.').first == name,
        ),
      );
      expect(exists, isTrue, reason: '$name is not an Android resource');
      expect(
        keep.contains('/$name'),
        isTrue,
        reason: '$name must be listed in res/raw/keep.xml (tools:keep)',
      );
    }
  });
}
