import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/constants/api_constants.dart';
import 'package:tanampedia/core/network/api_client.dart';
import 'package:tanampedia/core/network/api_exception.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/forum/data/model.dart';
import 'package:tanampedia/features/forum/widgets/author_header.dart';

class AnswerCard extends StatefulWidget {
  const AnswerCard({
    super.key,
    required this.answer,
    required this.onDeleted,
  });

  final Answer answer;
  final ValueChanged<int> onDeleted;

  @override
  State<AnswerCard> createState() => _AnswerCardState();
}

class _AnswerCardState extends State<AnswerCard> {
  final _apiClient = ApiClient();

  late bool _isUpvoted;
  late int _upvoteCount;
  late String _upvotedByNames;
  bool _isUpvoting = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _isUpvoted = widget.answer.isUpvoted;
    _upvoteCount = widget.answer.upvoteCount;
    _upvotedByNames = widget.answer.upvotedByNames;
  }

  @override
  void didUpdateWidget(covariant AnswerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.answer != widget.answer) {
      _isUpvoted = widget.answer.isUpvoted;
      _upvoteCount = widget.answer.upvoteCount;
      _upvotedByNames = widget.answer.upvotedByNames;
    }
  }

  Future<void> _toggleUpvote() async {
    final answerId = widget.answer.id;
    if (answerId == null || _isUpvoting) return;

    final token = context.read<AuthController>().token;
    setState(() => _isUpvoting = true);

    try {
      final response = await _apiClient.postJson(
        ApiConstants.forumAnswerUpvotePath(answerId),
        token: token,
      );
      if (!mounted) return;
      final newUpvoted = response['is_upvoted'] as bool? ?? !_isUpvoted;
      final newCount = response['upvote_count'] as int? ?? _upvoteCount;
      final newNames = response['upvoted_by_names'] as String? ?? _upvotedByNames;

      setState(() {
        _isUpvoted = newUpvoted;
        _upvoteCount = newCount;
        _upvotedByNames = newNames;
        _isUpvoting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            newUpvoted
                ? 'Upvote diberikan (+1 PediaPoint untuk penulis).'
                : 'Upvote dibatalkan.',
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isUpvoting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _confirmAndDelete() async {
    final answerId = widget.answer.id;
    if (answerId == null || _isDeleting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Komentar?'),
        content: const Text('Komentar yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: BaseColors.red600),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final token = context.read<AuthController>().token;
    setState(() => _isDeleting = true);

    try {
      await _apiClient.postJson(
        ApiConstants.forumAnswerDeletePath(answerId),
        token: token,
      );
      if (!mounted) return;
      widget.onDeleted(answerId);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final answer = widget.answer;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BaseColors.raised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BaseColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthorHeader(
            profile: answer.author,
            createdAt: answer.createdAt,
            avatarRadius: 16,
            isOwner: answer.isAuthor,
            trailing: answer.isAuthor
                ? TextButton(
                    onPressed: _isDeleting ? null : _confirmAndDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: BaseColors.red600,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: _isDeleting
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: BaseColors.red600,
                            ),
                          )
                        : Text(
                            'Hapus',
                            style: FontTheme.bodySmall.copyWith(
                              color: BaseColors.red600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            answer.content,
            style: FontTheme.bodyMedium.copyWith(
              color: BaseColors.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (!answer.isAuthor)
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: _isUpvoting ? null : _toggleUpvote,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _isUpvoted
                          ? const Color(0xFF1E4D2B)
                          : BaseColors.raised,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFF1E4D2B),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '▲',
                          style: TextStyle(
                            fontSize: 11,
                            color: _isUpvoted
                                ? BaseColors.white100
                                : const Color(0xFF1E4D2B),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$_upvoteCount',
                          style: FontTheme.bodySmall.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _isUpvoted
                                ? BaseColors.white100
                                : const Color(0xFF1E4D2B),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: BaseColors.grey100,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '▲',
                        style: TextStyle(
                          fontSize: 11,
                          color: BaseColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$_upvoteCount',
                        style: FontTheme.bodySmall.copyWith(
                          fontWeight: FontWeight.bold,
                          color: BaseColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              if (_upvotedByNames.trim().isNotEmpty) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Disukai oleh $_upvotedByNames',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FontTheme.labelSmall.copyWith(
                      color: BaseColors.textDisabled,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}