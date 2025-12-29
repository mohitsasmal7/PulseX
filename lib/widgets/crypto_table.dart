import 'package:cryptox/pages/cryptodetailpage.dart';
import 'package:flutter/material.dart';
import 'package:coingecko_api/coingecko_api.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class CryptoTableWidget extends StatefulWidget {
  const CryptoTableWidget({Key? key}) : super(key: key);

  @override
  State<CryptoTableWidget> createState() => _CryptoTableWidgetState();
}

class _CryptoTableWidgetState extends State<CryptoTableWidget> {
  final CoinGeckoApi _api = CoinGeckoApi();
  late Future<List<dynamic>> _coinsFuture;

  @override
  void initState() {
    super.initState();
    _coinsFuture = _fetchCoins();
  }

  Future<List<dynamic>> _fetchCoins() async {
    final result = await _api.coins.listCoinMarkets(
      vsCurrency: 'inr');
    if (result.isError || result.data == null) {
      throw Exception(result.errorMessage ?? 'Failed to fetch data');
    }
    return result.data!;
  }

  String _formatCurrency(num? value) {
    if (value == null) return '-';
    final format = NumberFormat.compactCurrency(symbol: '\₹');
    return format.format(value);
  }

  String _formatPercent(double? value) {
    if (value == null) return '-';
    final sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  Color _percentColor(double? value) {
    if (value == null) return Colors.grey;
    return value >= 0 ? Colors.green : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _coinsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: Lottie.asset("assets/lottie/loading_sq.json"));
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No data available'));
        }

        final coins = snapshot.data!;

        return RefreshIndicator(
          onRefresh: () async {
            setState(() => _coinsFuture = _fetchCoins());
            await _coinsFuture;
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header Row
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width * 0.03,
                  vertical: MediaQuery.of(context).size.height * 0.01,
                ),
                color: Colors.grey[200],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.075,
                      child: Text(
                        '#',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: MediaQuery.of(context).size.height * 0.018,),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Coin',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: MediaQuery.of(context).size.height * 0.018,),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Price',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: MediaQuery.of(context).size.height * 0.018,),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '24H',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: MediaQuery.of(context).size.height * 0.018,),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Market Cap',
                          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: MediaQuery.of(context).size.height * 0.018,),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: MediaQuery.of(context).size.height * 0.0012,),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                scrollDirection: Axis.vertical,
                itemCount: coins.length,
                itemBuilder: (context, index) {
                  final coin = coins[index];
              
                  final symbol = (coin.symbol ?? coin['symbol'] ?? '')
                      .toUpperCase();
                  final price =
                      coin.currentPrice ?? coin['current_price'] ?? 0.0;
                  final change =
                      coin.priceChangePercentage24h ??
                      coin['price_change_percentage_24h'] ??
                      0.0;
                  final marketCap =
                      coin.marketCap ?? coin['market_cap'] ?? 0.0;
                  final image = coin.image ?? coin['image'] ?? '';
                  final id = coin.id ?? coin['id'];
              
                  return Column(
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => CryptoDetailPage(coin: coin)));
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: MediaQuery.of(context).size.width * 0.03,
                            vertical: MediaQuery.of(context).size.height * 0.012,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.075,
                                child: Text(
                                  '${index + 1}',
                                  style: GoogleFonts.inter(color: Colors.grey),
                                ),
                              ),
                              // Coin logo + symbol
                              Expanded(
                                flex: 3,
                                child: Row(
                                  children: [
                                    Image.network(
                                      image,
                                      width: MediaQuery.of(context).size.width * 0.065,
                                      height: MediaQuery.of(context).size.height * 0.03,
                                      errorBuilder: (_, __, ___) =>
                                          Icon(Icons.monetization_on),
                                    ),
                                    SizedBox(width: MediaQuery.of(context).size.width * 0.02),
                                    Flexible(
                                      child: Text(
                                        symbol,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Price
                              Expanded(
                                flex: 2,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _formatCurrency(price),
                                    textAlign: TextAlign.left,
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w500,
                                      fontSize: MediaQuery.of(context).size.height * 0.017,
                                    ),
                                  ),
                                ),
                              ),
                              // 24H change
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: EdgeInsets.only(right: MediaQuery.of(context).size.width * 0.01),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Icon(
                                          change >= 0
                                              ? Icons.arrow_drop_up
                                              : Icons.arrow_drop_down,
                                          color: _percentColor(change),
                                          size: MediaQuery.of(context).size.height * 0.022,
                                        ),
                                        Text(
                                          _formatPercent(change),
                                          style: GoogleFonts.inter(
                                            color: _percentColor(change),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              // Market Cap
                              Expanded(
                                flex: 3,
                                child: Padding(
                                  padding: EdgeInsets.only(left: MediaQuery.of(context).size.width * 0.01),
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _formatCurrency(marketCap),
                                        textAlign: TextAlign.left,
                                        style: GoogleFonts.inter(fontSize: MediaQuery.of(context).size.height * 0.017,),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 0.2,
                        
                      ), // Divider after each coin
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
