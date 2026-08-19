import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/market_asset.dart';
import '../../../models/paper_account.dart';
import '../../../models/paper_trade.dart';
import '../../../services/paper_trading_api_service.dart';


class PaperOrderPanel extends StatefulWidget {
  final MarketAsset market;

  const PaperOrderPanel({
    super.key,
    required this.market,
  });

  @override
  State<PaperOrderPanel> createState() =>
      _PaperOrderPanelState();
}


class _PaperOrderPanelState
    extends State<PaperOrderPanel> {
  final PaperTradingApiService _paperApi =
      PaperTradingApiService();

  final TextEditingController _amountController =
      TextEditingController();

  PaperAccount? account;

  String selectedSide = 'BUY';

  String selectedAmountType = 'QUOTE';

  bool loadingAccount = true;

  bool executing = false;

  String? error;


  @override
  void initState() {
    super.initState();

    _loadAccount();
  }


  @override
  void dispose() {
    _amountController.dispose();

    super.dispose();
  }


  String get baseAsset {
    final pair = widget.market.pair;

    if (pair.endsWith('USDT')) {
      return pair.substring(
        0,
        pair.length - 4,
      );
    }

    return widget.market.symbol;
  }


  PaperPosition? get currentPosition {
    final currentAccount = account;

    if (currentAccount == null) {
      return null;
    }

    for (final position
        in currentAccount.positions) {
      if (
          position.pair ==
          widget.market.pair
      ) {
        return position;
      }
    }

    return null;
  }


  double get availableBase {
    return currentPosition?.quantity ?? 0;
  }


  Future<void> _loadAccount() async {
    try {
      final result =
          await _paperApi.getAccount();

      if (!mounted) {
        return;
      }

      setState(() {
        account = result;
        loadingAccount = false;
        error = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        loadingAccount = false;
        error = e.toString();
      });
    }
  }


  Future<void> _executeOrder() async {
    final rawAmount =
        _amountController.text
            .trim()
            .replaceAll(',', '.');

    final amount =
        double.tryParse(
      rawAmount,
    );

    if (
        amount == null ||
        amount <= 0
    ) {
      _showMessage(
        'Enter a valid amount.',
        isError: true,
      );

      return;
    }

    setState(() {
      executing = true;
      error = null;
    });

    try {
      final PaperTrade trade =
          await _paperApi.createMarketOrder(
        pair:
            widget.market.pair,

        side:
            selectedSide,

        amount:
            amount,

        amountType:
            selectedAmountType,
      );

      await _loadAccount();

      if (!mounted) {
        return;
      }

      _amountController.clear();

      _showMessage(
        '${trade.side} executed: '
        '${_quantityText(trade.quantity)} '
        '$baseAsset',
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      _showMessage(
        e.toString().replaceFirst(
          'Exception: ',
          '',
        ),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          executing = false;
        });
      }
    }
  }


  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content:
            Text(
          message,
        ),

        backgroundColor:
            isError
                ? AppColors.danger
                : AppColors.success,

        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }


  void _setPercentage(
    double percentage,
  ) {
    final currentAccount =
        account;

    if (currentAccount == null) {
      return;
    }

    double value;

    if (selectedSide == 'BUY') {
      if (selectedAmountType == 'QUOTE') {
        value =
            currentAccount.cash *
            percentage;
      } else {
        value =
            (
              currentAccount.cash *
              percentage
            ) /
            widget.market.price;
      }
    } else {
      final position =
          currentPosition;

      if (position == null) {
        value = 0;
      } else if (
          selectedAmountType ==
          'BASE'
      ) {
        value =
            position.quantity *
            percentage;
      } else {
        value =
            position.marketValue *
            percentage;
      }
    }

    _amountController.text =
        _amountText(
      value,
    );
  }


  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width:
          double.infinity,

      padding:
          const EdgeInsets.all(
        18,
      ),

      decoration:
          BoxDecoration(
        color:
            AppColors.card,

        borderRadius:
            BorderRadius.circular(
          16,
        ),

        border:
            Border.all(
          color:
              AppColors.border,
        ),
      ),

      child:
          Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          _buildHeader(),

          const SizedBox(
            height: 16,
          ),

          if (loadingAccount)
            const LinearProgressIndicator()
          else ...[
            _buildBalanceInfo(),

            const SizedBox(
              height: 14,
            ),

            _buildOrderControls(),
          ],
        ],
      ),
    );
  }


  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(
          Icons.swap_horiz_rounded,

          size: 20,

          color:
              AppColors.primarySoft,
        ),

        const SizedBox(
          width: 8,
        ),

        const Text(
          'Paper Order',

          style:
              TextStyle(
            fontSize:
                16,

            fontWeight:
                FontWeight.w600,
          ),
        ),

        const Spacer(),

        Container(
          padding:
              const EdgeInsets.symmetric(
            horizontal:
                9,

            vertical:
                4,
          ),

          decoration:
              BoxDecoration(
            color:
                AppColors.primary
                    .withValues(
              alpha:
                  0.10,
            ),

            borderRadius:
                BorderRadius.circular(
              20,
            ),
          ),

          child:
              const Text(
            'SIMULATION',

            style:
                TextStyle(
              fontSize:
                  9,

              fontWeight:
                  FontWeight.w700,

              color:
                  AppColors.primarySoft,
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildBalanceInfo() {
    final currentAccount =
        account;

    if (currentAccount == null) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Expanded(
          child: _InfoBox(
            title:
                'Available Cash',

            value:
                '${currentAccount.cash.toStringAsFixed(2)} USDT',
          ),
        ),

        const SizedBox(
          width: 10,
        ),

        Expanded(
          child: _InfoBox(
            title:
                'Available $baseAsset',

            value:
                '${_quantityText(availableBase)} $baseAsset',
          ),
        ),
      ],
    );
  }


  Widget _buildOrderControls() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child:
                  _SideButton(
                label:
                    'BUY',

                selected:
                    selectedSide == 'BUY',

                color:
                    AppColors.success,

                onTap: () {
                  setState(() {
                    selectedSide = 'BUY';
                  });
                },
              ),
            ),

            const SizedBox(
              width:
                  10,
            ),

            Expanded(
              child:
                  _SideButton(
                label:
                    'SELL',

                selected:
                    selectedSide == 'SELL',

                color:
                    AppColors.danger,

                onTap: () {
                  setState(() {
                    selectedSide = 'SELL';
                  });
                },
              ),
            ),
          ],
        ),

        const SizedBox(
          height: 14,
        ),

        Row(
          children: [
            Expanded(
              flex:
                  3,

              child:
                  TextField(
                controller:
                    _amountController,

                keyboardType:
                    const TextInputType
                        .numberWithOptions(
                  decimal:
                      true,
                ),

                decoration:
                    InputDecoration(
                  labelText:
                      'Amount',

                  hintText:
                      selectedAmountType ==
                              'QUOTE'
                          ? '1000'
                          : '0.01',

                  filled:
                      true,

                  fillColor:
                      AppColors.background,

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      10,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(
              width:
                  10,
            ),

            Expanded(
              flex:
                  2,

              child:
                  DropdownButtonFormField<
                      String>(
                initialValue:
                    selectedAmountType,

                decoration:
                    InputDecoration(
                  labelText:
                      'Amount Type',

                  filled:
                      true,

                  fillColor:
                      AppColors.background,

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      10,
                    ),
                  ),
                ),

                items: [
                  const DropdownMenuItem(
                    value:
                        'QUOTE',

                    child:
                        Text(
                      'USDT',
                    ),
                  ),

                  DropdownMenuItem(
                    value:
                        'BASE',

                    child:
                        Text(
                      baseAsset,
                    ),
                  ),
                ],

                onChanged: executing
                    ? null
                    : (
                        value,
                      ) {
                        if (value == null) {
                          return;
                        }

                        setState(() {
                          selectedAmountType =
                              value;
                        });
                      },
              ),
            ),
          ],
        ),

        const SizedBox(
          height:
              10,
        ),

        Row(
          children: [
            _PercentageButton(
              label:
                  '25%',

              onTap: () {
                _setPercentage(
                  0.25,
                );
              },
            ),

            const SizedBox(
              width:
                  7,
            ),

            _PercentageButton(
              label:
                  '50%',

              onTap: () {
                _setPercentage(
                  0.50,
                );
              },
            ),

            const SizedBox(
              width:
                  7,
            ),

            _PercentageButton(
              label:
                  '75%',

              onTap: () {
                _setPercentage(
                  0.75,
                );
              },
            ),

            const SizedBox(
              width:
                  7,
            ),

            _PercentageButton(
              label:
                  '100%',

              onTap: () {
                _setPercentage(
                  1,
                );
              },
            ),

            const Spacer(),

            Text(
              selectedAmountType ==
                      'QUOTE'
                  ? 'Order currency: USDT'
                  : 'Order asset: $baseAsset',

              style:
                  const TextStyle(
                fontSize:
                    10,

                color:
                    AppColors.textMuted,
              ),
            ),
          ],
        ),

        const SizedBox(
          height:
              14,
        ),

        SizedBox(
          width:
              double.infinity,

          height:
              44,

          child:
              FilledButton(
            onPressed:
                executing
                    ? null
                    : _executeOrder,

            style:
                FilledButton.styleFrom(
              backgroundColor:
                  selectedSide == 'BUY'
                      ? AppColors.success
                      : AppColors.danger,

              foregroundColor:
                  Colors.white,
            ),

            child:
                executing
                    ? const SizedBox(
                        width:
                            20,

                        height:
                            20,

                        child:
                            CircularProgressIndicator(
                          strokeWidth:
                              2,

                          color:
                              Colors.white,
                        ),
                      )
                    : Text(
                        'Execute Paper $selectedSide',
                      ),
          ),
        ),

        const SizedBox(
          height:
              10,
        ),

        const Row(
          children: [
            Icon(
              Icons
                  .info_outline_rounded,

              size:
                  13,

              color:
                  AppColors.textMuted,
            ),

            SizedBox(
              width:
                  6,
            ),

            Expanded(
              child:
                  Text(
                'Paper order only. No real exchange order is sent. '
                'Execution price includes simulated fee and slippage.',

                style:
                    TextStyle(
                  fontSize:
                      9,

                  color:
                      AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }


  String _quantityText(
    double value,
  ) {
    if (value >= 1000) {
      return value.toStringAsFixed(
        2,
      );
    }

    if (value >= 1) {
      return value.toStringAsFixed(
        4,
      );
    }

    return value.toStringAsFixed(
      8,
    );
  }


  String _amountText(
    double value,
  ) {
    if (selectedAmountType == 'QUOTE') {
      return value.toStringAsFixed(
        2,
      );
    }

    return value.toStringAsFixed(
      8,
    );
  }
}


class _InfoBox extends StatelessWidget {
  final String title;

  final String value;

  const _InfoBox({
    required this.title,
    required this.value,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding:
          const EdgeInsets.all(
        11,
      ),

      decoration:
          BoxDecoration(
        color:
            AppColors.background,

        borderRadius:
            BorderRadius.circular(
          10,
        ),

        border:
            Border.all(
          color:
              AppColors.border,
        ),
      ),

      child:
          Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Text(
            title,

            style:
                const TextStyle(
              fontSize:
                  9,

              color:
                  AppColors.textMuted,
            ),
          ),

          const SizedBox(
            height:
                4,
          ),

          Text(
            value,

            maxLines:
                1,

            overflow:
                TextOverflow.ellipsis,

            style:
                const TextStyle(
              fontSize:
                  12,

              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}


class _SideButton extends StatelessWidget {
  final String label;

  final bool selected;

  final Color color;

  final VoidCallback onTap;

  const _SideButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return InkWell(
      onTap:
          onTap,

      borderRadius:
          BorderRadius.circular(
        10,
      ),

      child:
          AnimatedContainer(
        duration:
            const Duration(
          milliseconds:
              150,
        ),

        height:
            38,

        alignment:
            Alignment.center,

        decoration:
            BoxDecoration(
          color:
              selected
                  ? color.withValues(
                      alpha:
                          0.15,
                    )
                  : AppColors.background,

          borderRadius:
              BorderRadius.circular(
            10,
          ),

          border:
              Border.all(
            color:
                selected
                    ? color
                    : AppColors.border,
          ),
        ),

        child:
            Text(
          label,

          style:
              TextStyle(
            fontSize:
                12,

            fontWeight:
                FontWeight.w700,

            color:
                selected
                    ? color
                    : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}


class _PercentageButton
    extends StatelessWidget {
  final String label;

  final VoidCallback onTap;

  const _PercentageButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return InkWell(
      onTap:
          onTap,

      borderRadius:
          BorderRadius.circular(
        7,
      ),

      child:
          Container(
        padding:
            const EdgeInsets.symmetric(
          horizontal:
              9,

          vertical:
              5,
        ),

        decoration:
            BoxDecoration(
          color:
              AppColors.background,

          borderRadius:
              BorderRadius.circular(
            7,
          ),

          border:
              Border.all(
            color:
                AppColors.border,
          ),
        ),

        child:
            Text(
          label,

          style:
              const TextStyle(
            fontSize:
                9,

            color:
                AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}