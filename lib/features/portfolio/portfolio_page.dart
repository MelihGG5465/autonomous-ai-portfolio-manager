import 'dart:async';

import 'package:flutter/material.dart';

import '../../controllers/currency_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/paper_account.dart';
import '../../services/paper_trading_api_service.dart';
import '../../widgets/currency_selector.dart';


class PortfolioPage extends StatefulWidget {
  const PortfolioPage({
    super.key,
  });

  @override
  State<PortfolioPage> createState() =>
      _PortfolioPageState();
}


class _PortfolioPageState
    extends State<PortfolioPage> {
  final PaperTradingApiService _paperApi =
      PaperTradingApiService();

  PaperAccount? account;

  bool loading = true;

  String? error;

  Timer? refreshTimer;


  @override
  void initState() {
    super.initState();

    _loadAccount();

    refreshTimer = Timer.periodic(
      const Duration(
        seconds: 10,
      ),
      (_) {
        _loadAccount(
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


  Future<void> _loadAccount({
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
          await _paperApi.getAccount();

      if (!mounted) {
        return;
      }

      setState(() {
        account = result;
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
                'Portfolio',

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
                'Paper trading portfolio and performance',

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
              'Refresh portfolio',

          onPressed: loading
              ? null
              : () {
                  _loadAccount();
                },

          icon: const Icon(
            Icons.refresh_rounded,
          ),
        ),
      ],
    );
  }


  Widget _buildContent() {
    if (
        loading &&
        account == null
    ) {
      return const Center(
        child:
            CircularProgressIndicator(),
      );
    }

    if (
        error != null &&
        account == null
    ) {
      return _buildError();
    }

    final currentAccount =
        account;

    if (currentAccount == null) {
      return const Center(
        child: Text(
          'No portfolio data available',
        ),
      );
    }

    final currency =
        CurrencyController.instance;

    return Column(
      children: [
        _buildSummaryCards(
          currentAccount,
          currency,
        ),

        const SizedBox(
          height: 18,
        ),

        Expanded(
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,

            children: [
              Expanded(
                flex: 2,

                child:
                    _buildPositionsPanel(
                  currentAccount,
                  currency,
                ),
              ),

              const SizedBox(
                width: 18,
              ),

              Expanded(
                child:
                    _buildPerformancePanel(
                  currentAccount,
                  currency,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  Widget _buildSummaryCards(
    PaperAccount account,
    CurrencyController currency,
  ) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            title:
                'Total Equity',

            value:
                currency.formatFromUsd(
              account.equity,
            ),

            icon:
                Icons.account_balance_wallet_outlined,
          ),
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(
          child: _SummaryCard(
            title:
                'Available Cash',

            value:
                currency.formatFromUsd(
              account.cash,
            ),

            icon:
                Icons.payments_outlined,
          ),
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(
          child: _SummaryCard(
            title:
                'Positions Value',

            value:
                currency.formatFromUsd(
              account.positionsValue,
            ),

            icon:
                Icons.pie_chart_outline_rounded,
          ),
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(
          child: _SummaryCard(
            title:
                'Total PnL',

            value:
                currency.formatSignedFromUsd(
              account.totalPnl,
            ),

            subtitle:
                '${account.totalPnlPercent >= 0 ? '+' : ''}'
                '${account.totalPnlPercent.toStringAsFixed(2)}%',

            valueColor:
                account.totalPnl >= 0
                    ? AppColors.success
                    : AppColors.danger,

            icon:
                account.totalPnl >= 0
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
          ),
        ),
      ],
    );
  }


  Widget _buildPositionsPanel(
    PaperAccount account,
    CurrencyController currency,
  ) {
    return _Panel(
      title:
          'Open Positions',

      trailing:
          '${account.positions.length} position'
          '${account.positions.length == 1 ? '' : 's'}',

      child:
          account.positions.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize:
                        MainAxisSize.min,

                    children: [
                      Icon(
                        Icons
                            .inventory_2_outlined,

                        size:
                            48,

                        color:
                            AppColors.textMuted,
                      ),

                      SizedBox(
                        height:
                            12,
                      ),

                      Text(
                        'No open positions',

                        style:
                            TextStyle(
                          color:
                              AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    const _PositionsHeader(),

                    const SizedBox(
                      height: 12,
                    ),

                    const Divider(
                      height: 1,

                      color:
                          AppColors.border,
                    ),

                    Expanded(
                      child: ListView.builder(
                        itemCount:
                            account.positions.length,

                        itemBuilder: (
                          context,
                          index,
                        ) {
                          final position =
                              account.positions[index];

                          return _PositionRow(
                            position:
                                position,

                            currency:
                                currency,
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }


  Widget _buildPerformancePanel(
    PaperAccount account,
    CurrencyController currency,
  ) {
    return _Panel(
      title:
          'Performance',

      child: SingleChildScrollView(
        child: Column(
          children: [
            _MetricRow(
              title:
                  'Starting Balance',

              value:
                  currency.formatFromUsd(
                account.startingCash,
              ),
            ),

            _MetricRow(
              title:
                  'Current Equity',

              value:
                  currency.formatFromUsd(
                account.equity,
              ),
            ),

            _MetricRow(
              title:
                  'Realized PnL',

              value:
                  currency.formatSignedFromUsd(
                account.realizedPnl,
              ),

              color:
                  _pnlColor(
                account.realizedPnl,
              ),
            ),

            _MetricRow(
              title:
                  'Unrealized PnL',

              value:
                  currency.formatSignedFromUsd(
                account.unrealizedPnl,
              ),

              color:
                  _pnlColor(
                account.unrealizedPnl,
              ),
            ),

            _MetricRow(
              title:
                  'Total PnL',

              value:
                  currency.formatSignedFromUsd(
                account.totalPnl,
              ),

              color:
                  _pnlColor(
                account.totalPnl,
              ),
            ),

            _MetricRow(
              title:
                  'Return',

              value:
                  '${account.totalPnlPercent >= 0 ? '+' : ''}'
                  '${account.totalPnlPercent.toStringAsFixed(3)}%',

              color:
                  _pnlColor(
                account.totalPnlPercent,
              ),
            ),

            _MetricRow(
              title:
                  'Trading Fees',

              value:
                  currency.formatFromUsd(
                account.totalFees,
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            Container(
              width:
                  double.infinity,

              padding:
                  const EdgeInsets.all(
                14,
              ),

              decoration:
                  BoxDecoration(
                color:
                    AppColors.background,

                borderRadius:
                    BorderRadius.circular(
                  12,
                ),

                border:
                    Border.all(
                  color:
                      AppColors.border,
                ),
              ),

              child:
                  const Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Icon(
                    Icons
                        .science_outlined,

                    size:
                        17,

                    color:
                        AppColors.primarySoft,
                  ),

                  SizedBox(
                    width:
                        9,
                  ),

                  Expanded(
                    child: Text(
                      'Paper Trading Mode\n'
                      'No real exchange orders are executed.',

                      style:
                          TextStyle(
                        fontSize:
                            11,

                        height:
                            1.5,

                        color:
                            AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
            'Could not load portfolio',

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
              _loadAccount();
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


  Color _pnlColor(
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


class _Panel extends StatelessWidget {
  final String title;

  final String? trailing;

  final Widget child;


  const _Panel({
    required this.title,
    required this.child,
    this.trailing,
  });


  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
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
              Expanded(
                child: Text(
                  title,

                  style:
                      const TextStyle(
                    fontSize:
                        16,

                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),

              if (trailing != null)
                Text(
                  trailing!,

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

          Expanded(
            child:
                child,
          ),
        ],
      ),
    );
  }
}


class _SummaryCard
    extends StatelessWidget {
  final String title;

  final String value;

  final String? subtitle;

  final IconData icon;

  final Color? valueColor;


  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    this.subtitle,
    this.valueColor,
  });


  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      height:
          116,

      padding:
          const EdgeInsets.all(
        17,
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
            width:
                42,

            height:
                42,

            alignment:
                Alignment.center,

            decoration:
                BoxDecoration(
              color:
                  AppColors.background,

              borderRadius:
                  BorderRadius.circular(
                11,
              ),
            ),

            child:
                Icon(
              icon,

              size:
                  20,

              color:
                  AppColors.primarySoft,
            ),
          ),

          const SizedBox(
            width:
                13,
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
                    fontSize:
                        11,

                    color:
                        AppColors.textMuted,
                  ),
                ),

                const SizedBox(
                  height:
                      6,
                ),

                Text(
                  value,

                  maxLines:
                      1,

                  overflow:
                      TextOverflow.ellipsis,

                  style:
                      TextStyle(
                    fontSize:
                        19,

                    fontWeight:
                        FontWeight.w700,

                    color:
                        valueColor ??
                            AppColors.textPrimary,
                  ),
                ),

                if (subtitle != null) ...[
                  const SizedBox(
                    height:
                        3,
                  ),

                  Text(
                    subtitle!,

                    style:
                        TextStyle(
                      fontSize:
                          10,

                      fontWeight:
                          FontWeight.w600,

                      color:
                          valueColor ??
                              AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _PositionsHeader
    extends StatelessWidget {
  const _PositionsHeader();


  @override
  Widget build(
    BuildContext context,
  ) {
    return const Row(
      children: [
        Expanded(
          flex:
              2,

          child:
              Text(
            'Asset',

            style:
                _style,
          ),
        ),

        Expanded(
          flex:
              2,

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
          flex:
              2,

          child:
              Text(
            'Avg Entry',

            textAlign:
                TextAlign.right,

            style:
                _style,
          ),
        ),

        Expanded(
          flex:
              2,

          child:
              Text(
            'Price',

            textAlign:
                TextAlign.right,

            style:
                _style,
          ),
        ),

        Expanded(
          flex:
              2,

          child:
              Text(
            'Value',

            textAlign:
                TextAlign.right,

            style:
                _style,
          ),
        ),

        Expanded(
          flex:
              2,

          child:
              Text(
            'PnL',

            textAlign:
                TextAlign.right,

            style:
                _style,
          ),
        ),
      ],
    );
  }


  static const _style =
      TextStyle(
    fontSize:
        11,

    color:
        AppColors.textMuted,
  );
}


class _PositionRow
    extends StatelessWidget {
  final PaperPosition position;

  final CurrencyController currency;


  const _PositionRow({
    required this.position,
    required this.currency,
  });


  @override
  Widget build(
    BuildContext context,
  ) {
    final positive =
        position.unrealizedPnl >= 0;

    final baseAsset =
        _baseAsset(
      position.pair,
    );

    return Container(
      padding:
          const EdgeInsets.symmetric(
        vertical:
            15,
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
          Expanded(
            flex:
                2,

            child:
                Row(
              children: [
                CircleAvatar(
                  radius:
                      17,

                  backgroundColor:
                      AppColors.background,

                  child:
                      Text(
                    baseAsset.isEmpty
                        ? '?'
                        : baseAsset[0],

                    style:
                        const TextStyle(
                      color:
                          AppColors.primarySoft,

                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(
                  width:
                      10,
                ),

                Expanded(
                  child:
                      Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        baseAsset,

                        maxLines:
                            1,

                        overflow:
                            TextOverflow.ellipsis,

                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),

                      const SizedBox(
                        height:
                            2,
                      ),

                      Text(
                        position.pair,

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
                ),
              ],
            ),
          ),

          Expanded(
            flex:
                2,

            child:
                Text(
              _quantityText(
                position.quantity,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              textAlign:
                  TextAlign.right,

              style:
                  const TextStyle(
                fontSize:
                    12,
              ),
            ),
          ),

          Expanded(
            flex:
                2,

            child:
                Text(
              currency.formatFromUsd(
                position.averageEntryPrice,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              textAlign:
                  TextAlign.right,

              style:
                  const TextStyle(
                fontSize:
                    12,
              ),
            ),
          ),

          Expanded(
            flex:
                2,

            child:
                Text(
              currency.formatFromUsd(
                position.currentPrice,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              textAlign:
                  TextAlign.right,

              style:
                  const TextStyle(
                fontSize:
                    12,
              ),
            ),
          ),

          Expanded(
            flex:
                2,

            child:
                Text(
              currency.formatFromUsd(
                position.marketValue,
              ),

              maxLines:
                  1,

              overflow:
                  TextOverflow.ellipsis,

              textAlign:
                  TextAlign.right,

              style:
                  const TextStyle(
                fontSize:
                    12,

                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            flex:
                2,

            child:
                Column(
              crossAxisAlignment:
                  CrossAxisAlignment.end,

              children: [
                Text(
                  currency
                      .formatSignedFromUsd(
                    position.unrealizedPnl,
                  ),

                  style:
                      TextStyle(
                    fontSize:
                        12,

                    fontWeight:
                        FontWeight.w600,

                    color:
                        positive
                            ? AppColors.success
                            : AppColors.danger,
                  ),
                ),

                const SizedBox(
                  height:
                      2,
                ),

                Text(
                  '${positive ? '+' : ''}'
                  '${position.unrealizedPnlPercent.toStringAsFixed(2)}%',

                  style:
                      TextStyle(
                    fontSize:
                        9,

                    color:
                        positive
                            ? AppColors.success
                            : AppColors.danger,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  static String _baseAsset(
    String pair,
  ) {
    if (
        pair.endsWith(
      'USDT',
    )) {
      return pair.substring(
        0,
        pair.length - 4,
      );
    }

    return pair;
  }


  static String _quantityText(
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


class _MetricRow
    extends StatelessWidget {
  final String title;

  final String value;

  final Color? color;


  const _MetricRow({
    required this.title,
    required this.value,
    this.color,
  });


  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        vertical:
            13,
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
          Expanded(
            child:
                Text(
              title,

              style:
                  const TextStyle(
                fontSize:
                    12,

                color:
                    AppColors.textSecondary,
              ),
            ),
          ),

          Text(
            value,

            style:
                TextStyle(
              fontSize:
                  12,

              fontWeight:
                  FontWeight.w600,

              color:
                  color ??
                      AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}