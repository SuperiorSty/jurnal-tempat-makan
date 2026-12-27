import 'package:flutter/material.dart';

import '../models/comment_model.dart';
import '../models/post_model.dart';
import '../services/auth_service.dart';
import '../services/comment_service.dart';
import '../services/post_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_dialog.dart';
import '../widgets/ui_kit.dart';

class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, required this.post});

  final PostModel post;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _commentCtrl = TextEditingController();
  final _commentFocus = FocusNode();

  PostModel? _post;
  List<CommentModel> _comments = const [];
  bool _loading = true;
  bool _liking = false;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<Object?>([
        PostService.fetchPostById(widget.post.id),
        CommentService.fetchComments(widget.post.id),
      ]);
      if (!mounted) return;
      final post = results[0] as PostModel?;
      final comments = results[1] as List<CommentModel>;
      if (post == null) {
        setState(() {
          _post = null;
          _comments = const [];
          _loading = false;
          _error = 'Rekomendasi tidak ditemukan atau sudah dihapus.';
        });
        return;
      }
      setState(() {
        _post = post;
        _comments = comments;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = describePostError(error);
      });
    }
  }

  Future<void> _toggleLike() async {
    final current = _post;
    if (current == null || _liking) return;
    if (!AuthService.isLoggedIn) {
      final loggedIn = await showAuthDialog(context);
      if (!loggedIn || !mounted) return;
    }
    final wantLiked = !current.isLiked;
    setState(() {
      _liking = true;
      _post = current.copyWith(
        isLiked: wantLiked,
        likeCount: current.likeCount + (wantLiked ? 1 : -1),
      );
    });
    try {
      await PostService.setLike(postId: current.id, liked: wantLiked);
    } catch (error) {
      if (!mounted) return;
      setState(() => _post = current);
      _showMessage('Gagal memperbarui suka: ${describePostError(error)}');
    } finally {
      if (mounted) setState(() => _liking = false);
    }
  }

  Future<void> _sendComment() async {
    final post = _post;
    if (post == null || _sending) return;
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) {
      _showMessage('Tulis komentar dulu.');
      return;
    }
    if (!AuthService.isLoggedIn) {
      final loggedIn = await showAuthDialog(context);
      if (!loggedIn || !mounted) return;
    }
    setState(() => _sending = true);
    try {
      CommentModel added = await CommentService.addComment(
        postId: post.id,
        isi: text,
      );
      if (added.username == null) {
        final fallback =
            (AuthService.currentUser?.userMetadata?['username'] as String?)
                ?.trim();
        if (fallback != null && fallback.isNotEmpty) {
          added = CommentModel(
            id: added.id,
            postId: added.postId,
            userId: added.userId,
            isi: added.isi,
            createdAt: added.createdAt,
            username: fallback,
          );
        }
      }
      if (!mounted) return;
      _commentCtrl.clear();
      _commentFocus.unfocus();
      final latest = _post ?? post;
      setState(() {
        _comments = [..._comments, added];
        _post = latest.copyWith(commentCount: latest.commentCount + 1);
      });
    } catch (error) {
      if (!mounted) return;
      _showMessage('Gagal mengirim komentar: ${describePostError(error)}');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;
    final showComposer = !_loading && _error == null && post != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(child: _buildBody(post)),
            if (showComposer) _buildCommentBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.only(left: 10, right: 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          AppBackButton(onPressed: () => Navigator.of(context).maybePop()),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              'Detail Rekomendasi',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.headingSection,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(PostModel? post) {
    if (_loading) {
      return const ColoredBox(
        color: AppColors.surface,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || post == null) {
      return ColoredBox(
        color: AppColors.surface,
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 64),
              child: AppStateMessage(
                icon: Icons.cloud_off_rounded,
                title: 'Gagal memuat detail',
                message: _error ?? 'Rekomendasi tidak dapat ditampilkan.',
                actionLabel: 'Coba Lagi',
                onAction: _load,
              ),
            ),
          ],
        ),
      );
    }

    return ColoredBox(
      color: AppColors.surface,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: AppNetworkImage(
              url: post.fotoUrl,
              semanticLabel: 'Foto ${post.namaTempat}',
              radius: 16,
            ),
          ),
          const SizedBox(height: 12),
          _PlaceInfoRow(post: post),
          const SizedBox(height: 12),
          _InteractionRow(
            post: post,
            liking: _liking,
            onLike: _toggleLike,
            onComment: () => _commentFocus.requestFocus(),
          ),
          const SizedBox(height: 12),
          Text(
            post.deskripsi,
            style: AppText.bodyRegular.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Text('Komentar', style: AppText.headingSection),
          const SizedBox(height: 10),
          if (_comments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Belum ada komentar. Tulis komentar pertamamu di bawah.',
                style: AppText.captionMeta.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            for (var index = 0; index < _comments.length; index++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: index == _comments.length - 1 ? 0 : 10,
                ),
                child: _CommentTile(comment: _comments[index], index: index),
              ),
        ],
      ),
    );
  }

  Widget _buildCommentBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _commentCtrl,
              focusNode: _commentFocus,
              enabled: !_sending,
              maxLines: 1,
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _sendComment(),
              style: AppText.bodyRegular.copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Tulis komentar...',
                hintStyle: AppText.bodyRegular.copyWith(
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: AppColors.background,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                constraints: const BoxConstraints(minHeight: 44),
                border: _commentBorder(AppColors.borderInput),
                enabledBorder: _commentBorder(AppColors.borderInput),
                focusedBorder: _commentBorder(AppColors.primary),
                disabledBorder: _commentBorder(AppColors.borderInput),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _SendButton(sending: _sending, onPressed: _sendComment),
        ],
      ),
    );
  }

  OutlineInputBorder _commentBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(999),
    borderSide: BorderSide(color: color),
  );
}

