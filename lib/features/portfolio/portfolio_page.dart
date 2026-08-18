import 'package:flutter/material.dart';

import '../../controllers/currency_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/portfolio_asset.dart';
import '../../widgets/app_panel.dart';
import '../../widgets/stat_card.dart';

class PortfolioPage extends StatelessWidget {
  const PortfolioPage({super.key});

  static const assets = [
    PortfolioAsset(
      symbol: 'USD',
      name: 'Cash',
      amount: 5500,
      price: 1,
      value: 5500,
      allocation: 55,
      dailyChange: 0,
    ),
    PortfolioAsset(
      symbol: 'BTC',
      name: 'Bitcoin',
      amount: 0.025,
      price: 100000,
      value: 2500,
      allocation: 25,
      dailyChange: 2.35,
    ),
    PortfolioAsset(
      symbol: 'ETH',
      name: 'Ethereum',
      amount: 0.50,
      price: 3000,
      value: 1500,
      allocation: 15,
      dailyChange: 1.42,
    ),
    PortfolioAsset(
      symbol: 'SOL',
      name: 'Solana',
      amount: 2.5,
      price: 200,
      value: 500,
      allocation: 5,
      dailyChange: -1.12,
    ),
  ];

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
                'Portfolio',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Current asset allocation and portfolio performance',
                style: TextStyle(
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
                    subtitle: 'Current total value',
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                  StatCard(
                    title: 'Invested',
                    value: currency.formatFromUsd(
                      4500,
                    ),
                    subtitle: '45% invested',
                    icon: Icons.pie_chart_outline,
                  ),
                  StatCard(
                    title: 'Cash',
                    value: currency.formatFromUsd(
                      5500,
                    ),
                    subtitle: '55% available',
                    icon: Icons.payments_outlined,
                  ),
                  StatCard(
                    title: '24h P&L',
                    value: currency.formatSignedFromUsd(
                      86.40,
                    ),
                    subtitle: '+0.86%',
                    valueColor: AppColors.success,
                    icon: Icons.trending_up,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              AppPanel(
                title: 'Assets',
                child: Column(
                  children: [
                    const PortfolioHeader(),

                    const Divider(
                      height: 28,
                      color: AppColors.border,
                    ),

                    ...assets.map(
                      (asset) => PortfolioAssetRow(
                        asset: asset,
                      ),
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

class PortfolioHeader extends StatelessWidget {
  const PortfolioHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            'Asset',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            'Price',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            'Holdings',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            'Value',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            'Allocation',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            '24h',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class PortfolioAssetRow extends StatelessWidget {
  final PortfolioAsset asset;

  const PortfolioAssetRow({
    super.key,
    required this.asset,
  });

  @override
  Widget build(BuildContext context) {
    final currency = CurrencyController.instance;
    final positive = asset.dailyChange >= 0;

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: AppColors.background,
                  child: Text(
                    asset.symbol.substring(0, 1),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primarySoft,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      asset.symbol,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: Text(
              currency.formatFromUsd(
                asset.price,
              ),
              textAlign: TextAlign.right,
            ),
          ),

          Expanded(
            child: Text(
              asset.amount.toString(),
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),

          Expanded(
            child: Text(
              currency.formatFromUsd(
                asset.value,
              ),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: Text(
              '${asset.allocation.toStringAsFixed(1)}%',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),

          Expanded(
            child: Text(
              asset.dailyChange == 0
                  ? '0.00%'
                  : '${positive ? '+' : ''}'
                      '${asset.dailyChange.toStringAsFixed(2)}%',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: asset.dailyChange == 0
                    ? AppColors.textMuted
                    : positive
                        ? AppColors.success
                        : AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}