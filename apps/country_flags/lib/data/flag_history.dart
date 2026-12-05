import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One colour of a flag and what it stands for.
class FlagColour {
  final String name;
  final String meaning;

  /// Approximate sRGB colour for a swatch, or null.
  final int? argb;

  const FlagColour({required this.name, required this.meaning, this.argb});
}

/// One emblem on a flag (a star, crescent, seal…) and what it stands for.
class FlagSymbol {
  final String name;
  final String meaning;
  const FlagSymbol({required this.name, required this.meaning});
}

/// The story behind a country's flag, from assets/data/flag_history.json.
class FlagHistory {
  final String adopted;
  final int? adoptedYear;
  final String? capital;
  final String story;
  final List<FlagColour> colours;
  final List<FlagSymbol> symbols;
  final String? funFact;
  final String? disputed;

  const FlagHistory({
    required this.adopted,
    this.adoptedYear,
    this.capital,
    required this.story,
    this.colours = const [],
    this.symbols = const [],
    this.funFact,
    this.disputed,
  });

  factory FlagHistory.fromJson(Map<String, dynamic> j) {
    String? str(String k) {
      final v = j[k];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    int? hex(Object? v) {
      if (v is! String) return null;
      final m = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(v.trim());
      return m == null ? null : 0xFF000000 | int.parse(m.group(1)!, radix: 16);
    }

    return FlagHistory(
      adopted: str('adopted') ?? '',
      adoptedYear: (j['adoptedYear'] as num?)?.toInt(),
      capital: str('capital'),
      story: str('story') ?? '',
      colours: [
        for (final c in (j['colours'] as List?) ?? const [])
          if (c is Map)
            FlagColour(
              name: '${c['name'] ?? ''}',
              meaning: '${c['meaning'] ?? ''}',
              argb: hex(c['hex']),
            ),
      ],
      symbols: [
        for (final s in (j['symbols'] as List?) ?? const [])
          if (s is Map)
            FlagSymbol(name: '${s['name'] ?? ''}', meaning: '${s['meaning'] ?? ''}'),
      ],
      funFact: str('funFact'),
      disputed: str('disputed'),
    );
  }
}

const flagHistoryAsset = 'assets/data/flag_history.json';

/// Parses the bundled file; a missing or broken file gives an empty map so
/// the flashcards still work without the stories.
Map<String, FlagHistory> parseFlagHistory(String raw) {
  try {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return {
      for (final e in data.entries)
        if (e.value is Map)
          e.key: FlagHistory.fromJson(Map<String, dynamic>.from(e.value as Map)),
    };
  } on Object {
    return const {};
  }
}

final flagHistoryProvider = FutureProvider<Map<String, FlagHistory>>((ref) async {
  try {
    return parseFlagHistory(await rootBundle.loadString(flagHistoryAsset));
  } on Object {
    return const {};
  }
});
