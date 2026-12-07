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
  // Android's Scene Viewer downloads the model itself, so it needs an absolute
  // public HTTPS URL. Overridable to test before the models are deployed.
  static const String _remoteBaseUrl = String.fromEnvironment(
    'MODELS_BASE_URL',
    defaultValue:
        'https://pbp-kelompok-f11.github.io/tanampedia-mobile/models/',
  );

  static const List<ArboretumModel> all = [
    ArboretumModel(
      slug: 'monstera-deliciosa',
      name: 'Swiss cheese plant',
      scientificName: 'Monstera deliciosa',
      fileName: 'swiss-cheese-plant.glb',
    ),
  ];

  static ArboretumModel? forSlug(String slug) {
    for (final model in all) {
      if (model.slug == slug) return model;
    }
    return null;
  }

  static String urlFor(ArboretumModel model) {
    // On web the model is served from the same origin, which also respects
    // the --base-href the app is deployed under.
    return kIsWeb
        ? 'models/${model.fileName}'
        : '$_remoteBaseUrl${model.fileName}';
  }
}
