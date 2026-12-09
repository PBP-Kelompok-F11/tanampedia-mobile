import 'package:flutter/foundation.dart' show kIsWeb;

class ArboretumModel {
  const ArboretumModel({
    required this.slug,
    required this.name,
    required this.scientificName,
    required this.fileName,
  });

  /// Katalog plant slug, also used in the ARboretum route.
  final String slug;
  final String name;
  final String scientificName;

  /// File name under `web/models/` (GLB, 1 unit = 1 metre).
  final String fileName;
}

abstract final class ArboretumModels {
  // The in-app preview on Android loads the model from an absolute URL.
  // Overridable to test before the models are deployed.
  static const String _remoteBaseUrl = String.fromEnvironment(
    'MODELS_BASE_URL',
    defaultValue:
        'https://pbp-kelompok-f11.github.io/tanampedia-mobile/models/',
  );

  // Standalone AR page (web/ar.html) that Android opens in Chrome. Overridable
  // to test before it is deployed.
  static const String _arPageUrl = String.fromEnvironment(
    'AR_PAGE_URL',
    defaultValue: 'https://pbp-kelompok-f11.github.io/tanampedia-mobile/ar.html',
  );

  static const List<ArboretumModel> all = [
    ArboretumModel(
      slug: 'aloe-vera',
      name: 'Aloe vera',
      scientificName: 'Aloe vera',
      fileName: 'aloe-vera.glb',
    ),
    ArboretumModel(
      slug: 'epipremnum-aureum',
      name: 'Pothos',
      scientificName: 'Epipremnum aureum',
      fileName: 'pothos.glb',
    ),
    ArboretumModel(
      slug: 'maranta-leuconeura',
      name: 'Prayer plant',
      scientificName: 'Maranta leuconeura',
      fileName: 'prayer-plant.glb',
    ),
    ArboretumModel(
      slug: 'dracaena-trifasciata',
      name: 'Snake plant',
      scientificName: 'Dracaena trifasciata',
      fileName: 'snake-plant.glb',
    ),
    ArboretumModel(
      slug: 'monstera-deliciosa',
      name: 'Swiss cheese plant',
      scientificName: 'Monstera deliciosa',
      fileName: 'swiss-cheese-plant.glb',
    ),
    ArboretumModel(
      slug: 'zamioculcas-zamiifolia',
      name: 'Zanzibar gem',
      scientificName: 'Zamioculcas zamiifolia',
      fileName: 'zanzibar-gem.glb',
    ),
  ];

  static ArboretumModel? forSlug(String slug) {
    for (final model in all) {
      if (model.slug == slug) return model;
    }
    return null;
  }

  static Uri arPageUriFor(ArboretumModel model) {
    return Uri.parse(_arPageUrl).replace(
      queryParameters: {'model': model.fileName, 'name': model.name},
    );
  }

  static String urlFor(ArboretumModel model) {
    // On web the model is served from the same origin, which also respects
    // the --base-href the app is deployed under.
    return kIsWeb
        ? 'models/${model.fileName}'
        : '$_remoteBaseUrl${model.fileName}';
  }
}
