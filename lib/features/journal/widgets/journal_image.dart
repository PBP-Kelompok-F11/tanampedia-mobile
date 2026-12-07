import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';

/// The parent supplies the image bounds so a slow or broken URL never moves content.
class JournalImage extends StatelessWidget {
  const JournalImage({
    super.key,
    required this.url,
    required this.label,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final String label;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url?.trim() ?? '');
    final valid =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return Semantics(
      image: true,
      label: label,
      child: ExcludeSemantics(
        child: valid
            ? Image.network(
                uri.toString(),
                fit: fit,
                width: double.infinity,
                height: double.infinity,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : const _ImagePlaceholder(loading: true),
                errorBuilder: (_, _, _) => const _ImagePlaceholder(),
              )
            : const _ImagePlaceholder(),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({this.loading = false});

  final bool loading;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: BaseColors.primary100,
      child: Center(
        child: loading
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(
                Icons.spa_outlined,
                color: BaseColors.primary600,
                size: 32,
              ),
      ),
    );
  }
}
