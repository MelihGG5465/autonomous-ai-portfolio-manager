import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class TradesPage extends StatelessWidget {
  const TradesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trades',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Executed paper and live trades will appear here.',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Center(
              child: Icon(
                Icons.swap_horiz_rounded,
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