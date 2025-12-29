// ignore_for_file: avoid_unnecessary_containers

import 'package:cryptox/pages/search.dart';
import 'package:cryptox/widgets/crypto_table.dart';
import 'package:cryptox/widgets/tickertape.dart';
import 'package:cryptox/widgets/top_stats.dart';
import 'package:cryptox/widgets/world_stats.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  void _goToSearch(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        surfaceTintColor: Colors.white,
        title: SizedBox(height: MediaQuery.of(context).size.height * 0.050,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image(image: AssetImage("assets/images/pulsex_logo_black.png",),fit: BoxFit.contain,),
          ],
        )),
        backgroundColor: Colors.white,
        centerTitle: false,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Padding(
          padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.03),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => _goToSearch(context),
                child: AbsorbPointer(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search Coins',
                      hintStyle: GoogleFonts.poppins(fontSize: MediaQuery.of(context).size.height * 0.022),
                      prefixIcon: Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(vertical: MediaQuery.of(context).size.height * 0.015),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(MediaQuery.of(context).size.width * 0.03),
                        borderSide: BorderSide(color: Colors.grey, width: MediaQuery.of(context).size.width * 0.0125,),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.012),
              TickerTape(),
              Divider(height: MediaQuery.of(context).size.height * 0.018, color: Colors.grey.shade500, thickness: 1),
              SizedBox(height: MediaQuery.of(context).size.height * 0.01),
              GlobalMarketStatsCard(),
              SizedBox(height: MediaQuery.of(context).size.height * 0.018),
              Container(child: CryptoTableWidget()),
              SizedBox(height: MediaQuery.of(context).size.height * 0.018),
              CryptoStatsWidget(),
              SizedBox(height: MediaQuery.of(context).size.height * 0.012),
            ],
          ),
        ),
      ),
    );
  }
}
