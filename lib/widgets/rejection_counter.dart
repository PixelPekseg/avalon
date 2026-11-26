import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/rules.dart';
import '../theme/app_theme.dart';
import 'design.dart';

/// "Rejected teams" label with five diamond pips.
class RejectionCounter extends StatelessWidget {
  const RejectionCounter({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final label = s.rejections(count, maxRejections);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        children: [
          Expanded(
            child: Text(
              caps(s.rejectionsLabel),
              style: AppText.display(12, color: AppColors.steel, spacing: 3),
            ),
          ),
          for (var i = 0; i < maxRejections; i++)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                Suits.diamond,
                style: TextStyle(
                  fontSize: 18,
                  color:
                      i < count ? AppColors.crimson : const Color(0xFF34373C),
                  shadows: i < count
                      ? [
                          Shadow(
                            color: AppColors.crimson.withValues(alpha: 0.6),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
