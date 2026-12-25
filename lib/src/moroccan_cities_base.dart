import 'core/base/base.dart';
import 'core/data/embedded_data.dart';
import 'core/models/city.dart';
import 'core/models/region.dart';
import 'core/utils/utils.dart';

/// Access the package's bundled dataset through [MoroccanCities.instance].
///
/// Records are loaded offline, with no runtime file access or network calls.
/// The dataset reflects the bundled snapshot, not a verified current register.
class MoroccanCities implements MoroccanCitiesBase {
  static MoroccanCities get instance => _instance;
  static final MoroccanCities _instance = MoroccanCities._();

  MoroccanCities._();

  /// Emits the bundled city records in their original order, then closes.
  @override
  Stream<MorrocanCity> citiesStream() async* {
    for (final city in MorrocanCitiesUtils.decodeCities(bundledCitiesJson)) {
      yield city;
    }
  }

  /// Emits the bundled region records in their original order, then closes.
  @override
  Stream<MorrocanRegion> regionsStream() async* {
    for (final region
        in MorrocanCitiesUtils.decodeRegions(bundledRegionsJson)) {
      yield region;
    }
  }

  /// Returns the bundled city records.
  @override
  Future<List<MorrocanCity>> cities() => citiesStream().toList();

  /// Returns the bundled region records.
  @override
  Future<List<MorrocanRegion>> regions() => regionsStream().toList();

  /// Emits city records whose region identifier matches [region.id].
  @override
  Stream<MorrocanCity> citiesOfRegionStream(MorrocanRegion region) {
    return citiesStream().where((city) => city.region == region.id);
  }

  /// Returns city records whose region identifier matches [region.id].
  @override
  Future<List<MorrocanCity>> citiesOfRegion(MorrocanRegion region) {
    return citiesOfRegionStream(region).toList();
  }
}
