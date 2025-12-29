import 'package:coingecko_api/data/search_trending.dart';
import 'package:cryptox/pages/cryptodetailpage.dart' show CryptoDetailPage;
import 'package:flutter/material.dart';
import 'package:coingecko_api/coingecko_api.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class CryptoStatsWidget extends StatefulWidget {
  const CryptoStatsWidget({super.key});

  @override
  State<CryptoStatsWidget> createState() => _CryptoStatsWidgetState();
}

class _CryptoStatsWidgetState extends State<CryptoStatsWidget> {
  final CoinGeckoApi _api = CoinGeckoApi();
  List<dynamic> _trendingCoins = [];
  List<dynamic> _topGainers = [];
  bool _isLoadingTrending = true;
  bool _isLoadingGainers = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    await Future.wait([_fetchTrendingCoins(), _fetchTopGainers()]);
  }

  Future<void> _fetchTrendingCoins() async {
    if (!mounted) return;
    setState(() => _isLoadingTrending = true);

    final trendingResult = await _api.trending.getSearchTrending();
    if (trendingResult.isError) {
      if (!mounted) return;
      setState(() {
        _errorMessage = "Error: ${trendingResult.errorMessage}";
        _isLoadingTrending = false;
      });
      return;
    }

    final List<String> trendingCoinIds = trendingResult.data!.coins
        .map((SearchTrendingCoin coin) => coin.id)
        .toList();

    final marketsResult = await _api.coins.listCoinMarkets(
      vsCurrency: 'inr',
      coinIds: trendingCoinIds,
    );

    if (!mounted) return;
    if (marketsResult.isError) {
      setState(() {
        _errorMessage = "Error: ${marketsResult.errorMessage}";
        _isLoadingTrending = false;
      });
    } else {
      final Map<String, dynamic> marketsMap = {
        for (var coin in marketsResult.data!) coin.id: coin,
      };
      final sortedTrendingList = trendingCoinIds
          .map((id) => marketsMap[id])
          .where((coin) => coin != null)
          .cast<dynamic>()
          .toList();

      setState(() {
        _trendingCoins = sortedTrendingList.take(3).toList();
        _isLoadingTrending = false;
      });
    }
  }

  Future<void> _fetchTopGainers() async {
    if (!mounted) return;
    setState(() => _isLoadingGainers = true);

    final marketsResult = await _api.coins.listCoinMarkets(
      vsCurrency: 'inr',
      order: 'market_cap_desc',
      itemsPerPage: 250,
      page: 1,
    );

    if (!mounted) return;
    if (marketsResult.isError) {
      setState(() {
        _errorMessage = "Error: ${marketsResult.errorMessage}";
        _isLoadingGainers = false;
      });
    } else {
      List<dynamic> allCoins = marketsResult.data!;
      allCoins.sort(
        (a, b) => (b.priceChangePercentage24h ?? 0.0).compareTo(
          a.priceChangePercentage24h ?? 0.0,
        ),
      );
      setState(() {
        _topGainers = allCoins.take(3).toList();
        _isLoadingGainers = false;
      });
    }
  }

  String _formatPrice(double? price) {
    if (price == null) return 'N/A';
    if (price < 0.01) {
      return NumberFormat.simpleCurrency(
        decimalDigits: 5,
        locale: 'en_IN',
      ).format(price);
    } else if (price < 1) {
      return NumberFormat.simpleCurrency(
        decimalDigits: 4,
        locale: 'en_IN',
      ).format(price);
    } else {
      return NumberFormat.simpleCurrency(
        decimalDigits: 2,
        locale: 'en_IN',
      ).format(price);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_errorMessage != null)
          Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * 0.02),
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildSectionCard(
                title: 'Trending',
                icon: '🔥',
                coins: _trendingCoins,
                isLoading: _isLoadingTrending,
              ),
            ),
            SizedBox(width: MediaQuery.of(context).size.width * 0.04),
            Expanded(
              child: _buildSectionCard(
                title: 'Top Gainers',
                icon: '🚀',
                coins: _topGainers,
                isLoading: _isLoadingGainers,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String icon,
    required List<dynamic> coins,
    required bool isLoading,
  }) {
    return Container(
      padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(MediaQuery.of(context).size.width * 0.03),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {},
            child: Row(
              children: [
                Text(icon, style: GoogleFonts.inter(fontSize: MediaQuery.of(context).size.height * 0.022)),
                SizedBox(width: MediaQuery.of(context).size.width * 0.02,),
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: MediaQuery.of(context).size.height * 0.02,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: MediaQuery.of(context).size.height * 0.01),
          isLoading
              ? SizedBox(
                  height: MediaQuery.of(context).size.height * 0.18,
                  child: Center(child: CircularProgressIndicator()),
                )
              : Column(
                  children: coins
                      .map((coin) => _buildCoinListItem(coin))
                      .toList(),
                ),
        ],
      ),
    );
  }
  Widget _buildCoinListItem(dynamic coin) {
  final bool isPositive =
      coin.priceChangePercentage24h != null &&
      coin.priceChangePercentage24h! >= 0;

  final Color changeColor = isPositive
      ? const Color(0xFF16C784)
      : const Color(0xFFEA3943);

  final IconData changeIcon =
      isPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down;

  return InkWell(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CryptoDetailPage(
            coin: coin, // ✅ This is a Market object
          ),
        ),
      );
    },
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: MediaQuery.of(context).size.height * 0.012),
      child: Row(
        children: [
          Image.network(
            coin.image ?? '',
            width: MediaQuery.of(context).size.width * 0.07,
            height: MediaQuery.of(context).size.height * 0.035,
            errorBuilder: (context, error, stackTrace) =>
                Icon(Icons.currency_bitcoin, size: MediaQuery.of(context).size.height * 0.035,),
          ),
          SizedBox(width: MediaQuery.of(context).size.width * 0.025,),
          Flexible(
            child: Text(
              coin.name,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: MediaQuery.of(context).size.height * 0.018,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatPrice(coin.currentPrice),
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: MediaQuery.of(context).size.height * 0.018,
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.0025,),
              Row(
                children: [
                  Icon(changeIcon, color: changeColor, size: MediaQuery.of(context).size.height * 0.027,),
                  Text(
                    '${(coin.priceChangePercentage24h ?? 0.0).toStringAsFixed(1)}%',
                    style: GoogleFonts.inter(
                      color: changeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

}
