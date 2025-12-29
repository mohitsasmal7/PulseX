import 'package:coingecko_api/coingecko_result.dart' show CoinGeckoResult;
import 'package:coingecko_api/data/market.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:coingecko_api/coingecko_api.dart';
import 'package:coingecko_api/data/coin_short.dart';
import 'package:coingecko_api/data/price_info.dart';
import 'package:collection/collection.dart';
import 'package:google_fonts/google_fonts.dart';

/// Helper class to store coin + image URL
class CoinWithImage {
  final CoinShort coin;
  final String imageUrl;

  CoinWithImage({required this.coin, required this.imageUrl});
}

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final _api = CoinGeckoApi();

  final Set<String> _allowedCryptoNames = {
    'Bitcoin',
    'Ethereum',
    'BNB',
    'Tether',
    'XRP',
    'Solana',
    'USD Coin',
    'Dogecoin',
    'Cardano',
    'Avalanche',
    'Litecoin',
    'Tron',
    'Stellar',
    'Polkadot',
    'Chainlink',
    'Wrapped Bitcoin',
    'Bitcoin Cash',
    'LEO Token',
    'Hedera',
    'Sui',
    'MNT',
  };

  final Set<String> _allowedFiatSymbols = {
    'usd',
    'eur',
    'gbp',
    'jpy',
    'inr',
    'aud',
    'cad',
  };

  List<CoinWithImage> _coins = [];
  List<String> _currencies = [];

  CoinWithImage? _fromCoinWithImage;
  String? _toCurrency;

  String _result = '...';
  bool _isLoading = true;
  String? _errorMessage;

  final _amountController = TextEditingController(text: '1.0');

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _amountController.addListener(_convert);
  }

  @override
  void dispose() {
    _amountController.removeListener(_convert);
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final responses = await Future.wait([
        _api.coins.listCoins(),
        _api.simple.listSupportedVsCurrencies(),
        _api.coins.listCoinMarkets(vsCurrency: 'usd'), // to get images
      ]);

      final coinListResult = responses[0] as CoinGeckoResult<List<CoinShort>>;
      final currencyListResult = responses[1] as CoinGeckoResult<List<String>>;
      final marketResult = responses[2] as CoinGeckoResult<List<dynamic>>;

      if (coinListResult.isError ||
          currencyListResult.isError ||
          marketResult.isError) {
        throw Exception(
          coinListResult.errorMessage ??
              currencyListResult.errorMessage ??
              marketResult.errorMessage,
        );
      }

      final allCoins = coinListResult.data ?? [];
      final allCurrencies = currencyListResult.data ?? [];
      final marketData = marketResult.data ?? [];

      final filteredCoins = allCoins.where((coin) {
        return _allowedCryptoNames.contains(coin.name.toString());
      }).toList();

      final filteredCurrencies = allCurrencies.where((currency) {
        return _allowedFiatSymbols.contains(currency.toLowerCase());
      }).toList();

      final coinsWithImages = filteredCoins.map((coin) {
        final marketCoin = marketData.firstWhereOrNull((c) => c.id == coin.id);
        final imageUrl = marketCoin?.image ?? '';

        return CoinWithImage(coin: coin, imageUrl: imageUrl);
      }).toList();

      setState(() {
        _coins = coinsWithImages;
        _currencies = filteredCurrencies;

        if (_coins.isNotEmpty) {
          _fromCoinWithImage = _coins.firstWhere(
            (c) => c.coin.name.toLowerCase() == 'Bitcoin',
            orElse: () => _coins.first,
          );
          _toCurrency = _currencies.firstWhere(
            (curr) => curr.toLowerCase() == 'usd',
            orElse: () => _currencies.first,
          );
        }
      });

      await _convert();
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load data: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _convert() async {
    if (_fromCoinWithImage == null || _toCurrency == null) return;

    final amountToConvert = double.tryParse(_amountController.text) ?? 0.0;

    if (amountToConvert <= 0) {
      if (mounted) setState(() => _result = '0.00');
      return;
    }

    if (mounted) setState(() => _result = '...');

    try {
      final priceResult = await _api.simple.listPrices(
        ids: [_fromCoinWithImage!.coin.id],
        vsCurrencies: [_toCurrency!],
      );

      if (priceResult.isError) {
        throw Exception(priceResult.errorMessage);
      }

      final priceData = priceResult.data;
      final priceInfo = priceData.first;
      final rate = priceInfo.getPriceIn(_toCurrency!);

      if (rate != null) {
        final conversion = amountToConvert * rate;
        if (mounted) {
          setState(() {
            _result = conversion.toStringAsFixed(conversion < 1 ? 6 : 2);
          });
        }
      } else {
        throw Exception('Price rate not found in API response.');
      }
    } catch (e) {
      if (mounted) setState(() => _result = 'Error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('🪙 Crypto Converter', style: GoogleFonts.dmSans()),
        centerTitle: true,
        actions: [
          if (_errorMessage != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadInitialData,
              tooltip: 'Retry',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(
                  MediaQuery.of(context).size.width * 0.04,
                ),
                child: Text(_errorMessage!, textAlign: TextAlign.center),
              ),
            )
          : buildConverterUI(),
    );
  }

  Widget buildConverterUI() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.asset("assets/images/exchbkg.png", height: 200),
          SizedBox(height: MediaQuery.of(context).size.height * 0.025),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount to convert',
              labelStyle: GoogleFonts.dmSans(),
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.currency_exchange_rounded),
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).size.height * 0.03),

          // Crypto dropdown with images
          _buildDropdown<CoinWithImage>(
            label: 'From (Crypto)',

            value: _fromCoinWithImage,
            items: _coins.map((c) {
              return DropdownMenuItem<CoinWithImage>(
                value: c,
                child: Row(
                  children: [
                    Image.network(
                      c.imageUrl,
                      width: MediaQuery.of(context).size.width * 0.06,
                      height: MediaQuery.of(context).size.height * 0.03,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.monetization_on,
                        size: MediaQuery.of(context).size.height * 0.03,
                      ),
                    ),
                    SizedBox(width: MediaQuery.of(context).size.width * 0.02),
                    Expanded(
                      child: Text(
                        '(${c.coin.symbol.toUpperCase()}) ${c.coin.name} ',
                        style: GoogleFonts.inter(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (CoinWithImage? value) {
              if (value != null) {
                setState(() {
                  _fromCoinWithImage = value;
                });
                _convert();
              }
            },
          ),

          const SizedBox(height: 20),

          _buildDropdown<String>(
            label: 'To (Fiat)',
            value: _toCurrency,
            items: _currencies.map((currency) {
              return DropdownMenuItem<String>(
                value: currency,
                child: Text(
                  currency.toUpperCase(),
                  style: GoogleFonts.dmSans(),
                ),
              );
            }).toList(),
            onChanged: (String? value) {
              if (value != null) {
                setState(() => _toCurrency = value);
                _convert();
              }
            },
          ),

          SizedBox(height: MediaQuery.of(context).size.height * 0.04),

          Container(
            padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
            decoration: BoxDecoration(
              color: Color(0xFF6200EE),
              borderRadius: BorderRadius.circular(
                MediaQuery.of(context).size.width * 0.03,
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Converted Value',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: MediaQuery.of(context).size.height * 0.025,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.01),
                Text(
                  _result,
                  style: GoogleFonts.inter(
                    fontSize: MediaQuery.of(context).size.height * 0.05,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    if (value == null) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(50)),
          contentPadding: EdgeInsets.symmetric(
            horizontal: MediaQuery.of(context).size.width * 0.04,
            vertical: MediaQuery.of(context).size.height * 0.01,
          ),
          enabled: false,
        ),
        child: const Text('Loading...'),
      );
    }
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            MediaQuery.of(context).size.width * 0.02,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * 0.04,
          vertical: MediaQuery.of(context).size.height * 0.01,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
