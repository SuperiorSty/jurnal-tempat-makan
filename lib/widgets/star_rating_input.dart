import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pemilih rating 1-5. Ikon 24dp dengan area tap 44x44dp per bintang.
class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    super.key,
    required this.rating,
    required this.onChanged,
  });

  final int rating;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var value = 1; value <= 5; value++)
          Semantics(
            button: true,
            selected: value == rating,
            label: 'Beri rating $value bintang',
            excludeSemantics: true,
            child: Tooltip(
              message: 'Beri rating $value bintang',
              excludeFromSemantics: true,
              child: Material(
                type: MaterialType.transparency,
                child: InkResponse(
                  onTap: () => onChanged(value),
                  radius: 22,
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.star_rounded,
                      size: 24,
                      color: value <= rating
                          ? AppColors.rating
                          : AppColors.borderInput,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
