import 'package:flutter/material.dart';

import '../controllers/currency_controller.dart';
import '../core/theme/app_colors.dart';
import '../models/app_currency.dart';


class CurrencySelector extends StatelessWidget {
  const CurrencySelector({
    super.key,
  });


  @override
  Widget build(BuildContext context) {
    final controller =
        CurrencyController.instance;

    return AnimatedBuilder(
      animation: controller,
      builder: (
        context,
        child,
      ) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius:
                BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<AppCurrency>(
              value:
                  controller.selectedCurrency,

              dropdownColor:
                  AppColors.card,

              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
              ),

              items: AppCurrency.values.map(
                (currency) {
                  return DropdownMenuItem(
                    value: currency,
                    child: Text(
                      '${currency.symbol} ${currency.code}',
                    ),
                  );
                },
              ).toList(),

              onChanged: (currency) {
                if (currency == null) {
                  return;
                }

                final success =
                    controller.setCurrency(
                  currency,
                );

                if (!success) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Exchange rates are not available yet.',
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        );
      },
    );
  }
}