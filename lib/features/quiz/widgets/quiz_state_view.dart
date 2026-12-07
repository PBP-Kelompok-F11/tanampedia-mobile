import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/widgets/app_error_banner.dart';

class QuizStateView extends StatelessWidget {
  const QuizStateView.loading({super.key}) : message = null, onRetry = null, loading = true;

  const QuizStateView.empty({super.key}) : message = null, onRetry = null, loading = false;

  const QuizStateView.error({required this.message, required this.onRetry, super.key}) : loading = false;

  final String? message;
  final VoidCallback? onRetry;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (message == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Belum ada soal kuis yang ditambahkan.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppErrorBanner(message: message!),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Coba lagi'),
        ),
      ],
    );
  }
}
