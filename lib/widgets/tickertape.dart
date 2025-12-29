import 'package:flutter/material.dart';
import 'package:coingecko_api/coingecko_api.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:marquee/marquee.dart';

class TickerTape extends StatefulWidget {
  const TickerTape({Key? key}) : super(key: key);

  @override
  State<TickerTape> createState() => _TickerTapeState();
}

class _TickerTapeState extends State<TickerTape> {
  final _coinGecko = CoinGeckoApi();
  List<dynamic> _coins = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final response = await _coinGecko.coins.listCoinMarkets(
      vsCurrency: 'inr',
    );

    if (!response.isError) {
      setState(() {
        _coins = response.data;
        _loading = false;
      });
    } else {
      debugPrint('Error fetching data: ${response.errorMessage}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: Lottie.asset("assets/lottie/dots_loading.json"));
    }

    return Container(
      color: Colors.white,
      height: MediaQuery.of(context).size.height * 0.05,
      width: double.infinity,
      child: Marquee(
        text: _coins.map((coin) {
          final symbol = coin.symbol?.toUpperCase() ?? '';
          final price = coin.currentPrice?.toStringAsFixed(2) ?? 'N/A';
          final change = coin.priceChangePercentage24h ?? 0.0;
          final arrow = change >= 0 ? '▲' : '▼';
          final colorEmoji = change >= 0 ? '🟢' : '🔴';
          return " $symbol  \₹${price}  $arrow ${change.toStringAsFixed(2)}% $colorEmoji  | ";
        }).join(),
        style: GoogleFonts.inter(
          color: Colors.black,
          fontSize: MediaQuery.of(context).size.height * 0.02,
          fontWeight: FontWeight.w500,
        ),
        blankSpace: 60,
        velocity: 40.0,
      ),
    );
  }
}
