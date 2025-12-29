import 'package:flutter/material.dart';
import 'package:coingecko_api/coingecko_api.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class CryptoNewsPage extends StatefulWidget {
  const CryptoNewsPage({Key? key}) : super(key: key);

  @override
  State<CryptoNewsPage> createState() => _CryptoNewsPageState();
}

class _CryptoNewsPageState extends State<CryptoNewsPage> {
  final _api = CoinGeckoApi();
  bool _isLoading = true;
  String? _error;
  List<dynamic> _news = [];

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  Future<void> _fetchNews() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Ping API
      final result = await _api.ping.ping();

      // Fetch trending search data
      final trending = await _api.trending.getSearchTrending();

      // Check if data exists
      if (trending.isError || trending.data == null) {
        throw Exception("Failed to fetch trending coins");
      }

      final trendingCoins = trending.data!.coins;

      setState(() {
        _news = trendingCoins
            .map(
              (t) => {
                "title": "${t.name} is trending!",
                "content":
                    "Coin ${t.name} (${t.symbol.toUpperCase()}) is trending at ${t.score + 1}.",
                "image": t.large,
                "time": DateTime.now().subtract(
                  Duration(minutes: t.score * 5),
                ), // fake time
              },
            )
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = "Failed to load news: $e";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Trending Now", style: GoogleFonts.dmSans(),),
        backgroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchNews),
        ],
      ),
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _error != null
          ? Center(
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            )
          : RefreshIndicator(
              onRefresh: _fetchNews,
              color: Colors.white,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.03),
                itemCount: _news.length,
                itemBuilder: (context, index) {
                  final item = _news[index];
                  final time = item["time"] as DateTime;
                  return Card(
                    color: Colors.grey.shade100,
                    margin: EdgeInsets.symmetric(vertical: MediaQuery.of(context).size.height * 0.01),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(MediaQuery.of(context).size.width * 0.03),
                    ),
                    
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item["image"],
                          width: MediaQuery.of(context).size.width * 0.125,
                          height: MediaQuery.of(context).size.height * 0.06,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(
                        item["title"],
                        style: GoogleFonts.dmSans(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: MediaQuery.of(context).size.height * 0.005),
                          Text(
                            item["content"],
                            style: GoogleFonts.dmSans(color: Colors.black54),
                          ),
                          SizedBox(height: MediaQuery.of(context).size.height * 0.0075),
                          Text(
                            DateFormat("MMM d, yyyy – hh:mm a").format(time),
                            style: GoogleFonts.dmSans(
                              color: Colors.grey.shade700,
                              fontSize: MediaQuery.of(context).size.height * 0.015,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
