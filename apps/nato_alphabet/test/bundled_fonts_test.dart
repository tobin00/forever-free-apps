import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nato_alphabet/theme/notes_theme.dart';

// The app promises no network use, so every font the theme uses must be
// bundled and google_fonts must never fetch one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('building the theme turns off runtime font fetching', () {
    GoogleFonts.config.allowRuntimeFetching = true;
    buildNotesTheme(Brightness.light);
    expect(GoogleFonts.config.allowRuntimeFetching, isFalse);
  });

  test('every font the theme uses is bundled', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets();
    for (final name in [
      'Fraunces-ExtraBold',
      'Fraunces-SemiBold',
      'Inter-Regular',
      'Inter-Medium',
      'Inter-SemiBold',
      'Inter-Bold',
      'CourierPrime-Regular',
      'CourierPrime-Bold',
    ]) {
      expect(
        assets.any((a) => a.endsWith('google_fonts/$name.ttf')),
        isTrue,
        reason: '$name.ttf is not bundled',
      );
    }
  });
}
