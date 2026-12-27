import 'package:flutter/material.dart';

import '../models/post_model.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

/// Kartu feed horizontal 101dp untuk "Semua Rekomendasi" di Beranda.
class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, required this.onOpen});

  final PostModel post;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final review = post.deskripsi.trim();
    return SizedBox(
      height: 101,
      child: DecoratedBox(
        decoration: appCardDecoration(),
        child: Stack(
          children: [
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onOpen,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 78,
                          height: 78,
                          child: AppNetworkImage(
                            url: post.fotoUrl,
                            semanticLabel: 'Foto ${post.namaTempat}',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 85,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  post.namaTempat,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.titleCard,
                                ),
                                const SizedBox(height: 2),
                                Expanded(
                                  child: Text(
                                    review.isEmpty
                                        ? 'Belum ada review.'
                                        : review,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.captionSmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 28,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 13,
                                        color: AppColors.rating,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${post.rating}',
                                        style: AppText.captionMeta,
                                      ),
                                      const SizedBox(width: 10),
                                      const Icon(
                                        Icons.favorite_rounded,
                                        size: 13,
                                        color: AppColors.like,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${post.likeCount}',
                                        style: AppText.captionMeta.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const Spacer(),
                                      const IgnorePointer(
                                        child: _MapsPillVisual(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              width: 69,
              height: 44,
              child: OverlayTapTarget(
                label: 'Buka ${post.namaTempat} di Google Maps',
                onTap: () => openPostInMaps(context, post),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu vertikal 168x171 untuk carousel "Terbaru di Sekitar".
class PostCarouselCard extends StatelessWidget {
  const PostCarouselCard({
    super.key,
    required this.post,
    required this.badgeColor,
    required this.onOpen,
  });

  final PostModel post;
  final Color badgeColor;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 168,
      height: 171,
      child: DecoratedBox(
        decoration: appCardDecoration(),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onOpen,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 108,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AppNetworkImage(
                            url: post.fotoUrl,
                            semanticLabel: 'Foto ${post.namaTempat}',
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: _RatingBadge(
                            rating: post.rating,
                            background: badgeColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          post.namaTempat,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.carouselPlace,
                        ),
                        Text(
                          '@${post.username ?? 'pengguna'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.captionSmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating, required this.background});

  final int rating;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Rating $rating dari 5',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, size: 12, color: AppColors.rating),
            const SizedBox(width: 3),
            Text(
              '$rating',
              style: AppText.labelPill.copyWith(color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapsPillVisual extends StatelessWidget {
  const _MapsPillVisual();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 53),
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Maps',
        style: AppText.labelPill.copyWith(color: AppColors.inverse),
      ),
    );
  }
}
