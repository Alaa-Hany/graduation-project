import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/services/sound_effects_service.dart';

void main() {
  final assets = SoundEffectsService.allAssets;

  test('every sound effect points at a file that ships', () {
    for (final asset in assets) {
      expect(File('assets/$asset').existsSync(), isTrue, reason: asset);
    }
  });

  test('UI sounds are mp3 so iOS and Safari play them', () {
    for (final asset in assets) {
      expect(asset, endsWith('.mp3'), reason: asset);
    }
  });

  test('UI sounds stay small', () {
    for (final asset in assets.where((a) => a.startsWith('sounds/ui/'))) {
      expect(File('assets/$asset').lengthSync(), lessThan(32 * 1024),
          reason: asset);
    }
  });

  test('the ui folder is bundled and credited', () {
    expect(File('pubspec.yaml').readAsStringSync(),
        contains('- assets/sounds/ui/'));
    final credits = File('assets/sounds/ui/CREDITS.md').readAsStringSync();
    expect(credits, contains('CC0'));
    for (final asset in assets.where((a) => a.startsWith('sounds/ui/'))) {
      expect(credits, contains(asset.split('/').last), reason: asset);
    }
  });
}
