import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class MarketsPage extends StatelessWidget {
  const MarketsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PagePlaceholder(
      title: 'Markets',
      subtitle: 'Live cryptocurrency market data will appear here.',
      icon: Icons.candlestick_chart_rounded,
    );
  }
}

class _PagePlaceholder extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _PagePlaceholder({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          const Expanded(
            child: Center(
              child: Icon(
                Icons.candlestick_chart_rounded,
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