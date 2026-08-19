import 'dart:async';

import 'package:flutter/material.dart';

import '../../controllers/currency_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/paper_trade.dart';
import '../../services/paper_trading_api_service.dart';
import '../../widgets/currency_selector.dart';


class TradesPage extends StatefulWidget {
  const TradesPage({
    super.key,
  });

  @override
  State<TradesPage> createState() =>
      _TradesPageState();
}


class _TradesPageState
    extends State<TradesPage> {
  final PaperTradingApiService _paperApi =
      PaperTradingApiService();

  List<PaperTrade> trades = [];

  bool loading = true;

  String? error;

  Timer? refreshTimer;


  @override
  void initState() {
    super.initState();

    _loadTrades();

    refreshTimer = Timer.periodic(
      const Duration(
        seconds: 10,
      ),
      (_) {
        _loadTrades(
          showLoading: false,
        );
      },
    );
  }


  @override
  void dispose() {
    refreshTimer?.cancel();

    super.dispose();
  }


  Future<void> _loadTrades({
    bool showLoading = true,
  }) async {
    if (showLoading) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      final result =
          await _paperApi.getTrades();

      if (!mounted) {
        return;
      }

      setState(() {
        trades = result;
        loading = false;
        error = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }


  @override
  Widget build(
    BuildContext context,
  ) {
    return AnimatedBuilder(
      animation:
          CurrencyController.instance,

      builder: (
        context,
        child,
      ) {
        return Padding(
          padding: const EdgeInsets.all(
            28,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              _buildHeader(),

              const SizedBox(
                height: 24,
              ),

              _buildSummary(),

              const SizedBox(
                height: 18,
              ),

              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        );
      },
    );
  }


  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Text(
                'Trades',

                style: TextStyle(
                  fontSize: 30,

                  fontWeight:
                      FontWeight.w700,
                ),
              ),

              SizedBox(
                height: 6,
              ),

              Text(
                'Paper trading execution history',

                style: TextStyle(
                  color:
                      AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),

        const CurrencySelector(),

        const SizedBox(
          width: 10,
        ),

        IconButton(
          tooltip:
              'Refresh trades',

          onPressed:
              loading
                  ? null
                  : () {
                      _loadTrades();
                    },

          icon: const Icon(
            Icons.refresh_rounded,
          ),
        ),
      ],
    );
  }


  Widget _buildSummary() {
    final buyCount = trades
        .where(
          (trade) =>
              trade.side == 'BUY',
        )
        .length;

    final sellCount = trades
        .where(
          (trade) =>
              trade.side == 'SELL',
        )
        .length;

    final totalFees = trades.fold<double>(
      0,
      (
        value,
        trade,
      ) =>
          value + trade.fee,
    );

    final realizedPnl =
        trades.fold<double>(
      0,
      (
        value,
        trade,
      ) =>
          value + trade.realizedPnl,
    );

    final currency =
        CurrencyController.instance;

    return Row(
      children: [
        Expanded(
          child: _TradeSummaryCard(
            title:
                'Total Trades',

            value:
                trades.length.toString(),

            icon:
                Icons.swap_horiz_rounded,
          ),
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(
          child: _TradeSummaryCard(
            title:
                'BUY Orders',

            value:
                buyCount.toString(),

            icon:
                Icons.arrow_downward_rounded,

            valueColor:
                AppColors.success,
          ),
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(
          child: _TradeSummaryCard(
            title:
                'SELL Orders',

            value:
                sellCount.toString(),

            icon:
                Icons.arrow_upward_rounded,

            valueColor:
                AppColors.danger,
          ),
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(
          child: _TradeSummaryCard(
            title:
                'Total Fees',

            value:
                currency.formatFromUsd(
              totalFees,
            ),

            icon:
                Icons.receipt_long_outlined,
          ),
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(
          child: _TradeSummaryCard(
            title:
                'Realized PnL',

            value:
                currency
                    .formatSignedFromUsd(
              realizedPnl,
            ),

            icon:
                Icons
                    .account_balance_outlined,

            valueColor:
                _pnlColor(
              realizedPnl,
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildContent() {
    if (
        loading &&
        trades.isEmpty
    ) {
      return const Center(
        child:
            CircularProgressIndicator(),
      );
    }

    if (
        error != null &&
        trades.isEmpty
    ) {
      return _buildError();
    }

    if (trades.isEmpty) {
      return Container(
        width:
            double.infinity,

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
            const Center(
          child:
              Column(
            mainAxisSize:
                MainAxisSize.min,

            children: [
              Icon(
                Icons
                    .receipt_long_outlined,

                size:
                    54,

                color:
                    AppColors.textMuted,
              ),

              SizedBox(
                height:
                    14,
              ),

              Text(
                'No paper trades yet',

                style:
                    TextStyle(
                  fontSize:
                      16,

                  fontWeight:
                      FontWeight.w600,
                ),
              ),

              SizedBox(
                height:
                    6,
              ),

              Text(
                'Paper BUY and SELL orders will appear here.',

                style:
                    TextStyle(
                  color:
                      AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width:
          double.infinity,

      padding:
          const EdgeInsets.all(
        20,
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
          Row(
            children: [
              const Expanded(
                child:
                    Text(
                  'Trade History',

                  style:
                      TextStyle(
                    fontSize:
                        16,

                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),

              Text(
                '${trades.length} trade'
                '${trades.length == 1 ? '' : 's'}',

                style:
                    const TextStyle(
                  fontSize:
                      11,

                  color:
                      AppColors.textMuted,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 18,
          ),

          const _TradesHeader(),

          const SizedBox(
            height: 12,
          ),

          const Divider(
            height: 1,

            color:
                AppColors.border,
          ),

          Expanded(
            child:
                Scrollbar(
              thumbVisibility:
                  true,

              child:
                  ListView.builder(
                itemCount:
                    trades.length,

                itemBuilder:
                    (
                  context,
                  index,
                ) {
                  return _TradeRow(
                    trade:
                        trades[index],

                    currency:
                        CurrencyController
                            .instance,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize:
            MainAxisSize.min,

        children: [
          const Icon(
            Icons.cloud_off_rounded,

            size: 58,

            color:
                AppColors.danger,
          ),

          const SizedBox(
            height: 14,
          ),

          const Text(
            'Could not load trade history',

            style: TextStyle(
              fontSize: 17,

              fontWeight:
                  FontWeight.w600,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            error ?? '',

            textAlign:
                TextAlign.center,

            style:
                const TextStyle(
              color:
                  AppColors.textMuted,
            ),
          ),

          const SizedBox(
            height: 18,
          ),

          FilledButton.icon(
            onPressed: () {
              _loadTrades();
            },

            icon:
                const Icon(
              Icons.refresh_rounded,
            ),

            label:
                const Text(
              'Retry',
            ),
          ),
        ],
      ),
    );
  }


  static Color _pnlColor(
    double value,
  ) {
    if (value > 0) {
      return AppColors.success;
    }

    if (value < 0) {
      return AppColors.danger;
    }

    return AppColors.textPrimary;
  }
}


class _TradesHeader
    extends StatelessWidget {
  const _TradesHeader();


  @override
  Widget build(
    BuildContext context,
  ) {
    return const Row(
      children: [
        SizedBox(
          width: 55,

          child:
              Text(
            'ID',
            style:
                _style,
          ),
        ),

        Expanded(
          flex: 2,

          child:
              Text(
            'Time',
            style:
                _style,
          ),
        ),

        Expanded(
          flex: 2,

          child:
              Text(
            'Pair',
            style:
                _style,
          ),
        ),

        Expanded(
          child:
              Text(
            'Side',
            style:
                _style,
          ),
        ),

        Expanded(
          flex: 2,

          child:
              Text(
            'Quantity',

            textAlign:
                TextAlign.right,

            style:
                _style,
          ),
        ),

        Expanded(
          flex: 2,

          child:
              Text(
            'Market Price',

            textAlign:
                TextAlign.right,

            style:
                _style,
          ),
        ),

        Expanded(
          flex: 2,

          child:
              Text(
            'Execution',

            textAlign:
                TextAlign.right,

            style:
                _style,
          ),
        ),

        Expanded(
          flex: 2,

          child:
              Text(
            'Notional',

            textAlign:
                TextAlign.right,

            style:
                _style,
          ),
        ),

        Expanded(
          flex: 2,

          child:
              Text(
            'Fee',

            textAlign:
                TextAlign.right,

            style:
                _style,
          ),
        ),

        Expanded(
          flex: 2,

          child:
              Text(
            'Realized PnL',

            textAlign:
                TextAlign.right,

            style:
                _style,
          ),
        ),
      ],
    );
  }


  static const TextStyle _style =
      TextStyle(
    fontSize: 11,

    color:
        AppColors.textMuted,
  );
}


class _TradeRow
    extends StatelessWidget {
  final PaperTrade trade;

  final CurrencyController currency;


  const _TradeRow({
    required this.trade,
    required this.currency,
  });


  @override
  Widget build(
    BuildContext context,
  ) {
    final isBuy =
        trade.side == 'BUY';

    final sideColor =
        isBuy
            ? AppColors.success
            : AppColors.danger;

    return Container(
      padding:
          const EdgeInsets.symmetric(
        vertical: 15,
      ),

      decoration:
          const BoxDecoration(
        border:
            Border(
          bottom:
              BorderSide(
            color:
                AppColors.border,
          ),
        ),
      ),

      child:
          Row(
        children: [
          SizedBox(
            width: 55,

            child:
                Text(
              '#${trade.id}',

              style:
                  const TextStyle(
                fontSize: 11,

                color:
                    AppColors.textMuted,
              ),
            ),
          ),

          Expanded(
            flex: 2,

            child:
                Text(
              _formatTimestamp(
                trade.timestamp,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              style:
                  const TextStyle(
                fontSize: 11,

                color:
                    AppColors.textSecondary,
              ),
            ),
          ),

          Expanded(
            flex: 2,

            child:
                Text(
              trade.pair,

              style:
                  const TextStyle(
                fontSize: 12,

                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child:
                Align(
              alignment:
                  Alignment.centerLeft,

              child:
                  Container(
                padding:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),

                decoration:
                    BoxDecoration(
                  color:
                      sideColor
                          .withValues(
                    alpha:
                        0.10,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),

                child:
                    Text(
                  trade.side,

                  style:
                      TextStyle(
                    fontSize: 10,

                    fontWeight:
                        FontWeight.w700,

                    color:
                        sideColor,
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            flex: 2,

            child:
                Text(
              _formatQuantity(
                trade.quantity,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              textAlign:
                  TextAlign.right,

              style:
                  const TextStyle(
                fontSize: 11,
              ),
            ),
          ),

          Expanded(
            flex: 2,

            child:
                Text(
              currency.formatFromUsd(
                trade.marketPrice,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              textAlign:
                  TextAlign.right,

              style:
                  const TextStyle(
                fontSize: 11,
              ),
            ),
          ),

          Expanded(
            flex: 2,

            child:
                Text(
              currency.formatFromUsd(
                trade.executionPrice,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              textAlign:
                  TextAlign.right,

              style:
                  const TextStyle(
                fontSize: 11,
              ),
            ),
          ),

          Expanded(
            flex: 2,

            child:
                Text(
              currency.formatFromUsd(
                trade.notional,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              textAlign:
                  TextAlign.right,

              style:
                  const TextStyle(
                fontSize: 11,
              ),
            ),
          ),

          Expanded(
            flex: 2,

            child:
                Text(
              currency.formatFromUsd(
                trade.fee,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              textAlign:
                  TextAlign.right,

              style:
                  const TextStyle(
                fontSize: 11,

                color:
                    AppColors.textSecondary,
              ),
            ),
          ),

          Expanded(
            flex: 2,

            child:
                Text(
              currency
                  .formatSignedFromUsd(
                trade.realizedPnl,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              textAlign:
                  TextAlign.right,

              style:
                  TextStyle(
                fontSize: 11,

                fontWeight:
                    FontWeight.w600,

                color:
                    trade.realizedPnl > 0
                        ? AppColors.success
                        : trade.realizedPnl < 0
                            ? AppColors.danger
                            : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }


  static String _formatTimestamp(
    int milliseconds,
  ) {
    final date =
        DateTime
            .fromMillisecondsSinceEpoch(
      milliseconds,
    ).toLocal();

    String twoDigits(
      int value,
    ) =>
        value.toString().padLeft(
          2,
          '0',
        );

    return '${twoDigits(date.day)}.'
        '${twoDigits(date.month)}.'
        '${date.year} '
        '${twoDigits(date.hour)}:'
        '${twoDigits(date.minute)}:'
        '${twoDigits(date.second)}';
  }


  static String _formatQuantity(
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
}


class _TradeSummaryCard
    extends StatelessWidget {
  final String title;

  final String value;

  final IconData icon;

  final Color? valueColor;


  const _TradeSummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    this.valueColor,
  });


  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      height: 104,

      padding:
          const EdgeInsets.all(
        16,
      ),

      decoration:
          BoxDecoration(
        color:
            AppColors.card,

        borderRadius:
            BorderRadius.circular(
          14,
        ),

        border:
            Border.all(
          color:
              AppColors.border,
        ),
      ),

      child:
          Row(
        children: [
          Container(
            width: 40,

            height: 40,

            alignment:
                Alignment.center,

            decoration:
                BoxDecoration(
              color:
                  AppColors.background,

              borderRadius:
                  BorderRadius.circular(
                10,
              ),
            ),

            child:
                Icon(
              icon,

              size: 19,

              color:
                  valueColor ??
                      AppColors.primarySoft,
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child:
                Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style:
                      const TextStyle(
                    fontSize: 11,

                    color:
                        AppColors.textMuted,
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                Text(
                  value,

                  maxLines: 1,

                  overflow:
                      TextOverflow.ellipsis,

                  style:
                      TextStyle(
                    fontSize: 18,

                    fontWeight:
                        FontWeight.w700,

                    color:
                        valueColor ??
                            AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}