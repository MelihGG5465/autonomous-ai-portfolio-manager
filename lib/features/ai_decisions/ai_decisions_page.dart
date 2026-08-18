import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AIDecisionsPage extends StatelessWidget {
  const AIDecisionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AI Decisions',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'AI-generated BUY, SELL and HOLD proposals.',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Center(
              child: Icon(
                Icons.psychology_alt_rounded,
                size: 80,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}