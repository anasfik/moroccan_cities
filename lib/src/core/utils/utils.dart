import 'dart:convert';

import 'package:meta/meta.dart';

import '../models/city.dart';
import '../models/region.dart';

/// Decodes the package's embedded JSON records without filesystem access.
@internal
class MorrocanCitiesUtils {
  static Iterable<MorrocanCity> decodeCities(String json) sync* {
    final cities = jsonDecode(json) as List<dynamic>;
    for (final city in cities) {
      yield MorrocanCity.fromJson(city as Map<String, dynamic>);
    }
  }

  static Iterable<MorrocanRegion> decodeRegions(String json) sync* {
    final regions = jsonDecode(json) as List<dynamic>;
    for (final region in regions) {
      yield MorrocanRegion.fromJson(region as Map<String, dynamic>);
    }
  }
}
