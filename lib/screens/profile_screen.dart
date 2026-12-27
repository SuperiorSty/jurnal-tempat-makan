import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/post_model.dart';
import '../services/auth_service.dart';
import '../services/post_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_dialog.dart';
import '../widgets/edit_post_dialog.dart';
import '../widgets/ui_kit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onAddPost,
    required this.onPostsChanged,
  });

  /// Pindah ke tab Tambah Rekomendasi.
  final VoidCallback onAddPost;

  /// Dipanggil setelah edit/hapus supaya Beranda ikut refresh.
  final VoidCallback onPostsChanged;

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  List<PostModel> _posts = [];
  int _totalLikes = 0;
  bool _loading = false;
  String? _error;
  String? _loadedUserId;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _load();
    _authSub = AuthService.authStateChanges.listen((state) {
      if (state.event == AuthChangeEvent.signedIn ||
          state.event == AuthChangeEvent.signedOut) {
        _load();
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  /// Dipanggil MainShell setelah post baru tersimpan.
  Future<void> refresh() => _load();

  Future<void> _load() async {
    final user = AuthService.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        _posts = [];
        _totalLikes = 0;
        _loading = false;
        _error = null;
        _loadedUserId = null;
      });
      return;
    }

    final switchedUser = _loadedUserId != user.id;
    final showSpinner = switchedUser || _posts.isEmpty;
    setState(() {
      if (switchedUser) _posts = [];
      _loading = showSpinner;
      _error = null;
    });

    try {
      final result = await PostService.fetchMyPosts();
      if (!mounted) return;
      // Abaikan hasil lama kalau akun berganti saat data sedang dimuat.
      if (AuthService.currentUser?.id != user.id) return;
      setState(() {
        _posts = result.posts;
        _totalLikes = result.totalLikes;
        _loadedUserId = user.id;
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
          SnackBar(content: Text('Gagal memperbarui postingan: $message')),
        );
      }
    }
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      await AuthService.signOut();
    } on AuthException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal logout: ${e.message}')));
    }
  }

  Future<void> _editPost(PostModel post) async {
    final updated = await showEditPostDialog(context, post);
    if (!updated || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Rekomendasi berhasil diperbarui.')),
      );
    widget.onPostsChanged();
    await _load();
  }

  Future<void> _confirmDelete(PostModel post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus rekomendasi?'),
        content: Text(
          '"${post.namaTempat}" akan dihapus permanen beserta fotonya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.destructive,
              foregroundColor: AppColors.inverse,
              textStyle: AppText.labelButton,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await PostService.deletePost(postId: post.id, fotoUrl: post.fotoUrl);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Rekomendasi dihapus.')));
      widget.onPostsChanged();
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus: ${describePostError(error)}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: user == null
                  ? _buildNotLoggedIn(context)
                  : _buildProfile(context, user),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.centerLeft,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Text('Profil', style: AppText.headingPlace),
    );
  }

  Widget _buildNotLoggedIn(BuildContext context) {
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 84),
          child: AppStateMessage(
            icon: Icons.lock_outline_rounded,
            title: 'Belum login',
            message: 'Masuk dulu untuk melihat profil dan postinganmu.',
            actionLabel: 'Masuk',
            onAction: () => showAuthDialog(context),
          ),
        ),
      ],
    );
  }

  Widget _buildProfile(BuildContext context, User user) {
    final username = ((user.userMetadata?['username'] as String?) ?? '').trim();
    final displayName = username.isEmpty ? 'pengguna' : username;
    final email = user.email ?? '';
    final loadingStats = _loading && _posts.isEmpty;
    final statsUnavailable = _error != null && _posts.isEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _ProfileInfoCard(username: displayName, email: email),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Total Postingan',
                  value: loadingStats ? null : _posts.length,
                  loading: loadingStats,
                  unavailable: statsUnavailable,
                  background: AppColors.pastelBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Total Like',
                  value: loadingStats ? null : _totalLikes,
                  loading: loadingStats,
                  unavailable: statsUnavailable,
                  background: AppColors.pastelPeach,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SectionHeader(
            count: _posts.isEmpty || loadingStats || statsUnavailable
                ? null
                : _posts.length,
          ),
          const SizedBox(height: 8),
          _buildPostsSection(),
          const SizedBox(height: 24),
          AppOutlinedButton(
            label: 'Logout',
            icon: Icons.logout_rounded,
            onPressed: () => _signOut(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsSection() {
    if (_loading && _posts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null && _posts.isEmpty) {
      return AppStateMessage(
        icon: Icons.cloud_off_rounded,
        title: 'Gagal memuat postingan',
        message: _error!,
        actionLabel: 'Coba Lagi',
        onAction: _load,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      );
    }
    if (_posts.isEmpty) {
      return AppStateMessage(
        icon: Icons.restaurant_menu_rounded,
        title: 'Belum ada postingan.',
        message: 'Bagikan tempat makan favoritmu lewat tombol di bawah.',
        actionLabel: 'Tambah Rekomendasi',
        onAction: widget.onAddPost,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final post in _posts)
              SizedBox(
                width: itemWidth,
                child: _ProfilePostCard(
                  post: post,
                  onEdit: () => _editPost(post),
                  onDelete: () => _confirmDelete(post),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ProfileInfoCard extends StatelessWidget {
  const _ProfileInfoCard({required this.username, required this.email});

  final String username;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 70),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: appCardDecoration(radius: 16),
      child: Row(
        children: [
          PastelAvatar(
            initial: username,
            size: 48,
            border: true,
            textStyle: AppText.headingPlace,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '@$username',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.headingPlace,
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.captionMeta.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.loading,
    required this.unavailable,
    required this.background,
  });

  final String label;
  final int? value;
  final bool loading;
  final bool unavailable;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final String semanticsLabel;
    if (loading) {
      semanticsLabel = 'Memuat $label';
    } else if (unavailable || value == null) {
      semanticsLabel = '$label belum tersedia';
    } else {
      semanticsLabel = '$label: $value';
    }
    return Semantics(
      container: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Container(
        height: 66,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 26,
              child: Center(
                child: loading
                    ? Container(
                        width: 32,
                        height: 18,
                        decoration: BoxDecoration(
                          color: AppColors.navIndicator,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      )
                    : Text(
                        unavailable || value == null ? '-' : '$value',
                        style: AppText.headingPage.copyWith(
                          color: unavailable || value == null
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.captionMeta.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({this.count});

  final int? count;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Postingan Saya',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.headingSection,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Text(
              '$count terbaru',
              style: AppText.captionSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfilePostCard extends StatelessWidget {
  const _ProfilePostCard({
    required this.post,
    required this.onEdit,
    required this.onDelete,
  });

  final PostModel post;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: DecoratedBox(
        decoration: appCardDecoration(radius: 16, shadow: false),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
                  child: SizedBox(
                    height: 80,
                    child: AppNetworkImage(
                      url: post.fotoUrl,
                      semanticLabel: 'Foto ${post.namaTempat}',
                      radius: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    post.namaTempat,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.captionMeta,
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: IgnorePointer(
                    child: Row(
                      children: [
                        Expanded(
                          child: _ActionVisual(
                            background: AppColors.subtle,
                            icon: Icons.edit_outlined,
                            color: AppColors.textPrimary,
                            label: 'Edit',
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _ActionVisual(
                            background: AppColors.pastelPeach,
                            icon: Icons.delete_outline_rounded,
                            color: AppColors.destructive,
                            label: 'Hapus',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Area tap 44dp di atas tombol visual 24dp.
            Positioned(
              left: 6,
              right: 6,
              bottom: 0,
              height: 44,
              child: Row(
                children: [
                  Expanded(
                    child: OverlayTapTarget(
                      label: 'Edit ${post.namaTempat}',
                      onTap: onEdit,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: OverlayTapTarget(
                      label: 'Hapus ${post.namaTempat}',
                      onTap: onDelete,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionVisual extends StatelessWidget {
  const _ActionVisual({
    required this.background,
    required this.icon,
    required this.color,
    required this.label,
  });

  final Color background;
  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.captionSmall.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
