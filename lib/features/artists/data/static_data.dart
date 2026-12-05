import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Artist categories as defined in the spec (section 5.2)
/// These keys are used for localization - the display strings are in ARB files
const List<String> artistCategories = [
  'categoryBihuDancer',
  'categoryDhulia',
  'categoryDhol',
  'categoryPepaPlayer',
  'categoryGogona',
  'categoryToka',
  'categoryBihuTroupe',
  'categoryBand',
  'categoryOther',
];

/// Group sizes as defined in the spec (section 5.2)
const List<String> groupSizes = [
  'groupSizeSolo',
  'groupSize2to5',
  'groupSize6to15',
  'groupSize15Plus',
];

/// District data loaded from JSON asset
class DistrictData {
  const DistrictData({
    required this.districtsByState,
    required this.allDistricts,
  });

  final Map<String, List<String>> districtsByState;
  final List<String> allDistricts;

  static const _assetPath = 'assets/data/districts.json';

  static Future<DistrictData> load() async {
    final jsonString = await rootBundle.loadString(_assetPath);
    final Map<String, dynamic> jsonMap = json.decode(jsonString);

    final districtsByState = <String, List<String>>{};
    final allDistricts = <String>[];

    for (final entry in jsonMap.entries) {
      final state = entry.key;
      final districts = (entry.value as List<dynamic>).cast<String>();
      districtsByState[state] = districts;
      allDistricts.addAll(districts);
    }

    // Sort alphabetically within each state and overall
    for (final districts in districtsByState.values) {
      districts.sort();
    }
    allDistricts.sort();

    return DistrictData(
      districtsByState: districtsByState,
      allDistricts: allDistricts,
    );
  }
}

/// Provider for district data
final districtDataProvider = FutureProvider<DistrictData>((ref) async {
  return DistrictData.load();
});

/// Provider for artist categories (localized)
final artistCategoriesProvider = Provider<List<String>>((ref) {
  return artistCategories;
});

/// Provider for group sizes (localized)
final groupSizesProvider = Provider<List<String>>((ref) {
  return groupSizes;
});