class _PlaceInfoRow extends StatelessWidget {
  const _PlaceInfoRow({required this.post});

  final PostModel post;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                post.namaTempat,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.detailTitle,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: AppColors.rating,
                  ),
                  const SizedBox(width: 6),
                  Text('${post.rating}', style: AppText.captionMeta),
                  const SizedBox(width: 6),
                  Text(
                    '•',
                    style: AppText.captionMeta.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '@${post.username ?? 'pengguna'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.captionMeta.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        _OpenMapsButton(post: post),
      ],
    );
  }
}

class _OpenMapsButton extends StatelessWidget {
  const _OpenMapsButton({required this.post});

  final PostModel post;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Buka ${post.namaTempat} di Google Maps',
      excludeSemantics: true,
      child: Tooltip(
        message: 'Buka di Google Maps',
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: () => openPostInMaps(context, post),
            radius: 22,
            customBorder: const StadiumBorder(),
            child: SizedBox(
              height: 44,
              child: Center(
                widthFactor: 1,
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: AppColors.inverse,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Buka di Maps',
                        style: AppText.labelPill.copyWith(
                          color: AppColors.inverse,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InteractionRow extends StatelessWidget {
  const _InteractionRow({
    required this.post,
    required this.liking,
    required this.onLike,
    required this.onComment,
  });

  final PostModel post;
  final bool liking;
  final VoidCallback onLike;
  final VoidCallback onComment;

  @override
  Widget build(BuildContext context) {
    final liked = post.isLiked;
    return Row(
      children: [
        _DetailPillButton(
          background: liked ? AppColors.pastelPeach : AppColors.subtle,
          onPressed: liking ? null : onLike,
          tooltip: liked ? 'Batal suka' : 'Suka',
          semanticLabel:
              '${liked ? 'Batal suka' : 'Suka'}, ${post.likeCount} suka',
          foreground: liked ? AppColors.destructive : AppColors.textPrimary,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 15,
                color: liked ? AppColors.like : AppColors.textPrimary,
              ),
              const SizedBox(width: 6),
              Text(
                '${post.likeCount} Suka',
                style: AppText.captionMeta.copyWith(
                  color: liked ? AppColors.destructive : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _DetailPillButton(
          background: AppColors.subtle,
          onPressed: onComment,
          tooltip: 'Tulis komentar',
          semanticLabel: 'Tulis komentar, ${post.commentCount} komentar',
          foreground: AppColors.textPrimary,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.mode_comment_outlined,
                size: 14,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: 6),
              Text(
                '${post.commentCount} Komentar',
                style: AppText.captionMeta.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailPillButton extends StatelessWidget {
  const _DetailPillButton({
    required this.background,
    required this.onPressed,
    required this.tooltip,
    required this.semanticLabel,
    required this.foreground,
    required this.child,
  });

  final Color background;
  final VoidCallback? onPressed;
  final String tooltip;
  final String semanticLabel;
  final Color foreground;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(999),
            splashColor: foreground.withValues(alpha: 0.12),
            child: SizedBox(
              height: 44,
              child: Center(
                widthFactor: 1,
                child: Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment, required this.index});

  final CommentModel comment;
  final int index;

  @override
  Widget build(BuildContext context) {
    final name = (comment.username ?? 'pengguna').trim();
    final initial = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PastelAvatar(
          initial: initial,
          size: 30,
          background: index.isEven
              ? AppColors.pastelBlue
              : AppColors.pastelCream,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '@${name.isEmpty ? 'pengguna' : name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.captionMeta,
              ),
              const SizedBox(height: 2),
              Text(
                comment.isi,
                style: AppText.captionSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.sending, required this.onPressed});

  final bool sending;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: !sending,
      label: 'Kirim komentar',
      excludeSemantics: true,
      child: Tooltip(
        message: 'Kirim komentar',
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: sending ? null : onPressed,
            radius: 22,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: sending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.inverse,
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          size: 16,
                          color: AppColors.inverse,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
