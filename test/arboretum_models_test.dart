import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tanampedia/features/arboretum/data/arboretum_models.dart';

void main() {
  group('ArboretumModels', () {
    test('every registered model has a GLB file under web/models', () {
      for (final model in ArboretumModels.all) {
        final file = File('web/models/${model.fileName}');
        expect(file.existsSync(), isTrue, reason: '${model.fileName} is missing');
      }
    });

    test('slugs and file names are unique', () {
      final slugs = ArboretumModels.all.map((m) => m.slug).toList();
      final files = ArboretumModels.all.map((m) => m.fileName).toList();

      expect(slugs.toSet(), hasLength(slugs.length));
      expect(files.toSet(), hasLength(files.length));
    });

    test('every GLB under web/models is registered', () {
      final registered = ArboretumModels.all.map((m) => m.fileName).toSet();
      final onDisk = Directory('web/models')
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last)
          .where((name) => name.endsWith('.glb'))
          .toSet();

      expect(onDisk.difference(registered), isEmpty);
    });

    test('forSlug finds a registered model and returns null otherwise', () {
      expect(ArboretumModels.forSlug('monstera-deliciosa')?.name, 'Swiss cheese plant');
      expect(ArboretumModels.forSlug('not-a-plant'), isNull);
    });
  });
}
