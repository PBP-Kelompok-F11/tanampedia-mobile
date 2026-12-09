import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/core/widgets/status_bar_style.dart';
import 'package:tanampedia/features/arboretum/data/arboretum_models.dart';
import 'package:tanampedia/features/arboretum/widgets/arboretum_header.dart';

class ArboretumListPage extends StatelessWidget {
  const ArboretumListPage({super.key});

  @override
  Widget build(BuildContext context) {
    const models = ArboretumModels.all;

    return DarkHeaderStatusBar(
      child: Scaffold(
        backgroundColor: BaseColors.surface,
        body: Column(
          children: [
            const ArboretumHeader(
              subtitle: 'Pilih tanaman untuk dilihat dalam 3D dan AR.',
            ),
            Expanded(
              child: models.isEmpty
                  ? const _EmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      itemCount: models.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => _ModelTile(
                        model: models[index],
                        onTap: () => context.push('/arboretum/${models[index].slug}'),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModelTile extends StatelessWidget {
  const _ModelTile({required this.model, required this.onTap});

  final ArboretumModel model;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      margin: EdgeInsets.zero,
      color: BaseColors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: BaseColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: BaseColors.primary100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.view_in_ar_rounded,
                  color: BaseColors.primary700,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      model.name,
                      style: FontTheme.titleMedium.copyWith(color: BaseColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      model.scientificName,
                      style: FontTheme.bodySmall.copyWith(
                        color: BaseColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: BaseColors.primary50,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '3D & AR',
                  style: FontTheme.labelSmall.copyWith(color: BaseColors.primary700),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: BaseColors.textDisabled),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.view_in_ar_rounded, size: 52, color: BaseColors.primary400),
            SizedBox(height: 12),
            Text('Belum ada model 3D yang tersedia.', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
