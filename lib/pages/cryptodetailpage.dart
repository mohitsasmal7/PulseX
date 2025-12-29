import 'package:coingecko_api/coingecko_api.dart';
import 'package:coingecko_api/data/market.dart';
import 'package:coingecko_api/data/market_chart_data.dart';
import 'package:cryptox/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class CryptoDetailPage extends StatefulWidget {
  final Market coin;
  CryptoDetailPage({Key? key, required this.coin}) : super(key: key);

  @override
  State<CryptoDetailPage> createState() => _CryptoDetailPageState();
}

class _CryptoDetailPageState extends State<CryptoDetailPage> {
  final CoinGeckoApi _api = CoinGeckoApi();
  late Future<List<MarketChartData>> _chartDataFuture;

  int _chartDays = 1;
  final Map<String, int> _dayOptions = {
    '24H': 1,
    '7D': 7,
    '1M': 30,
    '3M': 90,
    '1Y': 365,
  };

  @override
  void initState() {
    super.initState();
    _chartDataFuture = _fetchChartData(_chartDays);
  }

  Future<List<MarketChartData>> _fetchChartData(int days) async {
    final result = await _api.coins.getCoinMarketChart(
      id: widget.coin.id,
      vsCurrency: 'inr',
      days: days,
    );
    if (result.isError) {
      throw Exception(result.errorMessage ?? 'Failed to fetch chart data');
    }
    return result.data ?? [];
  }

  void _updateChart(int newDays) {
    setState(() {
      _chartDays = newDays;
      _chartDataFuture = _fetchChartData(newDays);
    });
  }

  // --- Helper Formatting Functions ---
  String _formatCurrency(num? value, {int decimalDigits = 2}) {
    if (value == null) return 'N/A';
    if (value < 1) {
      return NumberFormat.currency(
        symbol: '\$',
        decimalDigits: 6,
        locale: 'en_IN',
      ).format(value);
    }
    return NumberFormat.currency(
      symbol: '\₹',
      decimalDigits: decimalDigits,
      locale: 'en_IN',
    ).format(value);
  }

  String _formatLargeNumber(num? value) {
    if (value == null) return 'N/A';
    return NumberFormat.compact(locale: 'en_IN').format(value);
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.white,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(
              widget.coin.image!,
              height: MediaQuery.of(context).size.height * 0.037,
            ),
            SizedBox(width: MediaQuery.of(context).size.width * 0.025),
            Text(widget.coin.name, style: GoogleFonts.inter()),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            SizedBox(height: MediaQuery.of(context).size.height * 0.03),
            _buildChart(),
            SizedBox(height: MediaQuery.of(context).size.height * 0.025),
            _buildTimeframeSelector(),
            SizedBox(height: MediaQuery.of(context).size.height * 0.03),
            _buildMarketInfoGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        if (widget.coin.image != null)
          Image.network(
            widget.coin.image!,
            height: MediaQuery.of(context).size.height * 0.06,
          ),
        SizedBox(width: MediaQuery.of(context).size.width * 0.03),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.coin.name,
                style: GoogleFonts.inter(
                  fontSize: MediaQuery.of(context).size.height * 0.03,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '(${widget.coin.symbol.toUpperCase()})',
                style: GoogleFonts.inter(
                  fontSize: MediaQuery.of(context).size.height * 0.02,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: MediaQuery.of(context).size.width * 0.02),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatCurrency(widget.coin.currentPrice),
              style: GoogleFonts.inter(
                fontSize: MediaQuery.of(context).size.height * 0.027,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _formatPercent(widget.coin.priceChangePercentage24h),
              style: GoogleFonts.inter(
                color: _percentColor(widget.coin.priceChangePercentage24h),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChart() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.3,
      child: FutureBuilder<List<MarketChartData>>(
        future: _chartDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return const Center(child: Text('Chart data not available'));
          }

          final chartData = snapshot.data!;
          final spots = chartData
              .map(
                (d) => FlSpot(
                  d.date.millisecondsSinceEpoch.toDouble(),
                  d.price ?? 0.0,
                ),
              )
              .toList();
          if (spots.isEmpty) return const Center(child: Text('No chart data.'));

          final isPositive = spots.last.y >= spots.first.y;
          final lineColor = isPositive ? Colors.green : Colors.red;

          return LineChart(
            LineChartData(
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  tooltipRoundedRadius: 16,
                ),
              ),
              gridData: const FlGridData(show: true),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: lineColor,
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        lineColor.withOpacity(0.3),
                        lineColor.withOpacity(0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeframeSelector() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.05,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(
          MediaQuery.of(context).size.width * 0.03,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: _dayOptions.entries.map((entry) {
          final isSelected = _chartDays == entry.value;
          return GestureDetector(
            onTap: () => _updateChart(entry.value),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width * 0.03,
                vertical: MediaQuery.of(context).size.height * 0.007,
              ),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(MediaQuery.of(context).size.width * 0.03),
              ),
              child: Text(
                entry.key,
                style: GoogleFonts.dmSans(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMarketInfoGrid() {
    final infoItems = {
      'Market Cap': _formatCurrency(widget.coin.marketCap, decimalDigits: 0),
      'Circulating Supply': _formatLargeNumber(widget.coin.circulatingSupply),
      'Fully Diluted Valuation': _formatCurrency(
        widget.coin.fullyDilutedValuation,
        decimalDigits: 0,
      ),
      'Total Supply': _formatLargeNumber(widget.coin.totalSupply),
      'Trading Volume (24H)': _formatCurrency(
        widget.coin.totalVolume,
        decimalDigits: 0,
      ),
      'Max Supply': _formatLargeNumber(widget.coin.maxSupply),
    };

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: infoItems.length,
      itemBuilder: (context, index) {
        final title = infoItems.keys.elementAt(index);
        final value = infoItems.values.elementAt(index);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.inter(color: Colors.grey, fontSize: 14),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.005),
            Text(
              value ?? 'N/A',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                fontSize: MediaQuery.of(context).size.height * 0.0182,
              ),
            ),
          ],
        );
      },
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.5,
      ),
    );
  }
}
