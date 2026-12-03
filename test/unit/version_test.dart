import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:live_score/v2/ui/screens/more_screen.dart';

/// The About row used to carry a hand-typed version that nobody bumped, so the
/// app kept reporting an old version after an update. This test makes that
/// impossible: the constant must equal the version in pubspec.yaml.
void main() {
  test('appVersion matches the version in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final line = RegExp(r'^version:\s*(\S+)$', multiLine: true).firstMatch(pubspec);
    expect(line, isNotNull, reason: 'pubspec.yaml has no version line');

    final full = line!.group(1)!;
    expect(full.contains('+'), isTrue, reason: 'version must carry a build number, e.g. 2.5.2+19');

    final name = full.split('+').first;
    final build = int.tryParse(full.split('+').last);
    expect(build, isNotNull, reason: 'the build number must be an integer');

    expect(appVersion, name,
        reason: 'more_screen.dart says $appVersion but pubspec.yaml says $name — bump both, '
            'otherwise the About row lies about the installed version');
  });
}
