import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../controllers/currency_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/market_asset.dart';
import '../../models/market_candle.dart';
import '../../services/market_history_api_service.dart';
import '../../widgets/currency_selector.dart';

class CoinDetailPage extends StatefulWidget {
  final MarketAsset market;

  const CoinDetailPage({
    super.key,
    required this.market,
  });

  @override
  State<CoinDetailPage> createState() => _CoinDetailPageState();
}

class _CoinDetailPageState extends State<CoinDetailPage> {
  final MarketHistoryApiService _historyService =
      MarketHistoryApiService();

  List<MarketCandle> candles = [];

  bool loading = true;

  String? error;

  String selectedInterval = '1h';

  final Map<String, int> intervalLimits = {
    '15m': 96,
    '1h': 168,
    '4h': 180,
    '1d': 180,
  };

  @override
  void initState() {
    super.initState();

    _loadCandles();
  }

  Future<void> _loadCandles() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await _historyService.getCandles(
        pair: widget.market.pair,
        interval: selectedInterval,
        limit: intervalLimits[selectedInterval] ?? 168,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        candles = result;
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
  Widget build(BuildContext context) {
    final currency = CurrencyController.instance;

    return AnimatedBuilder(
      animation: currency,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: AppColors.background,

          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            elevation: 0,

            toolbarHeight: 82,
            leadingWidth: 78,

            leading: Padding(
              padding: const EdgeInsets.only(
                left: 20,
                top: 12,
                bottom: 12,
              ),
              child: _HoverBackButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),

            titleSpacing: 10,

            title: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.card,
                  child: Text(
                    widget.market.symbol.isNotEmpty
                        ? widget.market.symbol.substring(0, 1)
                        : '?',
                    style: const TextStyle(
                      color: AppColors.primarySoft,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(width: 13),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.market.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        '${widget.market.symbol} • '
                        '${widget.market.pair}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            actions: [
              _buildHeaderPrice(
                currency,
              ),

              const SizedBox(width: 22),

              const Center(
                child: CurrencySelector(),
              ),

              const SizedBox(width: 24),
            ],
          ),

          body: Padding(
            padding: const EdgeInsets.fromLTRB(
              28,
              18,
              28,
              28,
            ),
            child: Column(
              children: [
                _buildStats(
                  currency,
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: _buildPriceChartPanel(
                    currency,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderPrice(
    CurrencyController currency,
  ) {
    final positive = widget.market.change24h >= 0;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            currency.formatFromUsd(
              widget.market.price,
            ),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            '${positive ? '+' : ''}'
            '${widget.market.change24h.toStringAsFixed(2)}%',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: positive
                  ? AppColors.success
                  : AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(
    CurrencyController currency,
  ) {
    return Row(
      children: [
        Expanded(
          child: _DetailStat(
            title: '24h High',
            value: currency.formatFromUsd(
              widget.market.high24h,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _DetailStat(
            title: '24h Low',
            value: currency.formatFromUsd(
              widget.market.low24h,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _DetailStat(
            title: '24h Volume',
            value: _formatVolume(
              widget.market.quoteVolume24h,
              currency,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _DetailStat(
            title: 'Market Pair',
            value: widget.market.pair,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceChartPanel(
    CurrencyController currency,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Chart',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 18),

          _buildIntervalSelector(),

          const SizedBox(height: 16),

          Expanded(
            child: _buildChart(
              currency,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntervalSelector() {
    return Row(
      children: [
        const Text(
          'Interval',
          style: TextStyle(
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(width: 14),

        ...intervalLimits.keys.map(
          (interval) {
            final selected =
                interval == selectedInterval;

            return Padding(
              padding: const EdgeInsets.only(
                right: 8,
              ),
              child: ChoiceChip(
                label: Text(
                  interval,
                ),
                selected: selected,
                onSelected: (_) {
                  if (selected) {
                    return;
                  }

                  setState(() {
                    selectedInterval = interval;
                  });

                  _loadCandles();
                },
              ),
            );
          },
        ),

        const Spacer(),

        if (!loading)
          IconButton(
            tooltip: 'Refresh chart',
            onPressed: _loadCandles,
            icon: const Icon(
              Icons.refresh_rounded,
            ),
          ),
      ],
    );
  }

  Widget _buildChart(
    CurrencyController currency,
  ) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 52,
              color: AppColors.danger,
            ),

            const SizedBox(height: 12),

            const Text(
              'Could not load chart data',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textMuted,
              ),
            ),

            const SizedBox(height: 16),

            FilledButton(
              onPressed: _loadCandles,
              child: const Text(
                'Retry',
              ),
            ),
          ],
        ),
      );
    }

    if (candles.isEmpty) {
      return const Center(
        child: Text(
          'No candle data available',
        ),
      );
    }

    final rate = currency.convertFromUsd(
      1,
    );

    final spots = candles
        .asMap()
        .entries
        .map(
          (entry) {
            final candle = entry.value;

            return CandlestickSpot(
              x: entry.key.toDouble(),
              open: candle.open * rate,
              high: candle.high * rate,
              low: candle.low * rate,
              close: candle.close * rate,
            );
          },
        )
        .toList();

    final lowest = spots
        .map(
          (spot) => spot.low,
        )
        .reduce(
          min,
        );

    final highest = spots
        .map(
          (spot) => spot.high,
        )
        .reduce(
          max,
        );

    final difference =
        highest - lowest;

    final padding = difference == 0
        ? highest * 0.01
        : difference * 0.08;

    final minY =
        lowest - padding;

    final maxY =
        highest + padding;

    return Column(
      children: [
        Expanded(
          child: CandlestickChart(
            CandlestickChartData(
              candlestickSpots: spots,

              minX: 0,

              maxX: (
                spots.length - 1
              ).toDouble(),

              minY: minY,

              maxY: maxY,

              titlesData: const FlTitlesData(
                show: false,
              ),

              borderData: FlBorderData(
                show: false,
              ),

              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (
                  value,
                ) {
                  return const FlLine(
                    color: AppColors.border,
                    strokeWidth: 1,
                  );
                },
              ),

              candlestickPainter:
                  DefaultCandlestickPainter(
                candlestickStyleProvider: (
                  spot,
                  index,
                ) {
                  final bullish =
                      spot.close >= spot.open;

                  final candleColor =
                      bullish
                          ? AppColors.success
                          : AppColors.danger;

                  return CandlestickStyle(
                    lineColor: candleColor,
                    lineWidth: 1.2,
                    bodyStrokeColor:
                        candleColor,
                    bodyStrokeWidth: 1,
                    bodyFillColor:
                        candleColor,
                    bodyWidth: 6,
                    bodyRadius: 1,
                  );
                },
              ),

              candlestickTouchData:
                  CandlestickTouchData(
                enabled: true,
                handleBuiltInTouches: true,
                touchTooltipData:
                    CandlestickTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  maxContentWidth: 180,

                  getTooltipItems: (
                    painter,
                    spot,
                    spotIndex,
                  ) {
                    final symbol =
                        currency
                            .selectedCurrency
                            .symbol;

                    return CandlestickTooltipItem(
                      'O: $symbol'
                      '${_priceText(spot.open)}\n'
                      'H: $symbol'
                      '${_priceText(spot.high)}\n'
                      'L: $symbol'
                      '${_priceText(spot.low)}\n'
                      'C: $symbol'
                      '${_priceText(spot.close)}',
                      textStyle:
                          const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Text(
              _formatDate(
                candles.first.openTime,
              ),
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
              ),
            ),

            const Spacer(),

            Text(
              _formatDate(
                candles.last.openTime,
              ),
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatVolume(
    double usdValue,
    CurrencyController currency,
  ) {
    final converted =
        currency.convertFromUsd(
      usdValue,
    );

    final symbol =
        currency
            .selectedCurrency
            .symbol;

    if (converted >= 1000000000) {
      return '$symbol'
          '${(converted / 1000000000).toStringAsFixed(2)}B';
    }

    if (converted >= 1000000) {
      return '$symbol'
          '${(converted / 1000000).toStringAsFixed(2)}M';
    }

    if (converted >= 1000) {
      return '$symbol'
          '${(converted / 1000).toStringAsFixed(2)}K';
    }

    return '$symbol'
        '${converted.toStringAsFixed(2)}';
  }

  String _priceText(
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

  String _formatDate(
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
        '${twoDigits(date.minute)}';
  }
}

class _HoverBackButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _HoverBackButton({
    required this.onPressed,
  });

  @override
  State<_HoverBackButton> createState() =>
      _HoverBackButtonState();
}

class _HoverBackButtonState
    extends State<_HoverBackButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(
    BuildContext context,
  ) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,

      onEnter: (_) {
        setState(() {
          _hovered = true;
        });
      },

      onExit: (_) {
        setState(() {
          _hovered = false;
          _pressed = false;
        });
      },

      child: GestureDetector(
        behavior: HitTestBehavior.opaque,

        onTapDown: (_) {
          setState(() {
            _pressed = true;
          });
        },

        onTapCancel: () {
          setState(() {
            _pressed = false;
          });
        },

        onTapUp: (_) {
          setState(() {
            _pressed = false;
          });

          widget.onPressed();
        },

        child: AnimatedScale(
          scale: _pressed
              ? 0.92
              : _hovered
                  ? 1.08
                  : 1.0,

          duration: const Duration(
            milliseconds: 130,
          ),

          curve: Curves.easeOut,

          child: AnimatedContainer(
            duration: const Duration(
              milliseconds: 160,
            ),

            curve: Curves.easeOut,

            width: 46,
            height: 46,

            alignment: Alignment.center,

            decoration: BoxDecoration(
              color: _hovered
                  ? AppColors.cardHover
                  : Colors.transparent,

              borderRadius: BorderRadius.circular(
                12,
              ),

              border: Border.all(
                color: _hovered
                    ? AppColors.primary.withValues(
                        alpha: 0.35,
                      )
                    : Colors.transparent,
              ),
            ),

            child: Icon(
              Icons.arrow_back_rounded,

              size: 23,

              color: _hovered
                  ? AppColors.primarySoft
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  final String title;
  final String value;

  const _DetailStat({
    required this.title,
    required this.value,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      height: 90,

      padding: const EdgeInsets.all(
        16,
      ),

      decoration: BoxDecoration(
        color: AppColors.card,

        borderRadius: BorderRadius.circular(
          14,
        ),

        border: Border.all(
          color: AppColors.border,
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}