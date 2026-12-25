# Moroccan cities utility for Dart and Flutter

Offline lookup for the package's bundled Moroccan city and region dataset.
The data is compiled into the Dart library: consuming apps do not need to copy
JSON assets, depend on their working directory, or make network requests.

## Compatibility

The package retains its original Future and Stream APIs and the existing
model spellings `MorrocanCity` and `MorrocanRegion`. Version 1.3.0 widens the
Dart SDK constraint to include Dart 3. Both model types are now exported by
`package:moroccan_cities/moroccan_cities.dart`.

Streams asynchronously emit records locally and finish. JSON decoding is lazy
at subscription time and runs in the calling isolate. The previous native
worker-isolate/file-loading implementation was removed so the same public API
can work in installed packages and web-compiled applications without runtime
file access.

## Usage

```dart
import 'package:moroccan_cities/moroccan_cities.dart';

Future<void> main() async {
  final api = MoroccanCities.instance;

  final List<MorrocanCity> cities = await api.cities();
  final List<MorrocanRegion> regions = await api.regions();
  final List<MorrocanCity> subset = await api.citiesOfRegion(regions.first);

  print(cities.length);
  print(subset.length);

  await for (final region in api.regionsStream()) {
    print(region.name);
  }
  await for (final city in api.citiesOfRegionStream(regions.first)) {
    print(city.name);
  }
}
```

The supported methods are `cities()`, `citiesStream()`, `regions()`,
`regionsStream()`, `citiesOfRegion(region)`, and
`citiesOfRegionStream(region)`. The city model's `region` stores a region ID,
not a display name.

## Dataset scope and provenance

The preserved repository snapshot contains 393 city records and 12 region
records. These counts refer only to this bundle, not to a verified complete
or current geographic register. The data files first appeared in a repository commit dated 2023-04-28; that
is not a verified dataset collection date. The original source, collection date and any
separate geographic-data redistribution terms are not documented in this
repository. Geographic accuracy, completeness and current administrative
classification are not independently verified here.

The MIT repository license is unchanged. It does not establish provenance or
third-party permissions for unidentified source material. Before relying on
this data in official, compliance-sensitive or coverage-sensitive workflows,
verify the records and rights against an appropriate authoritative source.
This maintenance release intentionally changes no names, IDs, region mappings
or geographic coverage.

## Development

The existing JSON files under `lib/src/core/data/` remain the canonical
bundled snapshot. To regenerate the embedded Dart constants after a verified
data update, run from the repository root:

```sh
dart run tool/generate_embedded_data.dart
dart run tool/generate_embedded_data.dart --check
dart analyze --fatal-infos
dart test
```

Contributions that improve the data should explain their source, date,
licensing and the exact evidence for each change. See [LICENSE](LICENSE).
