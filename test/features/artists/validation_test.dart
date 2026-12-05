import 'package:flutter_test/flutter_test.dart';

import 'package:dhulia/features/artists/domain/validation.dart';

void main() {
  group('Video link validation', () {
    test('validateVideoLink returns null for valid youtube.com link', () {
      expect(validateVideoLink('https://youtube.com/watch?v=abc123'), isNull);
    });

    test('validateVideoLink returns null for valid youtu.be link', () {
      expect(validateVideoLink('https://youtu.be/abc123'), isNull);
    });

    test('validateVideoLink returns null for valid instagram.com link', () {
      expect(validateVideoLink('https://instagram.com/p/abc123'), isNull);
    });

    test('validateVideoLink returns null for valid facebook.com link', () {
      expect(validateVideoLink('https://facebook.com/video/abc123'), isNull);
    });

    test('validateVideoLink returns null for valid www.youtube.com link', () {
      expect(validateVideoLink('https://www.youtube.com/watch?v=abc123'), isNull);
    });

    test('validateVideoLink returns null for valid www.instagram.com link', () {
      expect(validateVideoLink('https://www.instagram.com/p/abc123'), isNull);
    });

    test('validateVideoLink returns error for non-https link', () {
      expect(validateVideoLink('http://youtube.com/watch?v=abc123'), isNotNull);
      expect(validateVideoLink('http://youtube.com/watch?v=abc123'), contains('https'));
    });

    test('validateVideoLink returns error for invalid domain', () {
      expect(validateVideoLink('https://vimeo.com/video'), isNotNull);
      expect(validateVideoLink('https://vimeo.com/video'), contains('youtube.com'));
    });

    test('validateVideoLink returns error for invalid URL format', () {
      expect(validateVideoLink('not-a-url'), isNotNull);
      expect(validateVideoLink('not-a-url'), contains('Invalid URL'));
    });

    test('validateVideoLink returns null for empty string', () {
      expect(validateVideoLink(''), isNull);
      expect(validateVideoLink('   '), isNull);
    });
  });

  group('Video links list validation', () {
    test('validateVideoLinks returns empty list for valid links', () {
      expect(validateVideoLinks(['https://youtube.com/1', 'https://instagram.com/2']), isEmpty);
    });

    test('validateVideoLinks returns error for more than 3 links', () {
      final errors = validateVideoLinks([
        'https://youtube.com/1',
        'https://youtube.com/2',
        'https://youtube.com/3',
        'https://youtube.com/4',
      ]);
      expect(errors, hasLength(1));
      expect(errors.first, contains('Maximum 3'));
    });

    test('validateVideoLinks returns error for invalid link', () {
      final errors = validateVideoLinks(['https://youtube.com/1', 'https://vimeo.com/2']);
      expect(errors, hasLength(1));
      expect(errors.first, contains('Video link 2'));
    });

    test('validateVideoLinks returns multiple errors', () {
      final errors = validateVideoLinks([
        'https://vimeo.com/1',
        'https://vimeo.com/2',
        'https://vimeo.com/3',
        'https://vimeo.com/4',
      ]);
      expect(errors, hasLength(5)); // 4 link errors + 1 max error
    });
  });

  group('Bio validation', () {
    test('validateBio returns null for bio under 300 chars', () {
      expect(validateBio('Short bio'), isNull);
      expect(validateBio('a' * 300), isNull);
    });

    test('validateBio returns error for bio over 300 chars', () {
      expect(validateBio('a' * 301), isNotNull);
      expect(validateBio('a' * 301), contains('300'));
    });

    test('validateBio returns null for empty bio', () {
      expect(validateBio(''), isNull);
    });
  });

  group('Price validation', () {
    test('validatePrice returns null for positive price', () {
      expect(validatePrice(5000), isNull);
      expect(validatePrice(1), isNull);
    });

    test('validatePrice returns error for zero price', () {
      expect(validatePrice(0), isNotNull);
      expect(validatePrice(0), contains('required'));
    });

    test('validatePrice returns error for negative price', () {
      expect(validatePrice(-100), isNotNull);
      expect(validatePrice(-100), contains('positive'));
    });

    test('validatePrice returns error for null price', () {
      expect(validatePrice(null), isNotNull);
      expect(validatePrice(null), contains('required'));
    });
  });

  group('Categories validation', () {
    test('validateCategories returns null for non-empty list', () {
      expect(validateCategories(['bihu']), isNull);
      expect(validateCategories(['bihu', 'dhol']), isNull);
    });

    test('validateCategories returns error for empty list', () {
      expect(validateCategories([]), isNotNull);
      expect(validateCategories([]), contains('required'));
    });
  });

  group('Districts validation', () {
    test('validateDistricts returns null for non-empty list', () {
      expect(validateDistricts(['kamrup']), isNull);
      expect(validateDistricts(['kamrup', 'dibrugarh']), isNull);
    });

    test('validateDistricts returns error for empty list', () {
      expect(validateDistricts([]), isNotNull);
      expect(validateDistricts([]), contains('required'));
    });
  });

  group('Name validation', () {
    test('validateName returns null for non-empty name', () {
      expect(validateName('Test Artist'), isNull);
      expect(validateName('  Test  '), isNull);
    });

    test('validateName returns error for empty name', () {
      expect(validateName(''), isNotNull);
      expect(validateName('   '), isNotNull);
      expect(validateName(''), contains('required'));
    });
  });

  group('Full artist profile validation', () {
    test('validateArtistProfile returns empty map for valid profile', () {
      final errors = validateArtistProfile(
        name: 'Test Artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        videoLinks: ['https://youtube.com/video'],
        phone: '9876543210',
        whatsapp: '9876543210',
      );
      expect(errors, isEmpty);
    });

    test('validateArtistProfile returns errors for missing required fields', () {
      final errors = validateArtistProfile(
        name: '',
        categories: [],
        groupSize: '',
        districts: [],
        priceFrom: 0,
        priceNote: '',
        languages: [],
        bio: '',
        videoLinks: [],
        phone: '',
        whatsapp: '',
      );
      expect(errors, containsPair('name', contains('required')));
      expect(errors, containsPair('categories', contains('required')));
      expect(errors, containsPair('districts', contains('required')));
      expect(errors, containsPair('priceFrom', contains('required')));
    });

    test('validateArtistProfile returns error for long bio', () {
      final errors = validateArtistProfile(
        name: 'Test Artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'a' * 301,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
      );
      expect(errors, containsPair('bio', contains('300')));
    });

    test('validateArtistProfile returns error for too many video links', () {
      final errors = validateArtistProfile(
        name: 'Test Artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        videoLinks: [
          'https://youtube.com/1',
          'https://youtube.com/2',
          'https://youtube.com/3',
          'https://youtube.com/4',
        ],
        phone: '9876543210',
        whatsapp: '9876543210',
      );
      expect(errors, containsPair('videoLinks', contains('Maximum 3')));
    });

    test('validateArtistProfile returns error for invalid video link', () {
      final errors = validateArtistProfile(
        name: 'Test Artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        videoLinks: ['https://vimeo.com/video'],
        phone: '9876543210',
        whatsapp: '9876543210',
      );
      expect(errors, containsPair('videoLinks', contains('Video link 1')));
    });
  });

  group('Profile completeness', () {
    test('isProfileComplete returns true for complete profile', () {
      expect(isProfileComplete(
        name: 'Test Artist',
        categories: ['bihu'],
        districts: ['kamrup'],
        priceFrom: 5000,
        photoCount: 1,
      ), isTrue);
    });

    test('isProfileComplete returns false for missing name', () {
      expect(isProfileComplete(
        name: '',
        categories: ['bihu'],
        districts: ['kamrup'],
        priceFrom: 5000,
        photoCount: 1,
      ), isFalse);
    });

    test('isProfileComplete returns false for missing category', () {
      expect(isProfileComplete(
        name: 'Test Artist',
        categories: [],
        districts: ['kamrup'],
        priceFrom: 5000,
        photoCount: 1,
      ), isFalse);
    });

    test('isProfileComplete returns false for missing district', () {
      expect(isProfileComplete(
        name: 'Test Artist',
        categories: ['bihu'],
        districts: [],
        priceFrom: 5000,
        photoCount: 1,
      ), isFalse);
    });

    test('isProfileComplete returns false for missing price', () {
      expect(isProfileComplete(
        name: 'Test Artist',
        categories: ['bihu'],
        districts: ['kamrup'],
        priceFrom: 0,
        photoCount: 1,
      ), isFalse);
    });

    test('isProfileComplete returns false for missing photo', () {
      expect(isProfileComplete(
        name: 'Test Artist',
        categories: ['bihu'],
        districts: ['kamrup'],
        priceFrom: 5000,
        photoCount: 0,
      ), isFalse);
    });

    test('getMissingProfileFields returns correct missing fields', () {
      final missing = getMissingProfileFields(
        name: '',
        categories: [],
        districts: ['kamrup'],
        priceFrom: 0,
        photoCount: 0,
      );
      expect(missing, containsAll(['name', 'category', 'price', 'photo']));
      expect(missing, isNot(contains('district')));
    });
  });
}
