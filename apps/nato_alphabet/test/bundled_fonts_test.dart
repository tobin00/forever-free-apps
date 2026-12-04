import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

// The apps promise no network use, so every font the theme uses must be
// bundled and google_fonts must never fetch one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('building the theme turns off runtime font fetching', () {
    GoogleFonts.config.allowRuntimeFetching = true;
    AppTypography.buildTextTheme(Colors.black, Colors.grey);
    expect(GoogleFonts.config.allowRuntimeFetching, isFalse);
  });

  test('every font the theme uses is bundled', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets();
    for (final name in [
      'Nunito-Bold',
      'Sora-SemiBold',
      'Inter-Regular',
      'Inter-Medium',
      'Inter-SemiBold',
    ]) {
      expect(
        assets.any((a) => a.endsWith('google_fonts/$name.ttf')),
        isTrue,
        reason: '$name.ttf is not bundled',
      );
    }
  });
}
