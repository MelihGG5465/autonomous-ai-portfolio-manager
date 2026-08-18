import 'package:flutter/material.dart';

import '../../controllers/currency_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_panel.dart';
import '../../widgets/stat_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currency = CurrencyController.instance;

    return AnimatedBuilder(
      animation: currency,
      builder: (context, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Autonomous portfolio overview',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 28),

              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  StatCard(
                    title: 'Portfolio Value',
                    value: currency.formatFromUsd(
                      10000,
                    ),
                    subtitle: 'Paper trading balance',
                    icon: Icons.account_balance_wallet_outlined,
                  ),

                  StatCard(
                    title: 'Daily P&L',
                    value: currency.formatSignedFromUsd(
                      0,
                    ),
                    subtitle: '0.00%',
                    valueColor: AppColors.success,
                    icon: Icons.trending_up,
                  ),

                  StatCard(
                    title: 'Total P&L',
                    value: currency.formatSignedFromUsd(
                      0,
                    ),
                    subtitle: 'Since inception',
                    valueColor: AppColors.success,
                    icon: Icons.show_chart,
                  ),

                  const StatCard(
                    title: 'Risk Score',
                    value: '0.0 / 10',
                    subtitle: 'Low risk',
                    icon: Icons.shield_outlined,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 850) {
                    return const Column(
                      children: [
                        AppPanel(
                          title: 'Portfolio Performance',
                          height: 310,
                          child: PortfolioChartPlaceholder(),
                        ),
                        SizedBox(height: 18),
                        AppPanel(
                          title: 'AI Market Outlook',
                          height: 310,
                          child: AIMarketOutlook(),
                        ),
                      ],
                    );
                  }

                  return const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: AppPanel(
                          title: 'Portfolio Performance',
                          height: 310,
                          child: PortfolioChartPlaceholder(),
                        ),
                      ),
                      SizedBox(width: 18),
                      Expanded(
                        child: AppPanel(
                          title: 'AI Market Outlook',
                          height: 310,
                          child: AIMarketOutlook(),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 18),

              const AppPanel(
                title: 'System Status',
                child: Column(
                  children: [
                    SystemStatusRow(
                      title: 'Market Data',
                      status: 'Connected',
                      statusColor: AppColors.success,
                    ),
                    SystemStatusRow(
                      title: 'AI Engine',
                      status: 'Offline',
                      statusColor: AppColors.textMuted,
                    ),
                    SystemStatusRow(
                      title: 'Risk Engine',
                      status: 'Ready',
                      statusColor: AppColors.success,
                    ),
                    SystemStatusRow(
                      title: 'Trading Mode',
                      status: 'Paper Trading',
                      statusColor: AppColors.warning,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class PortfolioChartPlaceholder extends StatelessWidget {
  const PortfolioChartPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.show_chart,
              size: 42,
              color: AppColors.textMuted,
            ),
            SizedBox(height: 10),
            Text(
              'Performance chart will appear here',
              style: TextStyle(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AIMarketOutlook extends StatelessWidget {
  const AIMarketOutlook({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.psychology_alt_rounded,
              color: AppColors.primary,
            ),
            SizedBox(width: 10),
            Text(
              'NEUTRAL',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w700,
                color: AppColors.primarySoft,
              ),
            ),
          ],
        ),

        SizedBox(height: 20),

        Text(
          'AI market analysis is currently disabled.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),

        SizedBox(height: 10),

        Text(
          'Market data and AI services will be connected in a later stage.',
          style: TextStyle(
            height: 1.5,
            fontSize: 13,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class SystemStatusRow extends StatelessWidget {
  final String title;
  final String status;
  final Color? statusColor;

  const SystemStatusRow({
    super.key,
    required this.title,
    required this.status,
    this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 9,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            status,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: statusColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}