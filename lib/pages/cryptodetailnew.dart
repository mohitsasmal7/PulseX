// lib/search_crypto_detail_page.dart

import 'package:coingecko_api/coingecko_api.dart';
import 'package:coingecko_api/data/market.dart';
import 'package:coingecko_api/data/market_chart_data.dart';
import 'package:cryptox/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
class SearchCryptoDetailPage extends StatefulWidget {
  final String coinId;

  const SearchCryptoDetailPage({Key? key, required this.coinId}) : super(key: key);

  @override
  State<SearchCryptoDetailPage> createState() => _SearchCryptoDetailPageState();
}

class _SearchCryptoDetailPageState extends State<SearchCryptoDetailPage> {
  final CoinGeckoApi _api = CoinGeckoApi();

  // 3. We now have two futures: one for the coin's main market data
  // and one for its chart data.
  late Future<Market?> _coinDataFuture;
  late Future<List<MarketChartData>> _chartDataFuture;

  int _chartDays = 1;
  final Map<String, int> _dayOptions = { '24H': 1, '7D': 7, '1M': 30, '3M': 90, '1Y': 365 };

  @override
  void initState() {
    super.initState();
    // 4. Fetch all necessary data when the page loads using the coin ID.
    _coinDataFuture = _fetchCoinData(widget.coinId);
    _chartDataFuture = _fetchChartData(_chartDays);
  }

  // 5. New method to fetch the detailed market data for the coin.
  Future<Market?> _fetchCoinData(String coinId) async {
    final result = await _api.coins.listCoinMarkets(
      vsCurrency: 'usd',
      coinIds: [coinId],
    );
    if (result.isError) {
      throw Exception(result.errorMessage ?? 'Failed to fetch coin data');
    }
    if (result.data.isNotEmpty) {
      return result.data.first;
    }
    return null;
  }

  Future<List<MarketChartData>> _fetchChartData(int days) async {
    final result = await _api.coins.getCoinMarketChart(
      id: widget.coinId, // Use the ID from the widget
      vsCurrency: 'usd',
      days: days,
    );
    if (result.isError) {
      throw Exception(result.errorMessage ?? 'Failed to fetch chart data');
    }
    return result.data;
  }

  void _updateChart(int newDays) {
    setState(() {
      _chartDays = newDays;
      _chartDataFuture = _fetchChartData(newDays);
    });
  }

  // --- Helper Formatting Functions (Unchanged) ---
  String _formatCurrency(num? value, {int decimalDigits = 2}) {
    if (value == null) return 'N/A';
    if (value < 1) { return NumberFormat.currency(symbol: '\$', decimalDigits: 6).format(value); }
    return NumberFormat.currency(symbol: '\$', decimalDigits: decimalDigits).format(value);
  }
  String _formatLargeNumber(num? value) {
    if (value == null) return 'N/A';
    return NumberFormat.compact(locale: 'en_US').format(value);
  }
  String _formatPercent(double? value) {
    if (value == null) return 'N/A';
    final sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }
  Color _percentColor(double? value) {
    if (value == null) return Colors.grey;
    return value >= 0 ? Colors.green : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 6. The main body is now wrapped in a FutureBuilder to handle the loading state
      // of the coin's market data.
      body: FutureBuilder<Market?>(
        future: _coinDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return Center(child: Text('Failed to load coin details: ${snapshot.error}'));
          }

          final coin = snapshot.data!;

          // If data is loaded, build the original UI
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.white,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(coin.image!, height: 30,),
            SizedBox(width: 10,),
            Text(coin.name, style: GoogleFonts.dmSans(),),
          ],
        ),
      ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(coin),
                  const SizedBox(height: 24),
                  _buildChart(),
                  const SizedBox(height: 20),
                  _buildTimeframeSelector(),
                  const SizedBox(height: 24),
                  _buildMarketInfoGrid(coin),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // 7. All builder methods now accept the `Market coin` object as a parameter.
  Widget _buildHeader(Market coin) {
    return Row(
      children: [
        if (coin.image != null)
          Image.network(coin.image!, height: 50),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(coin.name, style: GoogleFonts.dmSans(fontSize: 24, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
              Text('(${coin.symbol.toUpperCase()})', style: GoogleFonts.dmSans(fontSize: 16, color: Colors.grey)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(_formatCurrency(coin.currentPrice), style: GoogleFonts.dmSans(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(_formatPercent(coin.priceChangePercentage24h), style: GoogleFonts.dmSans(color: _percentColor(coin.priceChangePercentage24h), fontWeight: FontWeight.w600)),
          ],
        )
      ],
    );
  }

  Widget _buildChart() {
    return SizedBox(
      height: 250,
      child: FutureBuilder<List<MarketChartData>>(
        future: _chartDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) { return const Center(child: CircularProgressIndicator()); }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) { return const Center(child: Text('Chart data not available')); }

          final chartData = snapshot.data!;
          final spots = chartData.map((d) => FlSpot(d.date.millisecondsSinceEpoch.toDouble(), d.price ?? 0.0)).toList();
          if (spots.isEmpty) return const Center(child: Text('No chart data.'));

          final isPositive = spots.last.y >= spots.first.y;
          final lineColor = isPositive ? Colors.green : Colors.red;

          return LineChart(LineChartData(
            lineTouchData: LineTouchData(
              enabled: true,
              touchTooltipData: LineTouchTooltipData(
                tooltipRoundedRadius: 16,
              )
            ),
              gridData: const FlGridData(show: true),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [ LineChartBarData(
          
                  spots: spots, isCurved: true, color: lineColor, barWidth: 2, isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [lineColor.withOpacity(0.3), lineColor.withOpacity(0.0)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
              )],
          ));
        },
      ),
    );
  }

  Widget _buildTimeframeSelector() {
    return Container(
      height: 42.5,
      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: _dayOptions.entries.map((entry) {
          final isSelected = _chartDays == entry.value;
          return GestureDetector(
            onTap: () => _updateChart(entry.value),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: isSelected ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(12)),
              child: Text(entry.key, style: GoogleFonts.dmSans(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? Colors.white : Colors.grey.shade700)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMarketInfoGrid(Market coin) {
    final infoItems = {
      'Market Cap': _formatCurrency(coin.marketCap, decimalDigits: 0),
      'Circulating Supply': _formatLargeNumber(coin.circulatingSupply),
      'Fully Diluted Valuation': _formatCurrency(coin.fullyDilutedValuation, decimalDigits: 0),
      'Total Supply': _formatLargeNumber(coin.totalSupply),
      'Trading Volume (24H)': _formatCurrency(coin.totalVolume, decimalDigits: 0),
      'Max Supply': _formatLargeNumber(coin.maxSupply),
    };

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: infoItems.length,
      itemBuilder: (context, index) {
        final title = infoItems.keys.elementAt(index);
        final value = infoItems.values.elementAt(index);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 4),
            Text(value ?? 'N/A', style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        );
      },
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 2.5),
    );
  }
}