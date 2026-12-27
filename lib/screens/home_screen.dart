import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/post_model.dart';
import '../services/auth_service.dart';
import '../services/post_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_dialog.dart';
import '../widgets/post_card.dart';
import '../widgets/ui_kit.dart';
import 'post_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenProfile,
    required this.onAddPost,
  });

  final VoidCallback onOpenProfile;
  final VoidCallback onAddPost;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  static const _carouselBadgeColors = [
    AppColors.pastelCream,
    AppColors.pastelBlue,
    AppColors.pastelPeach,
  ];

  List<PostModel> _posts = [];
  bool _loading = true;
  String? _error;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _loadPosts();
    _authSub = AuthService.authStateChanges.listen((state) {
      if (state.event == AuthChangeEvent.signedIn ||
          state.event == AuthChangeEvent.signedOut) {
        _loadPosts();
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  /// Dipanggil MainShell setelah post baru tersimpan.
  Future<void> refresh() => _loadPosts();

  Future<void> _loadPosts() async {
    if (_posts.isEmpty && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final posts = await PostService.fetchPosts();
      if (!mounted) return;
      setState(() {
        _posts = posts;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      final message = describePostError(error);
      if (_posts.isEmpty) {
        setState(() {
          _loading = false;
          _error = message;
        });
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui feed: $message')),
        );
      }
    }
  }

  Future<void> _openDetail(PostModel post) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PostDetailScreen(post: post)),
    );
    if (mounted) await _loadPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(onOpenProfile: widget.onOpenProfile),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadPosts,
                      color: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      child: _buildContent(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 72),
            child: AppStateMessage(
              icon: Icons.cloud_off_rounded,
              title: 'Gagal memuat rekomendasi',
              message: _error!,
              actionLabel: 'Coba Lagi',
              onAction: _loadPosts,
            ),
          ),
        ],
      );
    }
    if (_posts.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 72),
            child: AppStateMessage(
              icon: Icons.restaurant_menu_rounded,
              title: 'Belum ada rekomendasi tempat makan.',
              message:
                  'Jadilah yang pertama membagikan tempat makan favoritmu.',
              actionLabel: 'Tambah Rekomendasi',
              onAction: widget.onAddPost,
            ),
          ),
        ],
      );
    }

    final carouselPosts = _posts.take(3).toList();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      children: [
        _SectionHeader(
          title: 'Terbaru di Sekitar',
          trailing: carouselPosts.length > 2
              ? Text(
                  'Geser →',
                  style: AppText.captionSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 171,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: carouselPosts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final post = carouselPosts[index];
              return PostCarouselCard(
                post: post,
                badgeColor:
                    _carouselBadgeColors[index % _carouselBadgeColors.length],
                onOpen: () => _openDetail(post),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        _SectionHeader(
          title: 'Semua Rekomendasi',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.pastelBlue,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${_posts.length} tempat',
              style: AppText.captionSmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (final post in _posts)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: PostCard(post: post, onOpen: () => _openDetail(post)),
          ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Jurnal Tempat Makan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.headingPlace,
            ),
          ),
          const SizedBox(width: 10),
          StreamBuilder<AuthState>(
            stream: AuthService.authStateChanges,
            builder: (context, snapshot) {
              final user =
                  snapshot.data?.session?.user ?? AuthService.currentUser;
              if (user == null) {
                return _LoginPill(onPressed: () => showAuthDialog(context));
              }
              return _ProfileAvatar(
                initial: _initialOf(user),
                onPressed: onOpenProfile,
              );
            },
          ),
        ],
      ),
    );
  }

  String _initialOf(User user) {
    final username = (user.userMetadata?['username'] as String?)?.trim();
    if (username != null && username.isNotEmpty) {
      return username.substring(0, 1);
    }
    final email = user.email;
    if (email != null && email.isNotEmpty) {
      return email.substring(0, 1);
    }
    return '?';
  }
}

class _LoginPill extends StatelessWidget {
  const _LoginPill({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Masuk',
      excludeSemantics: true,
      child: Tooltip(
        message: 'Masuk',
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: onPressed,
            radius: 22,
            customBorder: const StadiumBorder(),
            child: SizedBox(
              height: 44,
              child: Center(
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.borderInput),
                  ),
                  child: Text(
                    'Masuk',
                    style: AppText.captionMeta.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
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

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.initial, required this.onPressed});

  final String initial;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Buka profil',
      excludeSemantics: true,
      child: Tooltip(
        message: 'Buka profil',
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: onPressed,
            radius: 22,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: PastelAvatar(
                  initial: initial,
                  size: 34,
                  border: true,
                  textStyle: AppText.captionMeta.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 20,
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.headingSection,
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }
}
