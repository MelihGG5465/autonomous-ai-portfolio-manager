import 'dart:async';

import 'package:flutter/material.dart';

import '../../controllers/currency_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/market_asset.dart';
import '../../services/market_api_service.dart';
import '../../widgets/app_panel.dart';
import '../../widgets/currency_selector.dart';

import 'coin_detail_page.dart';

class MarketsPage extends StatefulWidget {
  const MarketsPage({
    super.key,
  });

  @override
  State<MarketsPage> createState() => _MarketsPageState();
}

class _MarketsPageState extends State<MarketsPage> {
  final MarketApiService _marketApiService = MarketApiService();

  final TextEditingController _searchController = TextEditingController();

  List<MarketAsset> markets = [];

  String searchQuery = '';

  bool loading = true;

  String? error;

  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();

    _loadMarkets();

    refreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) {
        _loadMarkets(
          showLoading: false,
        );
      },
    );
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    _searchController.dispose();

    super.dispose();
  }

  Future<void> _loadMarkets({
    bool showLoading = true,
  }) async {
    if (showLoading) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      final result = await _marketApiService.getMarkets();

      if (!mounted) {
        return;
      }

      setState(() {
        markets = result;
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

  List<MarketAsset> get filteredMarkets {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return markets;
    }

    return markets.where(
      (market) {
        return market.symbol.toLowerCase().contains(query) ||
            market.name.toLowerCase().contains(query) ||
            market.pair.toLowerCase().contains(query);
      },
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CurrencyController.instance,
      builder: (
        context,
        child,
      ) {
        return Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Markets',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(
                          height: 6,
                        ),
                        Text(
                          'Live cryptocurrency market data',
                          style: TextStyle(
                            color: AppColors.textSecondary,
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
                    tooltip: 'Refresh',
                    onPressed: () {
                      _loadMarkets();
                    },
                    icon: const Icon(
                      Icons.refresh_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 24,
              ),

              _buildSearchBar(),

              const SizedBox(
                height: 20,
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

  Widget _buildSearchBar() {
    return SizedBox(
      width: 420,
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Search cryptocurrency...',
          prefixIcon: const Icon(
            Icons.search_rounded,
          ),
          suffixIcon: searchQuery.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _searchController.clear();

                    setState(() {
                      searchQuery = '';
                    });
                  },
                  icon: const Icon(
                    Icons.close,
                  ),
                ),
          filled: true,
          fillColor: AppColors.card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
              12,
            ),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
              12,
            ),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null && markets.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 60,
              color: AppColors.danger,
            ),

            const SizedBox(
              height: 16,
            ),

            const Text(
              'Could not load market data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textMuted,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            FilledButton.icon(
              onPressed: () {
                _loadMarkets();
              },
              icon: const Icon(
                Icons.refresh,
              ),
              label: const Text(
                'Retry',
              ),
            ),
          ],
        ),
      );
    }

    if (filteredMarkets.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 60,
              color: AppColors.textMuted,
            ),
            SizedBox(
              height: 14,
            ),
            Text(
              'No cryptocurrency found',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return AppPanel(
      title: 'Crypto Market',
      child: Expanded(
        child: Column(
          children: [
            const _MarketHeader(),

            const SizedBox(
              height: 14,
            ),

            const Divider(
              height: 1,
              color: AppColors.border,
            ),

            Expanded(
              child: Scrollbar(
                thumbVisibility: true,
                child: ListView.builder(
                  itemCount: filteredMarkets.length,
                  itemBuilder: (context, index) {
                    final market = filteredMarkets[index];

                    return _MarketRow(
                      market: market,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarketHeader extends StatelessWidget {
  const _MarketHeader();

  @override
  Widget build(
    BuildContext context,
  ) {
    return const Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            'Asset',
            style: _headerStyle,
          ),
        ),

        Expanded(
          flex: 2,
          child: Text(
            'Price',
            textAlign: TextAlign.right,
            style: _headerStyle,
          ),
        ),

        Expanded(
          child: Text(
            '24h',
            textAlign: TextAlign.right,
            style: _headerStyle,
          ),
        ),

        Expanded(
          flex: 2,
          child: Text(
            '24h High',
            textAlign: TextAlign.right,
            style: _headerStyle,
          ),
        ),

        Expanded(
          flex: 2,
          child: Text(
            '24h Low',
            textAlign: TextAlign.right,
            style: _headerStyle,
          ),
        ),

        Expanded(
          flex: 2,
          child: Text(
            'Volume',
            textAlign: TextAlign.right,
            style: _headerStyle,
          ),
        ),

        SizedBox(
          width: 30,
        ),
      ],
    );
  }

  static const _headerStyle = TextStyle(
    fontSize: 12,
    color: AppColors.textMuted,
  );
}

class _MarketRow extends StatelessWidget {
  final MarketAsset market;

  const _MarketRow({
    required this.market,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final positive = market.change24h >= 0;

    final currency = CurrencyController.instance;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CoinDetailPage(
                market: market,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(
          10,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 17,
            horizontal: 6,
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
              // ASSET
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.background,
                      child: Text(
                        market.symbol.isNotEmpty
                            ? market.symbol.substring(
                                0,
                                1,
                              )
                            : '?',
                        style: const TextStyle(
                          color: AppColors.primarySoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 12,
                    ),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Tooltip(
                            message: market.name,
                            child: Text(
                              market.name,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: 3,
                          ),

                          Text(
                            market.symbol,
                            maxLines: 1,
                            softWrap: false,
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
              ),

              // PRICE
              Expanded(
                flex: 2,
                child: Text(
                  currency.formatFromUsd(
                    market.price,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // 24H CHANGE
              Expanded(
                child: Text(
                  '${positive ? '+' : ''}'
                  '${market.change24h.toStringAsFixed(2)}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: positive
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                ),
              ),

              // 24H HIGH
              Expanded(
                flex: 2,
                child: Text(
                  currency.formatFromUsd(
                    market.high24h,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              // 24H LOW
              Expanded(
                flex: 2,
                child: Text(
                  currency.formatFromUsd(
                    market.low24h,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              // VOLUME
              Expanded(
                flex: 2,
                child: Text(
                  _formatVolume(
                    market.quoteVolume24h,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              const SizedBox(
                width: 12,
              ),

              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatVolume(
    double usdValue,
  ) {
    final controller = CurrencyController.instance;

    final converted = controller.convertFromUsd(
      usdValue,
    );

    final symbol = controller.selectedCurrency.symbol;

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
}