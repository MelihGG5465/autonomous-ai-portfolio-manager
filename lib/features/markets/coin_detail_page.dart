import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'widgets/paper_order_panel.dart';
import '../../controllers/currency_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/market_asset.dart';
import '../../models/market_candle.dart';
import '../../models/technical_analysis.dart';
import '../../services/market_history_api_service.dart';
import '../../services/technical_analysis_api_service.dart';
import '../../widgets/currency_selector.dart';

class CoinDetailPage extends StatefulWidget {
  final MarketAsset market;

  const CoinDetailPage({
    super.key,
    required this.market,
  });

  @override
  State<CoinDetailPage> createState() =>
      _CoinDetailPageState();
}

class _CoinDetailPageState
    extends State<CoinDetailPage> {
  final MarketHistoryApiService _historyService =
      MarketHistoryApiService();

  final TechnicalAnalysisApiService
      _technicalAnalysisService =
      TechnicalAnalysisApiService();

  final ScrollController _pageScrollController =
      ScrollController();

  List<MarketCandle> candles = [];

  TechnicalAnalysis? technicalAnalysis;

  bool chartLoading = true;
  bool analysisLoading = true;

  String? chartError;
  String? analysisError;

  // =====================================================
  // CHART RANGE / CANDLE
  // =====================================================

  String selectedRange = '1D';
  String selectedInterval = '15m';

  final Map<String, int> rangeMinutes = {
    '1D': 24 * 60,
    '7D': 7 * 24 * 60,
    '1M': 30 * 24 * 60,
    '3M': 90 * 24 * 60,
    '1Y': 365 * 24 * 60,
  };

  final Map<String, int> intervalMinutes = {
    '15m': 15,
    '1h': 60,
    '4h': 4 * 60,
    '1d': 24 * 60,
  };

  final Map<String, String> recommendedIntervals = {
    '1D': '15m',
    '7D': '1h',
    '1M': '4h',
    '3M': '1d',
    '1Y': '1d',
  };

  // =====================================================
  // INIT
  // =====================================================

  @override
  void initState() {
    super.initState();

    _loadAllData();
  }

  @override
  void dispose() {
    _pageScrollController.dispose();

    super.dispose();
  }

  // =====================================================
  // RANGE / CANDLE HELPERS
  // =====================================================

  int _requiredCandleCount(
    String range,
    String interval,
  ) {
    final rangeValue =
        rangeMinutes[range] ??
            (24 * 60);

    final intervalValue =
        intervalMinutes[interval] ??
            60;

    return (
      rangeValue /
      intervalValue
    ).ceil();
  }

  bool _isIntervalAvailable(
    String range,
    String interval,
  ) {
    return _requiredCandleCount(
          range,
          interval,
        ) <=
        500;
  }

  int _candleLimit() {
    final count =
        _requiredCandleCount(
      selectedRange,
      selectedInterval,
    );

    return count.clamp(
      1,
      500,
    );
  }

  void _changeRange(
    String range,
  ) {
    if (
        range ==
        selectedRange
    ) {
      return;
    }

    var newInterval =
        selectedInterval;

    if (!_isIntervalAvailable(
      range,
      newInterval,
    )) {
      newInterval =
          recommendedIntervals[
                range
              ] ??
              '1d';
    }

    setState(() {
      selectedRange =
          range;

      selectedInterval =
          newInterval;
    });

    _loadAllData();
  }

  void _changeInterval(
    String interval,
  ) {
    if (
        interval ==
        selectedInterval
    ) {
      return;
    }

    if (!_isIntervalAvailable(
      selectedRange,
      interval,
    )) {
      return;
    }

    setState(() {
      selectedInterval =
          interval;
    });

    _loadAllData();
  }

  // =====================================================
  // LOAD DATA
  // =====================================================

  Future<void> _loadAllData() async {
    await Future.wait([
      _loadCandles(),
      _loadTechnicalAnalysis(),
    ]);
  }

  Future<void> _loadCandles() async {
    setState(() {
      chartLoading = true;
      chartError = null;
    });

    try {
      final result =
          await _historyService
              .getCandles(
        pair:
            widget.market.pair,

        interval:
            selectedInterval,

        limit:
            _candleLimit(),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        candles =
            result;

        chartLoading =
            false;

        chartError =
            null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        chartLoading =
            false;

        chartError =
            e.toString();
      });
    }
  }

  Future<void>
      _loadTechnicalAnalysis() async {
    setState(() {
      analysisLoading = true;
      analysisError = null;
    });

    try {
      final result =
          await _technicalAnalysisService
              .getTechnicalAnalysis(
        pair:
            widget.market.pair,

        interval:
            selectedInterval,

        limit:
            200,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        technicalAnalysis =
            result;

        analysisLoading =
            false;

        analysisError =
            null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        analysisLoading =
            false;

        analysisError =
            e.toString();
      });
    }
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    final currency =
        CurrencyController.instance;

    return AnimatedBuilder(
      animation:
          currency,

      builder: (
        context,
        child,
      ) {
        return Scaffold(
          backgroundColor:
              AppColors.background,

          appBar: AppBar(
            backgroundColor:
                AppColors.background,

            surfaceTintColor:
                Colors.transparent,

            elevation:
                0,

            toolbarHeight:
                82,

            leadingWidth:
                78,

            leading:
                Padding(
              padding:
                  const EdgeInsets.only(
                left:
                    20,

                top:
                    12,

                bottom:
                    12,
              ),

              child:
                  _HoverBackButton(
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pop();
                },
              ),
            ),

            titleSpacing:
                10,

            title:
                Row(
              children: [
                CircleAvatar(
                  radius:
                      22,

                  backgroundColor:
                      AppColors.card,

                  child:
                      Text(
                    widget.market.symbol
                            .isNotEmpty
                        ? widget
                            .market
                            .symbol
                            .substring(
                              0,
                              1,
                            )
                        : '?',

                    style:
                        const TextStyle(
                      color:
                          AppColors
                              .primarySoft,

                      fontSize:
                          17,

                      fontWeight:
                          FontWeight
                              .w700,
                    ),
                  ),
                ),

                const SizedBox(
                  width:
                      13,
                ),

                Expanded(
                  child:
                      Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    mainAxisSize:
                        MainAxisSize
                            .min,

                    children: [
                      Text(
                        widget
                            .market
                            .name,

                        maxLines:
                            1,

                        overflow:
                            TextOverflow
                                .ellipsis,

                        style:
                            const TextStyle(
                          fontSize:
                              19,

                          fontWeight:
                              FontWeight
                                  .w700,

                          color:
                              AppColors
                                  .textPrimary,
                        ),
                      ),

                      const SizedBox(
                        height:
                            3,
                      ),

                      Text(
                        '${widget.market.symbol} • '
                        '${widget.market.pair}',

                        maxLines:
                            1,

                        overflow:
                            TextOverflow
                                .ellipsis,

                        style:
                            const TextStyle(
                          fontSize:
                              12,

                          color:
                              AppColors
                                  .textMuted,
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

              const SizedBox(
                width:
                    22,
              ),

              const Center(
                child:
                    CurrencySelector(),
              ),

              const SizedBox(
                width:
                    24,
              ),
            ],
          ),

          body:
              Scrollbar(
            controller:
                _pageScrollController,

            thumbVisibility:
                true,

            child:
                SingleChildScrollView(
              controller:
                  _pageScrollController,

              padding:
                  const EdgeInsets
                      .fromLTRB(
                28,
                18,
                28,
                28,
              ),

              child:
                  Column(
                children: [
                  _buildStats(
                    currency,
                  ),

                  const SizedBox(
                    height:
                        16,
                  ),

                  PaperOrderPanel(
                    market:
                        widget.market,
                  ),

                  const SizedBox(
                    height:
                        20,
                  ),

                  _buildBottomSection(
                    currency,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // =====================================================
  // BOTTOM SECTION
  // =====================================================

  Widget _buildBottomSection(
    CurrencyController currency,
  ) {
    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        final wideLayout =
            constraints.maxWidth >=
                1050;

        if (wideLayout) {
          return SizedBox(
            height:
                570,

            child:
                Row(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .stretch,

              children: [
                Expanded(
                  flex:
                      2,

                  child:
                      _buildPriceChartPanel(
                    currency,
                  ),
                ),

                const SizedBox(
                  width:
                      16,
                ),

                Expanded(
                  child:
                      _buildTechnicalAnalysisPanel(
                    currency,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            SizedBox(
              height:
                  540,

              child:
                  _buildPriceChartPanel(
                currency,
              ),
            ),

            const SizedBox(
              height:
                  16,
            ),

            SizedBox(
              height:
                  560,

              child:
                  _buildTechnicalAnalysisPanel(
                currency,
              ),
            ),
          ],
        );
      },
    );
  }

  // =====================================================
  // HEADER PRICE
  // =====================================================

  Widget _buildHeaderPrice(
    CurrencyController currency,
  ) {
    final positive =
        widget.market.change24h >=
            0;

    return Center(
      child:
          Column(
        mainAxisSize:
            MainAxisSize.min,

        crossAxisAlignment:
            CrossAxisAlignment.end,

        children: [
          Text(
            currency.formatFromUsd(
              widget.market.price,
            ),

            style:
                const TextStyle(
              fontSize:
                  20,

              fontWeight:
                  FontWeight.w700,

              color:
                  AppColors.textPrimary,
            ),
          ),

          const SizedBox(
            height:
                3,
          ),

          Text(
            '${positive ? '+' : ''}'
            '${widget.market.change24h.toStringAsFixed(2)}%',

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
        ],
      ),
    );
  }

  // =====================================================
  // STATS
  // =====================================================

  Widget _buildStats(
    CurrencyController currency,
  ) {
    return Row(
      children: [
        Expanded(
          child:
              _DetailStat(
            title:
                '24h High',

            value:
                currency.formatFromUsd(
              widget
                  .market
                  .high24h,
            ),
          ),
        ),

        const SizedBox(
          width:
              12,
        ),

        Expanded(
          child:
              _DetailStat(
            title:
                '24h Low',

            value:
                currency.formatFromUsd(
              widget
                  .market
                  .low24h,
            ),
          ),
        ),

        const SizedBox(
          width:
              12,
        ),

        Expanded(
          child:
              _DetailStat(
            title:
                '24h Volume',

            value:
                _formatVolume(
              widget
                  .market
                  .quoteVolume24h,

              currency,
            ),
          ),
        ),

        const SizedBox(
          width:
              12,
        ),

        Expanded(
          child:
              _DetailStat(
            title:
                'Market Pair',

            value:
                widget
                    .market
                    .pair,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // PRICE CHART PANEL
  // =====================================================

  Widget _buildPriceChartPanel(
    CurrencyController currency,
  ) {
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
              const Text(
                'Price Chart',

                style:
                    TextStyle(
                  fontSize:
                      16,

                  fontWeight:
                      FontWeight.w600,

                  color:
                      AppColors.textPrimary,
                ),
              ),

              const Spacer(),

              IconButton(
                tooltip:
                    'Refresh data',

                onPressed:
                    chartLoading ||
                            analysisLoading
                        ? null
                        : _loadAllData,

                icon:
                    const Icon(
                  Icons
                      .refresh_rounded,
                ),
              ),
            ],
          ),

          const SizedBox(
            height:
                12,
          ),

          _buildChartControls(),

          const SizedBox(
            height:
                16,
          ),

          Expanded(
            child:
                _buildChart(
              currency,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // RANGE + CANDLE CONTROLS
  // =====================================================

  Widget _buildChartControls() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        // -------------------------------------------------
        // RANGE
        // -------------------------------------------------

        Row(
          children: [
            const SizedBox(
              width:
                  76,

              child:
                  Text(
                'Range',

                style:
                    TextStyle(
                  color:
                      AppColors
                          .textSecondary,
                ),
              ),
            ),

            ...rangeMinutes.keys.map(
              (
                range,
              ) {
                final selected =
                    range ==
                        selectedRange;

                return Padding(
                  padding:
                      const EdgeInsets
                          .only(
                    right:
                        8,
                  ),

                  child:
                      ChoiceChip(
                    label:
                        Text(
                      range,
                    ),

                    selected:
                        selected,

                    onSelected: (_) {
                      _changeRange(
                        range,
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),

        const SizedBox(
          height:
              10,
        ),

        // -------------------------------------------------
        // CANDLE
        // -------------------------------------------------

        Row(
          children: [
            const SizedBox(
              width:
                  76,

              child:
                  Text(
                'Candle',

                style:
                    TextStyle(
                  color:
                      AppColors
                          .textSecondary,
                ),
              ),
            ),

            ...intervalMinutes.keys.map(
              (
                interval,
              ) {
                final selected =
                    interval ==
                        selectedInterval;

                final available =
                    _isIntervalAvailable(
                  selectedRange,
                  interval,
                );

                return Padding(
                  padding:
                      const EdgeInsets
                          .only(
                    right:
                        8,
                  ),

                  child:
                      Tooltip(
                    message:
                        available
                            ? '$interval candles'
                            : 'This combination exceeds '
                                'the 500 candle limit.',

                    child:
                        ChoiceChip(
                      label:
                          Text(
                        interval,
                      ),

                      selected:
                          selected,

                      onSelected:
                          available
                              ? (_) {
                                  _changeInterval(
                                    interval,
                                  );
                                }
                              : null,
                    ),
                  ),
                );
              },
            ),

            const Spacer(),

            Text(
              '${_candleLimit()} candles',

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
      ],
    );
  }

  // =====================================================
  // TECHNICAL ANALYSIS PANEL
  // =====================================================

  Widget _buildTechnicalAnalysisPanel(
    CurrencyController currency,
  ) {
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
          _buildTechnicalAnalysisContent(
        currency,
      ),
    );
  }

  Widget _buildTechnicalAnalysisContent(
    CurrencyController currency,
  ) {
    if (analysisLoading) {
      return const Center(
        child:
            CircularProgressIndicator(),
      );
    }

    if (analysisError != null) {
      return Center(
        child:
            Column(
          mainAxisSize:
              MainAxisSize.min,

          children: [
            const Icon(
              Icons.analytics_outlined,

              size:
                  48,

              color:
                  AppColors.danger,
            ),

            const SizedBox(
              height:
                  12,
            ),

            const Text(
              'Could not load technical analysis',

              textAlign:
                  TextAlign.center,

              style:
                  TextStyle(
                fontWeight:
                    FontWeight.w600,
              ),
            ),

            const SizedBox(
              height:
                  8,
            ),

            Text(
              analysisError!,

              textAlign:
                  TextAlign.center,

              style:
                  const TextStyle(
                color:
                    AppColors.textMuted,

                fontSize:
                    12,
              ),
            ),

            const SizedBox(
              height:
                  16,
            ),

            FilledButton(
              onPressed:
                  _loadTechnicalAnalysis,

              child:
                  const Text(
                'Retry',
              ),
            ),
          ],
        ),
      );
    }

    final analysis =
        technicalAnalysis;

    if (analysis == null) {
      return const Center(
        child:
            Text(
          'No technical analysis available',
        ),
      );
    }

    final signalColor =
        _signalColor(
      analysis.signal,
    );

    final emaBullish =
        analysis.ema20 >
            analysis.ema50;

    final macdBullish =
        analysis.macd >
            analysis.macdSignal;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            const Expanded(
              child:
                  Text(
                'Technical Analysis',

                style:
                    TextStyle(
                  fontSize:
                      16,

                  fontWeight:
                      FontWeight.w600,

                  color:
                      AppColors
                          .textPrimary,
                ),
              ),
            ),

            Container(
              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal:
                    10,

                vertical:
                    5,
              ),

              decoration:
                  BoxDecoration(
                color:
                    signalColor
                        .withValues(
                  alpha:
                      0.12,
                ),

                borderRadius:
                    BorderRadius.circular(
                  20,
                ),

                border:
                    Border.all(
                  color:
                      signalColor
                          .withValues(
                    alpha:
                        0.35,
                  ),
                ),
              ),

              child:
                  Text(
                analysis.signal,

                style:
                    TextStyle(
                  color:
                      signalColor,

                  fontSize:
                      12,

                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(
          height:
              20,
        ),

        _TechnicalScoreCard(
          score:
              analysis.technicalScore,

          signal:
              analysis.signal,

          color:
              signalColor,
        ),

        const SizedBox(
          height:
              18,
        ),

        Expanded(
          child:
              SingleChildScrollView(
            child:
                Column(
              children: [
                _AnalysisRow(
                  title:
                      'RSI (14)',

                  value:
                      analysis.rsi
                          .toStringAsFixed(
                    2,
                  ),

                  status:
                      _rsiStatus(
                    analysis.rsi,
                  ),

                  statusColor:
                      _rsiColor(
                    analysis.rsi,
                  ),
                ),

                _AnalysisRow(
                  title:
                      'EMA 20',

                  value:
                      currency.formatFromUsd(
                    analysis.ema20,
                  ),

                  status:
                      emaBullish
                          ? 'Bullish'
                          : 'Bearish',

                  statusColor:
                      emaBullish
                          ? AppColors.success
                          : AppColors.danger,
                ),

                _AnalysisRow(
                  title:
                      'EMA 50',

                  value:
                      currency.formatFromUsd(
                    analysis.ema50,
                  ),
                ),

                _AnalysisRow(
                  title:
                      'MACD',

                  value:
                      _formatSignedPrice(
                    analysis.macd,
                    currency,
                  ),

                  status:
                      macdBullish
                          ? 'Bullish'
                          : 'Bearish',

                  statusColor:
                      macdBullish
                          ? AppColors.success
                          : AppColors.danger,
                ),

                _AnalysisRow(
                  title:
                      'MACD Signal',

                  value:
                      _formatSignedPrice(
                    analysis.macdSignal,
                    currency,
                  ),
                ),

                _AnalysisRow(
                  title:
                      'MACD Histogram',

                  value:
                      _formatSignedPrice(
                    analysis.macdHistogram,
                    currency,
                  ),
                ),

                _AnalysisRow(
                  title:
                      'ATR (14)',

                  value:
                      currency.formatFromUsd(
                    analysis.atr,
                  ),
                ),

                _AnalysisRow(
                  title:
                      'Volatility',

                  value:
                      '${analysis.volatility.toStringAsFixed(2)}%',
                ),

                _AnalysisRow(
                  title:
                      'Momentum',

                  value:
                      '${analysis.momentum >= 0 ? '+' : ''}'
                      '${analysis.momentum.toStringAsFixed(2)}%',

                  status:
                      analysis.momentum >=
                              0
                          ? 'Positive'
                          : 'Negative',

                  statusColor:
                      analysis.momentum >=
                              0
                          ? AppColors.success
                          : AppColors.danger,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(
          height:
              12,
        ),

        Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,

              size:
                  14,

              color:
                  AppColors.textMuted,
            ),

            const SizedBox(
              width:
                  6,
            ),

            Expanded(
              child:
                  Text(
                '${analysis.interval} technical signal only. '
                'No trade is executed.',

                style:
                    const TextStyle(
                  fontSize:
                      10,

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

  // =====================================================
  // CHART
  // =====================================================

  Widget _buildChart(
    CurrencyController currency,
  ) {
    if (chartLoading) {
      return const Center(
        child:
            CircularProgressIndicator(),
      );
    }

    if (chartError != null) {
      return Center(
        child:
            Column(
          mainAxisSize:
              MainAxisSize.min,

          children: [
            const Icon(
              Icons.error_outline_rounded,

              size:
                  52,

              color:
                  AppColors.danger,
            ),

            const SizedBox(
              height:
                  12,
            ),

            const Text(
              'Could not load chart data',

              style:
                  TextStyle(
                fontWeight:
                    FontWeight.w600,
              ),
            ),

            const SizedBox(
              height:
                  8,
            ),

            Text(
              chartError!,

              textAlign:
                  TextAlign.center,

              style:
                  const TextStyle(
                color:
                    AppColors.textMuted,
              ),
            ),

            const SizedBox(
              height:
                  16,
            ),

            FilledButton(
              onPressed:
                  _loadCandles,

              child:
                  const Text(
                'Retry',
              ),
            ),
          ],
        ),
      );
    }

    if (candles.isEmpty) {
      return const Center(
        child:
            Text(
          'No candle data available',
        ),
      );
    }

    final rate =
        currency.convertFromUsd(
      1,
    );

    final spots =
        candles
            .asMap()
            .entries
            .map(
      (
        entry,
      ) {
        final candle =
            entry.value;

        return CandlestickSpot(
          x:
              entry.key.toDouble(),

          open:
              candle.open * rate,

          high:
              candle.high * rate,

          low:
              candle.low * rate,

          close:
              candle.close * rate,
        );
      },
    ).toList();

    final lowest =
        spots
            .map(
              (
                spot,
              ) =>
                  spot.low,
            )
            .reduce(
              min,
            );

    final highest =
        spots
            .map(
              (
                spot,
              ) =>
                  spot.high,
            )
            .reduce(
              max,
            );

    final difference =
        highest -
            lowest;

    final padding =
        difference ==
                0
            ? highest *
                0.01
            : difference *
                0.08;

    final minY =
        lowest -
            padding;

    final maxY =
        highest +
            padding;

    return Column(
      children: [
        Expanded(
          child:
              CandlestickChart(
            CandlestickChartData(
              candlestickSpots:
                  spots,

              minX:
                  0,

              maxX:
                  (
                    spots.length -
                    1
                  ).toDouble(),

              minY:
                  minY,

              maxY:
                  maxY,

              titlesData:
                  const FlTitlesData(
                show:
                    false,
              ),

              borderData:
                  FlBorderData(
                show:
                    false,
              ),

              gridData:
                  FlGridData(
                show:
                    true,

                drawVerticalLine:
                    false,

                getDrawingHorizontalLine:
                    (
                  value,
                ) {
                  return const FlLine(
                    color:
                        AppColors.border,

                    strokeWidth:
                        1,
                  );
                },
              ),

              candlestickPainter:
                  DefaultCandlestickPainter(
                candlestickStyleProvider:
                    (
                  spot,
                  index,
                ) {
                  final bullish =
                      spot.close >=
                          spot.open;

                  final candleColor =
                      bullish
                          ? AppColors.success
                          : AppColors.danger;

                  return CandlestickStyle(
                    lineColor:
                        candleColor,

                    lineWidth:
                        1.2,

                    bodyStrokeColor:
                        candleColor,

                    bodyStrokeWidth:
                        1,

                    bodyFillColor:
                        candleColor,

                    bodyWidth:
                        6,

                    bodyRadius:
                        1,
                  );
                },
              ),

              candlestickTouchData:
                  CandlestickTouchData(
                enabled:
                    true,

                handleBuiltInTouches:
                    true,

                touchTooltipData:
                    CandlestickTouchTooltipData(
                  fitInsideHorizontally:
                      true,

                  fitInsideVertically:
                      true,

                  maxContentWidth:
                      220,

                  getTooltipItems:
                      (
                    painter,
                    spot,
                    spotIndex,
                  ) {
                    final candle =
                        candles[
                          spotIndex
                        ];

                    final timeLabel =
                        _formatTooltipTime(
                      candle.openTime,
                      selectedInterval,
                    );

                    // Spot values are already converted
                    // into the selected UI currency.
                    final change =
                        spot.close -
                            spot.open;

                    final changePercent =
                        spot.open ==
                                0
                            ? 0.0
                            : (
                                change /
                                spot.open
                              ) *
                              100;

                    final symbol =
                        currency
                            .selectedCurrency
                            .symbol;

                    final positive =
                        change >=
                            0;

                    final sign =
                        change >
                                0
                            ? '+'
                            : change <
                                    0
                                ? '-'
                                : '';

                    final percentSign =
                        changePercent >
                                0
                            ? '+'
                            : '';

                    final absoluteChange =
                        change.abs();

                    final decimals =
                        absoluteChange >=
                                1000
                            ? 2
                            : absoluteChange >=
                                    1
                                ? 2
                                : absoluteChange >=
                                        0.01
                                    ? 4
                                    : 8;

                    return CandlestickTooltipItem(
                      '$timeLabel\n'
                      '$sign$symbol'
                      '${absoluteChange.toStringAsFixed(decimals)}\n'
                      '$percentSign'
                      '${changePercent.toStringAsFixed(3)}%',

                      textStyle:
                          TextStyle(
                        color:
                            positive
                                ? AppColors.success
                                : AppColors.danger,

                        fontSize:
                            12,

                        fontWeight:
                            FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),

        const SizedBox(
          height:
              10,
        ),

        Row(
          children: [
            Text(
              _formatAxisDate(
                candles
                    .first
                    .openTime,
              ),

              style:
                  const TextStyle(
                color:
                    AppColors.textMuted,

                fontSize:
                    11,
              ),
            ),

            const Spacer(),

            Text(
              _formatAxisDate(
                candles
                    .last
                    .closeTime,
              ),

              style:
                  const TextStyle(
                color:
                    AppColors.textMuted,

                fontSize:
                    11,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =====================================================
  // DATE / TIME
  // =====================================================

  String _formatTooltipTime(
    int milliseconds,
    String interval,
  ) {
    final date =
        DateTime
            .fromMillisecondsSinceEpoch(
      milliseconds,
    ).toLocal();

    String twoDigits(
      int value,
    ) =>
        value
            .toString()
            .padLeft(
              2,
              '0',
            );

    if (
        interval ==
        '1d'
    ) {
      return '${twoDigits(date.day)}.'
          '${twoDigits(date.month)}.'
          '${date.year}';
    }

    return '${twoDigits(date.day)}.'
        '${twoDigits(date.month)} '
        '${twoDigits(date.hour)}:'
        '${twoDigits(date.minute)}';
  }

  String _formatAxisDate(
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
        value
            .toString()
            .padLeft(
              2,
              '0',
            );

    if (
        selectedRange ==
        '1Y'
    ) {
      return '${twoDigits(date.day)}.'
          '${twoDigits(date.month)}.'
          '${date.year}';
    }

    return '${twoDigits(date.day)}.'
        '${twoDigits(date.month)} '
        '${twoDigits(date.hour)}:'
        '${twoDigits(date.minute)}';
  }

  // =====================================================
  // SIGNAL HELPERS
  // =====================================================

  Color _signalColor(
    String signal,
  ) {
    switch (
        signal.toUpperCase()) {
      case 'BUY':
        return AppColors.success;

      case 'SELL':
        return AppColors.danger;

      default:
        return AppColors.warning;
    }
  }

  String _rsiStatus(
    double rsi,
  ) {
    if (
        rsi >=
        70
    ) {
      return 'Overbought';
    }

    if (
        rsi <=
        30
    ) {
      return 'Oversold';
    }

    return 'Neutral';
  }

  Color _rsiColor(
    double rsi,
  ) {
    if (
        rsi >=
        70
    ) {
      return AppColors.danger;
    }

    if (
        rsi <=
        30
    ) {
      return AppColors.success;
    }

    return AppColors.textSecondary;
  }

  // =====================================================
  // FORMAT HELPERS
  // =====================================================

  String _formatSignedPrice(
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

    final sign =
        converted >
                0
            ? '+'
            : '';

    final decimals =
        converted.abs() >=
                1000
            ? 2
            : converted.abs() >=
                    1
                ? 4
                : 8;

    return '$sign$symbol'
        '${converted.toStringAsFixed(decimals)}';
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

    if (
        converted >=
        1000000000
    ) {
      return '$symbol'
          '${(converted / 1000000000).toStringAsFixed(2)}B';
    }

    if (
        converted >=
        1000000
    ) {
      return '$symbol'
          '${(converted / 1000000).toStringAsFixed(2)}M';
    }

    if (
        converted >=
        1000
    ) {
      return '$symbol'
          '${(converted / 1000).toStringAsFixed(2)}K';
    }

    return '$symbol'
        '${converted.toStringAsFixed(2)}';
  }
}

// =======================================================
// TECHNICAL SCORE CARD
// =======================================================

class _TechnicalScoreCard
    extends StatelessWidget {
  final double score;
  final String signal;
  final Color color;

  const _TechnicalScoreCard({
    required this.score,
    required this.signal,
    required this.color,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final normalizedScore =
        (
          score /
          100
        ).clamp(
      0.0,
      1.0,
    );

    return Container(
      width:
          double.infinity,

      padding:
          const EdgeInsets.all(
        16,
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
          Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const Text(
                'Technical Score',

                style:
                    TextStyle(
                  fontSize:
                      12,

                  color:
                      AppColors.textMuted,
                ),
              ),

              const Spacer(),

              Text(
                '${score.toStringAsFixed(0)} / 100',

                style:
                    TextStyle(
                  fontSize:
                      16,

                  fontWeight:
                      FontWeight.w700,

                  color:
                      color,
                ),
              ),
            ],
          ),

          const SizedBox(
            height:
                12,
          ),

          ClipRRect(
            borderRadius:
                BorderRadius.circular(
              20,
            ),

            child:
                LinearProgressIndicator(
              value:
                  normalizedScore,

              minHeight:
                  8,

              backgroundColor:
                  AppColors.border,

              valueColor:
                  AlwaysStoppedAnimation<
                      Color>(
                color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =======================================================
// ANALYSIS ROW
// =======================================================

class _AnalysisRow
    extends StatelessWidget {
  final String title;
  final String value;
  final String? status;
  final Color? statusColor;

  const _AnalysisRow({
    required this.title,
    required this.value,
    this.status,
    this.statusColor,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        vertical:
            11,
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
                const TextStyle(
              fontSize:
                  12,

              fontWeight:
                  FontWeight.w600,
            ),
          ),

          if (
              status !=
              null
          ) ...[
            const SizedBox(
              width:
                  8,
            ),

            Container(
              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal:
                    7,

                vertical:
                    3,
              ),

              decoration:
                  BoxDecoration(
                color:
                    (
                      statusColor ??
                      AppColors.textMuted
                    ).withValues(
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
                status!,

                style:
                    TextStyle(
                  fontSize:
                      9,

                  fontWeight:
                      FontWeight.w600,

                  color:
                      statusColor ??
                          AppColors.textMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// =======================================================
// HOVER BACK BUTTON
// =======================================================

class _HoverBackButton
    extends StatefulWidget {
  final VoidCallback onPressed;

  const _HoverBackButton({
    required this.onPressed,
  });

  @override
  State<_HoverBackButton>
      createState() =>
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
      cursor:
          SystemMouseCursors.click,

      onEnter: (_) {
        setState(() {
          _hovered =
              true;
        });
      },

      onExit: (_) {
        setState(() {
          _hovered =
              false;

          _pressed =
              false;
        });
      },

      child:
          GestureDetector(
        behavior:
            HitTestBehavior.opaque,

        onTapDown: (_) {
          setState(() {
            _pressed =
                true;
          });
        },

        onTapCancel: () {
          setState(() {
            _pressed =
                false;
          });
        },

        onTapUp: (_) {
          setState(() {
            _pressed =
                false;
          });

          widget
              .onPressed();
        },

        child:
            AnimatedScale(
          scale:
              _pressed
                  ? 0.92
                  : _hovered
                      ? 1.08
                      : 1.0,

          duration:
              const Duration(
            milliseconds:
                130,
          ),

          curve:
              Curves.easeOut,

          child:
              AnimatedContainer(
            duration:
                const Duration(
              milliseconds:
                  160,
            ),

            curve:
                Curves.easeOut,

            width:
                46,

            height:
                46,

            alignment:
                Alignment.center,

            decoration:
                BoxDecoration(
              color:
                  _hovered
                      ? AppColors.cardHover
                      : Colors.transparent,

              borderRadius:
                  BorderRadius.circular(
                12,
              ),

              border:
                  Border.all(
                color:
                    _hovered
                        ? AppColors.primary
                            .withValues(
                            alpha:
                                0.35,
                          )
                        : Colors.transparent,
              ),
            ),

            child:
                Icon(
              Icons.arrow_back_rounded,

              size:
                  23,

              color:
                  _hovered
                      ? AppColors.primarySoft
                      : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// =======================================================
// DETAIL STAT
// =======================================================

class _DetailStat
    extends StatelessWidget {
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
      height:
          90,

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
          Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [
          Text(
            title,

            style:
                const TextStyle(
              fontSize:
                  12,

              color:
                  AppColors.textMuted,
            ),
          ),

          const SizedBox(
            height:
                7,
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
                  17,

              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}