import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';

import 'package:dhulia/core/utils/id_generator.dart';

class MockUuid extends Mock implements Uuid {}

void main() {
  group('IdGenerator', () {
    late MockUuid mockUuid;
    late IdGenerator generator;

    setUp(() {
      mockUuid = MockUuid();
      generator = IdGenerator(uuid: mockUuid);
    });

    test('A6: generates UUID v4', () {
      when(() => mockUuid.v4()).thenReturn('550e8400-e29b-41d4-a716-446655440000');

      final id = generator.generate();

      expect(id, '550e8400-e29b-41d4-a716-446655440000');
      verify(() => mockUuid.v4()).called(1);
    });

    test('A6: generates unique IDs across 10,000 generations', () {
      final ids = <String>{};
      when(() => mockUuid.v4()).thenAnswer((_) => Uuid().v4());

      for (var i = 0; i < 10000; i++) {
        ids.add(generator.generate());
      }

      expect(ids.length, 10000);
    });

    test('isValidUuid returns true for valid UUID v4', () {
      expect(generator.isValidUuid('550e8400-e29b-41d4-a716-446655440000'), isTrue);
      expect(generator.isValidUuid('6ba7b814-9dad-41d4-a716-446655440000'), isTrue);
    });

    test('isValidUuid returns false for invalid UUID', () {
      expect(generator.isValidUuid('not-a-uuid'), isFalse);
      expect(generator.isValidUuid(''), isFalse);
      expect(generator.isValidUuid('550e8400-e29b-41d4-a716-44665544000'), isFalse);
    });

    test('isValidUuid returns false for non-v4 UUID', () {
      expect(generator.isValidUuid('550e8400-e29b-11d4-a716-446655440000'), isFalse);
      expect(generator.isValidUuid('550e8400-e29b-21d4-a716-446655440000'), isFalse);
    });
  });
}