import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class AppPanel extends StatelessWidget {
  final String title;
  final Widget child;
  final double? height;

  const AppPanel({
    super.key,
    required this.title,
    required this.child,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          if (height != null)
            Expanded(child: child)
          else
            child,
        ],
      ),
    );
  }
}