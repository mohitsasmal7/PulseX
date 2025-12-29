import 'package:flutter/material.dart';
import 'package:coingecko_api/coingecko_api.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class GlobalMarketStatsCard extends StatefulWidget {
  const GlobalMarketStatsCard({super.key});

  @override
  State<GlobalMarketStatsCard> createState() => _GlobalMarketStatsCardState();
}

class _GlobalMarketStatsCardState extends State<GlobalMarketStatsCard> {
  final _api = CoinGeckoApi();
  bool _isLoading = true;
  double? _marketCap;
  double? _marketCapChange;
  double? _volume24h;

  @override
  void initState() {
    super.initState();
    _fetchGlobalStats();
  }

  Future<void> _fetchGlobalStats() async {
    final response = await _api.global.getGlobalData();

    if (!mounted) return;

    if (response.isError) {
      setState(() => _isLoading = false);
      debugPrint("Error: ${response.errorMessage}");
      return;
    }

    final data = response.data!;
    setState(() {
      _marketCap = data.totalMarketCap!['inr']?.toDouble();
      _volume24h = data.totalVolume!['inr']?.toDouble();
      _marketCapChange = data.marketCapChangePercentage24hUsd;
      _isLoading = false;
    });
  }

  String _formatNumber(double number) {
    final formatter = NumberFormat.compactCurrency(
      decimalDigits: 2,
      symbol: '\₹',
    );
    return formatter.format(number);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: Lottie.asset("assets/lottie/loading_sq.json"));
    }

    return Row(
      children: [
        Expanded(
          child: _buildCard(
            title: 'Global Market Cap',
            value: _marketCap != null ? _formatNumber(_marketCap!) : 'N/A',
            change: _marketCapChange,
          ),
        ),
        SizedBox(width: MediaQuery.of(context).size.width * 0.03),
        Expanded(
          child: _buildCard(
            title: '24h Volume',
            value: _volume24h != null ? _formatNumber(_volume24h!) : 'N/A',
            showChart: false,
          ),
        ),
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required String value,
    double? change,
    bool showChart = false,
  }) {
    return Container(
      padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.03),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(
          MediaQuery.of(context).size.width * 0.03,
        ),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        style: GoogleFonts.inter(
                          fontSize: MediaQuery.of(context).size.height * 0.024,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  if (change != null) ...[
                    const SizedBox(width: 4),
                    Icon(
                      change >= 0 ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                      color: change >= 0 ? Colors.green : Colors.red,
                      size: MediaQuery.of(context).size.height * 0.030,
                    ),
                    Text(
                      "${change.toStringAsFixed(1)}%",
                      style: GoogleFonts.inter(
                        color: change >= 0 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: MediaQuery.of(context).size.height * 0.015,
                      ),
                    ),
                  ],
                ],
              ),

              SizedBox(height: MediaQuery.of(context).size.height * 0.005),
              Text(
                title,
                style: GoogleFonts.inter(
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),

              if (showChart)
                Padding(
                  padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.01),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.15,
                    height: MediaQuery.of(context).size.height * 0.06,
                    child: CustomPaint(
                      painter: _LineChartPainter(),
                      size: Size(double.infinity, 40),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(0, size.height * 0.7);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.4,
      size.width * 0.5,
      size.height * 0.6,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.2,
      size.width,
      size.height * 0.3,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
