import 'package:flutter_test/flutter_test.dart';

import 'package:dhulia/features/artists/domain/artist_filter.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';

Artist _artist({
  String id = 'a1',
  String name = 'Artist',
  List<String> categories = const ['categoryDhol'],
  String groupSize = 'groupSize6to15',
  List<String> districts = const ['kamrup'],
  int priceFrom = 5000,
  bool hidden = false,
}) {
  return Artist(
    id: id,
    name: name,
    nameLower: name.toLowerCase(),
    categories: categories,
    groupSize: groupSize,
    districts: districts,
    priceFrom: priceFrom,
    priceNote: '',
    languages: ['assamese'],
    bio: '',
    coverThumb: null,
    videoLinks: [],
    phone: '',
    whatsapp: '',
    unavailableDates: [],
    verified: false,
    ratingSum: 0,
    ratingCount: 0,
    hidden: hidden,
  );
}

void main() {
  test('excludes hidden artists', () {
    final artists = [_artist(id: 'a1'), _artist(id: 'a2', hidden: true)];
    final result = applyInMemoryFilters(artists, const DiscoveryFilters());
    expect(result.length, 1);
    expect(result.first.id, 'a1');
  });

  test('filters by category (any match)', () {
    final artists = [
      _artist(id: 'a1', categories: ['categoryDhol']),
      _artist(id: 'a2', categories: ['categoryBihuDancer']),
      _artist(id: 'a3', categories: ['categoryDhol', 'categoryBand']),
    ];
    final result = applyInMemoryFilters(
        artists, const DiscoveryFilters(categories: ['categoryDhol']));
    expect(result.map((a) => a.id).toList(), ['a1', 'a3']);
  });

  test('filters by group size', () {
    final artists = [
      _artist(id: 'a1', groupSize: 'groupSize6to15'),
      _artist(id: 'a2', groupSize: 'groupSizeSolo'),
    ];
    final result = applyInMemoryFilters(
        artists, const DiscoveryFilters(groupSize: 'groupSizeSolo'));
    expect(result.map((a) => a.id).toList(), ['a2']);
  });

  test('filters by max budget', () {
    final artists = [
      _artist(id: 'a1', priceFrom: 5000),
      _artist(id: 'a2', priceFrom: 12000),
      _artist(id: 'a3', priceFrom: 8000),
    ];
    final result = applyInMemoryFilters(artists, const DiscoveryFilters(priceMax: 8000));
    expect(result.map((a) => a.id).toList(), ['a1', 'a3']);
  });

  test('combines all in-memory filters', () {
    final artists = [
      _artist(id: 'a1', categories: ['categoryDhol'], groupSize: 'groupSizeSolo', priceFrom: 4000),
      _artist(id: 'a2', categories: ['categoryDhol'], groupSize: 'groupSizeSolo', priceFrom: 9000),
      _artist(id: 'a3', categories: ['categoryBand'], groupSize: 'groupSizeSolo', priceFrom: 4000),
    ];
    final result = applyInMemoryFilters(
      artists,
      const DiscoveryFilters(
        categories: ['categoryDhol'],
        groupSize: 'groupSizeSolo',
        priceMax: 6000,
      ),
    );
    expect(result.map((a) => a.id).toList(), ['a1']);
  });

  test('empty filters keep all non-hidden artists', () {
    final artists = [_artist(id: 'a1'), _artist(id: 'a2'), _artist(id: 'a3', hidden: true)];
    final result = applyInMemoryFilters(artists, const DiscoveryFilters());
    expect(result.length, 2);
  });
}
