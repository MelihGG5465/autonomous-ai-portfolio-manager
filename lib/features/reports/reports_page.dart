import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reports',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Daily AI portfolio reports and performance summaries.',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Center(
              child: Icon(
                Icons.assessment_rounded,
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