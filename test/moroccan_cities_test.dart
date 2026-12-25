import 'dart:convert';
import 'dart:io';

import 'package:moroccan_cities/moroccan_cities.dart';
import 'package:test/test.dart';

void main() {
  final api = MoroccanCities.instance;

  test('embedded records exactly match the original bundled JSON', () async {
    final cityJson = jsonDecode(
      File('lib/src/core/data/cities.json').readAsStringSync(),
    ) as List<dynamic>;
    final regionJson = jsonDecode(
      File('lib/src/core/data/regions.json').readAsStringSync(),
    ) as List<dynamic>;
    final expectedCities = cityJson
        .map((row) => MorrocanCity.fromJson(row as Map<String, dynamic>))
        .toList();
    final expectedRegions = regionJson
        .map((row) => MorrocanRegion.fromJson(row as Map<String, dynamic>))
        .toList();
    final List<MorrocanCity> cities = await api.cities();
    final List<MorrocanRegion> regions = await api.regions();
    expect(cities, expectedCities);
    expect(regions, expectedRegions);
    expect(cities, hasLength(393));
    expect(regions, hasLength(12));
  });

  test('streams and futures return the same ordered records', () async {
    expect(await api.citiesStream().toList(), await api.cities());
    expect(await api.regionsStream().toList(), await api.regions());
  });

  test('every bundled city has a valid bundled region identifier', () async {
    final cities = await api.cities();
    final regions = await api.regions();
    final regionIds = regions.map((region) => region.id).toSet();
    expect(cities.map((city) => city.id).toSet(), hasLength(cities.length));
    expect(regionIds, hasLength(regions.length));
    expect(cities.every((city) => regionIds.contains(city.region)), isTrue);
  });

  test('both region filters match the same region identifier', () async {
    final cities = await api.cities();
    final regions = await api.regions();
    for (final region in regions) {
      final expected =
          cities.where((city) => city.region == region.id).toList();
      expect(await api.citiesOfRegion(region), expected);
      expect(await api.citiesOfRegionStream(region).toList(), expected);
    }
    const unknown = MorrocanRegion(id: 'not-a-bundled-id', name: 'Not found');
    expect(await api.citiesOfRegion(unknown), isEmpty);
  });

  test('partial subscriptions terminate and fresh queries are independent',
      () async {
    final firstTwo = await api.citiesStream().take(2).toList();
    expect(firstTwo, (await api.cities()).take(2).toList());
    expect(await api.regionsStream().take(1).toList(),
        (await api.regions()).take(1).toList());
    final concurrent = await Future.wait([api.cities(), api.cities()]);
    expect(concurrent.first, concurrent.last);
  });
}
