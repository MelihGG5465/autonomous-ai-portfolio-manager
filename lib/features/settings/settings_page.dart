import 'package:flutter/material.dart';

import '../../widgets/currency_selector.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_panel.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  double riskLevel = 5;
  double maxDailyLoss = 3;
  double maxDrawdown = 10;
  double maxPositionSize = 25;

  bool paperTrading = true;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Configure trading and risk management parameters.',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 28),

        const AppPanel(
  title: 'Display Currency',
  child: Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'Portfolio Currency',
              style: TextStyle(
                fontWeight:
                    FontWeight.w600,
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Text(
              'Choose how monetary values are displayed.',
              style: TextStyle(
                color:
                    AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      CurrencySelector(),
    ],
  ),
),

const SizedBox(
  height: 18,
),


          AppPanel(
            title: 'Trading Mode',
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Paper Trading',
              ),
              subtitle: const Text(
                'No real money will be used.',
              ),
              value: paperTrading,
              activeThumbColor: AppColors.primary,
              onChanged: (value) {
                setState(() {
                  paperTrading = value;
                });
              },
            ),
          ),

          const SizedBox(height: 18),

          AppPanel(
            title: 'Risk Management',
            child: Column(
              children: [
                _RiskSlider(
                  title: 'Risk Level',
                  value: riskLevel,
                  min: 1,
                  max: 10,
                  suffix: '/10',
                  onChanged: (value) {
                    setState(() {
                      riskLevel = value;
                    });
                  },
                ),
                _RiskSlider(
                  title: 'Maximum Daily Loss',
                  value: maxDailyLoss,
                  min: 1,
                  max: 10,
                  suffix: '%',
                  onChanged: (value) {
                    setState(() {
                      maxDailyLoss = value;
                    });
                  },
                ),
                _RiskSlider(
                  title: 'Maximum Drawdown',
                  value: maxDrawdown,
                  min: 5,
                  max: 50,
                  suffix: '%',
                  onChanged: (value) {
                    setState(() {
                      maxDrawdown = value;
                    });
                  },
                ),
                _RiskSlider(
                  title: 'Maximum Position Size',
                  value: maxPositionSize,
                  min: 5,
                  max: 100,
                  suffix: '%',
                  onChanged: (value) {
                    setState(() {
                      maxPositionSize = value;
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RiskSlider extends StatelessWidget {
  final String title;
  final double value;
  final double min;
  final double max;
  final String suffix;
  final ValueChanged<double> onChanged;

  const _RiskSlider({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.suffix,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 20,
      ),
      child: Column(
        children: [
          Row(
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
                '${value.toStringAsFixed(0)}$suffix',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}