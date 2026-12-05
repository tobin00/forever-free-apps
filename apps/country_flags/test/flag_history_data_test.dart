import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ff_country_flags/data/countries.dart';

/// Checks the bundled flag history data (assets/data/flag_history.json) that
/// the flashcards show under each flag: one entry per country, the required
/// fields (including the capital and a hex swatch per colour), the length
/// limits, and at least two sources each.
void main() {
  late Map<String, dynamic> data;

  setUpAll(() {
    final file = File('assets/data/flag_history.json');
    data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  });

  const allowedFields = {
    'capital',
    'adopted',
    'adoptedYear',
    'story',
    'colours',
    'symbols',
    'funFact',
    'disputed',
    'sources',
  };

  test('every country has an entry', () {
    final missing = CountriesData.all
        .map((c) => c.isoCode)
        .where((code) => !data.containsKey(code))
        .toList();
    expect(missing, isEmpty);
  });

  test('no entries for unknown countries', () {
    final known = CountriesData.all.map((c) => c.isoCode).toSet();
    final extra = data.keys.where((k) => !known.contains(k)).toList();
    expect(extra, isEmpty);
  });

  test('entries have the required fields within their limits', () {
    final problems = <String>[];

    final hexPattern = RegExp(r'^#[0-9A-F]{6}$');

    void checkItems(String code, String field, Object? value,
        {required bool allowEmpty, bool needsHex = false}) {
      if (value is! List) {
        problems.add('$code: $field is not a list');
        return;
      }
      if (!allowEmpty && value.isEmpty) problems.add('$code: $field is empty');
      for (final item in value) {
        if (item is! Map ||
            item['name'] is! String ||
            (item['name'] as String).isEmpty ||
            item['meaning'] is! String ||
            (item['meaning'] as String).isEmpty) {
          problems.add('$code: $field item needs a name and a meaning');
          continue;
        }
        if ((item['meaning'] as String).length > 120) {
          problems.add('$code: $field meaning over 120 characters');
        }
        if (needsHex) {
          final hex = item['hex'];
          if (hex is! String || !hexPattern.hasMatch(hex)) {
            problems.add('$code: $field hex "$hex" is not #RRGGBB');
          }
        }
      }
    }

    data.forEach((code, raw) {
      if (raw is! Map<String, dynamic>) {
        problems.add('$code: entry is not an object');
        return;
      }
      for (final key in raw.keys) {
        if (!allowedFields.contains(key)) problems.add('$code: unknown $key');
      }

      final capital = raw['capital'];
      if (capital is! String || capital.trim().isEmpty) {
        problems.add('$code: capital missing');
      }

      final adopted = raw['adopted'];
      if (adopted is! String || adopted.isEmpty) {
        problems.add('$code: adopted missing');
      }
      final year = raw['adoptedYear'];
      if (year is! int || year < 1200 || year > 2026) {
        problems.add('$code: adoptedYear $year out of range');
      }

      final story = raw['story'];
      if (story is! String || story.isEmpty) {
        problems.add('$code: story missing');
      } else if (story.length > 420) {
        problems.add('$code: story over 420 characters');
      }

      checkItems(code, 'colours', raw['colours'],
          allowEmpty: false, needsHex: true);
      checkItems(code, 'symbols', raw['symbols'], allowEmpty: true);

      final funFact = raw['funFact'];
      if (funFact != null &&
          (funFact is! String || funFact.isEmpty || funFact.length > 160)) {
        problems.add('$code: funFact empty or over 160 characters');
      }
      final disputed = raw['disputed'];
      if (disputed != null && (disputed is! String || disputed.isEmpty)) {
        problems.add('$code: disputed empty');
      }

      final sources = raw['sources'];
      if (sources is! List || sources.length < 2) {
        problems.add('$code: needs at least 2 sources');
      } else if (sources.any((s) => s is! String || !s.startsWith('https://'))) {
        problems.add('$code: sources must be https URLs');
      }
    });

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('text uses no em or en dashes', () {
    final dashes = RegExp('[–—]');
    final offenders = data.entries
        .where((e) => dashes.hasMatch(jsonEncode(e.value)))
        .map((e) => e.key)
        .toList();
    expect(offenders, isEmpty);
  });
}
