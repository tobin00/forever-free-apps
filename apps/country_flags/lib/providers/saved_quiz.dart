import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/countries.dart';
import '../models/country.dart';

/// Keeps an unfinished round on the device so it can be resumed later.
///
/// Each mode saves under its own key after every answer and clears it when
/// the round is finished or started again from the beginning.
class SavedQuizStore {
  SavedQuizStore._();

  static const flashcards = 'flashcards';
  static const multipleChoice = 'multiple-choice';
  static const typing = 'typing';
  static const trickyFlags = 'tricky-flags';
  static const mistakes = 'mistakes';
  static const custom = 'custom';

  static String _prefKey(String key) => 'saved_round_$key';

  /// Writes run one after another, so a quick pair of answers can never
  /// land out of order, and a load sees every write made before it.
  static Future<void> _queue = Future.value();

  static Future<void> _enqueue(Future<void> Function() write) =>
      _queue = _queue.then((_) => write()).catchError((Object _) {});

  static Future<Map<String, dynamic>?> load(String key) async {
    await _queue;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey(key));
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      await prefs.remove(_prefKey(key));
      return null;
    }
  }

  static Future<void> save(String key, Map<String, dynamic> json) {
    final encoded = jsonEncode(json);
    return _enqueue(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey(key), encoded);
    });
  }

  static Future<void> clear(String key) => _enqueue(() async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_prefKey(key));
      });
}

final Map<String, Country> _byIso = {
  for (final c in CountriesData.all) c.isoCode: c,
};

/// The country for [iso]; throws if the code is unknown, so a save from an
/// older country list is rejected as a whole rather than half restored.
Country countryForIso(String iso) {
  final c = _byIso[iso];
  if (c == null) throw FormatException('Unknown country $iso');
  return c;
}
