import 'package:material_ui/material_ui.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/features/arboretum/data/arboretum_models.dart';
import 'package:tanampedia/features/arboretum/widgets/arboretum_header.dart';

class ArboretumPage extends StatelessWidget {
  const ArboretumPage({required this.slug, super.key});

  final String slug;

  @override
  Widget build(BuildContext context) {
    final model = ArboretumModels.forSlug(slug);

    return Scaffold(
      backgroundColor: BaseColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ArboretumHeader(
              subtitle: model == null
                  ? 'Lihat tanaman dalam 3D, lalu tempatkan di ruanganmu lewat AR.'
                  : '${model.name} (${model.scientificName})',
            ),
            Expanded(
              child: model == null
                  ? const _ModelUnavailable()
                  : _ModelStage(model: model),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModelStage extends StatelessWidget {
  const _ModelStage({required this.model});

  final ArboretumModel model;

  // Styles the <model-viewer> AR button into a pill matching the app theme.
  // The element hides the button itself on devices without AR support.
  static const String _arButtonHtml =
      '<button slot="ar-button" class="ar-button">Lihat di ruanganmu</button>';
  static const String _arButtonCss = '''
    .ar-button {
      position: absolute;
      bottom: 16px;
      left: 50%;
      transform: translateX(-50%);
      padding: 12px 22px;
      border: none;
      border-radius: 999px;
      background: #34A853;
      color: #ffffff;
      font-family: 'Plus Jakarta Sans', sans-serif;
      font-size: 14px;
      font-weight: 600;
      box-shadow: 0 4px 14px rgba(0, 0, 0, 0.25);
    }
  ''';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ColoredBox(
                color: BaseColors.primary100,
                child: ModelViewer(
                  src: ArboretumModels.urlFor(model),
                  alt: 'Model 3D tanaman',
                  backgroundColor: BaseColors.primary100,
                  cameraControls: true,
                  autoRotate: true,
                  ar: true,
                  arModes: const ['scene-viewer', 'webxr'],
                  arScale: ArScale.fixed,
                  arPlacement: ArPlacement.floor,
                  shadowIntensity: 1,
                  debugLogging: false,
                  innerModelViewerHtml: _arButtonHtml,
                  relatedCss: _arButtonCss,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.touch_app_rounded,
                size: 18,
                color: BaseColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Geser untuk berotasi, pinch untuk zoom.',
                  style: FontTheme.bodySmall.copyWith(
                    color: BaseColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModelUnavailable extends StatelessWidget {
  const _ModelUnavailable();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.view_in_ar_rounded,
              size: 52,
              color: BaseColors.primary400,
            ),
            SizedBox(height: 12),
            Text(
              'Model 3D untuk tanaman ini belum tersedia.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
