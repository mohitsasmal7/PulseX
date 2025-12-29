// ignore_for_file: unnecessary_null_comparison, deprecated_member_use

import 'dart:async';
import 'package:cryptox/pages/cryptodetailnew.dart';
import 'package:flutter/material.dart';
import 'package:coingecko_api/coingecko_api.dart';
import 'package:google_fonts/google_fonts.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> with TickerProviderStateMixin {
  final CoinGeckoApi _api = CoinGeckoApi();
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  List<dynamic> _results = [];
  Map<String, dynamic> _coinPrices = {}; // Store price and 24h change
  bool _loading = false;
  String? _error;

  List<dynamic> _highlightCoins = [];
  bool _highlightLoading = true;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _fetchHighlightCoins("trending");
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // ---------------- SEARCH ----------------
  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _searchCoins(query);
    });
  }

  Future<void> _searchCoins(String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      setState(() {
        _results = [];
        _coinPrices = {};
        _error = null;
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _api.search.searchFor(query: q);

      if (res.isError) {
        setState(() {
          _error = 'API error ${res.errorCode}: ${res.errorMessage}';
          _results = [];
          _coinPrices = {};
        });
      } else {
        final coins = res.data?.coins ?? [];
        setState(() {
          _results = coins;
        });

        // Fetch live price and 24h change for searched coins
        if (coins.isNotEmpty) {
          final ids = coins.map((coin) => coin.id).toList();
          final priceRes = await _api.coins.listCoinMarkets(
            vsCurrency: 'inr',
            coinIds: ids,
            itemsPerPage: ids.length,
            page: 1,
            sparkline: false,
            priceChangePercentageIntervals: ['24h'],
          );

          if (!priceRes.isError) {
            setState(() {
              _coinPrices = {
                for (var coin in priceRes.data)
                  coin.id: {
                    'price': coin.currentPrice,
                    'change': coin.priceChangePercentage24h,
                  },
              };
            });
          }
        }
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _results = [];
        _coinPrices = {};
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ---------------- HIGHLIGHTS ----------------
  Future<void> _fetchHighlightCoins(String type) async {
    setState(() => _highlightLoading = true);

    try {
      if (type == 'trending') {
        final trendingRes = await _api.trending.getSearchTrending();
        if (!trendingRes.isError && trendingRes.data?.coins != null) {
          final idsList = trendingRes.data!.coins
              .map((t) => t.id)
              .where((id) => id != null)
              .cast<String>()
              .toList();

          if (idsList.isNotEmpty) {
            final marketsRes = await _api.coins.listCoinMarkets(
              vsCurrency: 'inr',
              coinIds: idsList,
              itemsPerPage: idsList.length,
              page: 1,
              sparkline: false,
              priceChangePercentageIntervals: ['24h'],
            );

            if (!marketsRes.isError) {
              setState(() => _highlightCoins = marketsRes.data);
            } else {
              debugPrint('Markets error: ${marketsRes.errorMessage}');
              setState(() => _highlightCoins = []);
            }
          } else {
            setState(() => _highlightCoins = []);
          }
          return;
        }
      }

      // Other types: top_gainers / top_losers / recent
      final res = await _api.coins.listCoinMarkets(
        vsCurrency: 'inr',
        order: 'market_cap_desc',
        itemsPerPage: 100,
        page: 1,
        sparkline: false,
        priceChangePercentageIntervals: ['24h'],
      );

      if (res.isError) {
        debugPrint('listCoinMarkets error: ${res.errorMessage}');
        setState(() => _highlightCoins = []);
      } else {
        var markets = (res.data).cast<dynamic>();

        if (type == 'top_gainers') {
          markets.sort(
            (a, b) => (b.priceChangePercentage24h ?? 0).compareTo(
              a.priceChangePercentage24h ?? 0,
            ),
          );
        } else if (type == 'top_losers') {
          markets.sort(
            (a, b) => (a.priceChangePercentage24h ?? 0).compareTo(
              b.priceChangePercentage24h ?? 0,
            ),
          );
        }

        setState(() => _highlightCoins = markets.take(20).toList());
      }
    } catch (e, st) {
      debugPrint('fetchHighlightCoins exception: $e\n$st');
      setState(() => _highlightCoins = []);
    } finally {
      if (mounted) setState(() => _highlightLoading = false);
    }
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final bool searching = _controller.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: true,
        backgroundColor: Colors.white,
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(
            icon: Icon(Icons.search_rounded),
            hintText: 'Search Crypto Currency Coins',
            border: InputBorder.none,
          ),
          onChanged: _onQueryChanged,
        ),
      ),
      body: _loading
          ? const LinearProgressIndicator()
          : searching
          ? _buildSearchResults()
          : _buildHighlightsSection(),
    );
  }

  Widget _buildSearchResults() {
    if (_error != null) {
      return Center(
        child: Text(_error!, style: const TextStyle(color: Colors.red)),
      );
    }

    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final coin = _results[index];
        final coinPrice = _coinPrices[coin.id]?['price'];
        final coinChange = _coinPrices[coin.id]?['change'] ?? 0.0;
        final isPositive = (coinChange ?? 0) >= 0;

        return ListTile(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SearchCryptoDetailPage(coinId: coin.id),
              ),
            );
          },
          leading: coin.thumb.isNotEmpty
              ? Image.network(
                  coin.thumb,
                  width: MediaQuery.of(context).size.width * 0.09,
                  height: MediaQuery.of(context).size.height * 0.045,
                )
              : SizedBox(
                  width: MediaQuery.of(context).size.width * 0.09,
                  height: MediaQuery.of(context).size.height * 0.045,
                ),
          title: Text(coin.name, style: GoogleFonts.inter()),
          subtitle: Text(coin.symbol.toUpperCase(), style: GoogleFonts.inter()),
          trailing: coinPrice != null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\₹${coinPrice.toStringAsFixed(2)}',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: MediaQuery.of(context).size.height * 0.02,
                      ),
                    ),
                    Text(
                      '${coinChange.toStringAsFixed(2)}%',
                      style: GoogleFonts.inter(
                        color: isPositive ? Colors.green : Colors.red,
                        fontSize: MediaQuery.of(context).size.height * 0.018,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              : Text('#${coin.marketCapRank}'),
        );
      },
    );
  }

  Widget _buildHighlightsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.of(context).size.width * 0.04,
            vertical: MediaQuery.of(context).size.height * 0.012,
          ),
          child: Text(
            "Coin Highlights",
            style: GoogleFonts.inter(
              fontSize: MediaQuery.of(context).size.height * 0.022,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.03,
          child: TabBar(
            dividerColor: Colors.transparent,
            tabAlignment: TabAlignment.start,
            controller: _tabController,
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.black,
            indicator: BoxDecoration(
              color: Color(0xFF6200EE),
              borderRadius: BorderRadius.circular(5),
            ),
            tabs: [
              SizedBox(
                width:
                    MediaQuery.of(context).size.width *
                    0.175, // Dynamic Width for 70 (Example: 17.5% of screen width)
                child: Tab(text: "Trending"),
              ),
              SizedBox(
                width:
                    MediaQuery.of(context).size.width *
                    0.225, // Dynamic Width for 90 (Example: 22.5% of screen width)
                child: Tab(text: "Top Gainers"),
              ),
              SizedBox(
                width:
                    MediaQuery.of(context).size.width *
                    0.225, // Dynamic Width for 90 (Example: 22.5% of screen width)
                child: Tab(text: "Top Losers"),
              ),
              SizedBox(
                width:
                    MediaQuery.of(context).size.width *
                    0.175, // Dynamic Width for 70 (Example: 17.5% of screen width)
                child: Tab(text: "Recent"),
              ),
            ],
            onTap: (index) {
              switch (index) {
                case 1:
                  _fetchHighlightCoins("top_gainers");
                  break;
                case 2:
                  _fetchHighlightCoins("top_losers");
                  break;
                case 3:
                  _fetchHighlightCoins("recent");
                  break;
                default:
                  _fetchHighlightCoins("trending");
              }
            },
          ),
        ),
        SizedBox(height: MediaQuery.of(context).size.height * 0.01),
        Expanded(
          child: _highlightLoading
              ? const Center(child: CircularProgressIndicator())
              : LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
                    return GridView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width * 0.03,
                        vertical: MediaQuery.of(context).size.height * 0.01,
                      ),
                      itemCount: _highlightCoins.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 2.3,
                      ),
                      itemBuilder: (context, index) {
                        final coin = _highlightCoins[index];
                        final priceChange =
                            coin.priceChangePercentage24h ?? 0.0;
                        final isPositive = priceChange >= 0;

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SearchCryptoDetailPage(coinId: coin.id),
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal:
                                  MediaQuery.of(context).size.width *
                                  0.03, // Dynamic Horizontal (Example: 3% of screen width for 12)
                              vertical:
                                  MediaQuery.of(context).size.height *
                                  0.01, // Dynamic Vertical (Example: 1% of screen height for 8)
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(
                                MediaQuery.of(context).size.width * 0.03,
                              ),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(50),
                                  child: Image.network(
                                    coin.image,
                                    width:
                                        MediaQuery.of(context).size.width *
                                        0.08,
                                    height:
                                        MediaQuery.of(context).size.height *
                                        0.04,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.025,
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        coin.symbol.toUpperCase(),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize:
                                              MediaQuery.of(
                                                context,
                                              ).size.height *
                                              0.017,
                                        ),
                                      ),
                                      Text(
                                        coin.name,
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize:
                                              MediaQuery.of(
                                                context,
                                              ).size.height *
                                              0.015,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal:
                                        MediaQuery.of(context).size.width *
                                        0.02,
                                    vertical:
                                        MediaQuery.of(context).size.height *
                                        0.005,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isPositive
                                        ? Colors.green.withOpacity(0.1)
                                        : Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isPositive
                                            ? Icons.arrow_upward
                                            : Icons.arrow_downward,
                                        color: isPositive
                                            ? Colors.green
                                            : Colors.red,
                                        size: 14,
                                      ),
                                      Text(
                                        "${priceChange.toStringAsFixed(1)}%",
                                        style: TextStyle(
                                          color: isPositive
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
