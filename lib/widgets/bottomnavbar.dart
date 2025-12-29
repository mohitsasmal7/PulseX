import 'package:cryptox/aibot.dart';
import 'package:cryptox/pages/cryptoexch.dart';
import 'package:cryptox/pages/home.dart';
import 'package:cryptox/pages/news_page.dart';
import 'package:cryptox/pages/search.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});
  List<Widget> _buildScreens() {
    return [Home()];
  }

  @override
  Widget build(BuildContext context) {
    return PersistentTabView(
      tabs: [
        PersistentTabConfig(
          screen: Home(),
          item: ItemConfig(
            activeForegroundColor: const Color.fromARGB(255, 0, 38, 255),
            icon: Icon(Icons.home_max),
            title: "Home",
            textStyle: GoogleFonts.poppins(),
          ),
        ),
        PersistentTabConfig(
          screen: SearchPage(),
          item: ItemConfig(
            activeForegroundColor:  Color.fromARGB(255, 0, 38, 255),
            icon: Icon(Icons.search),
            title: "Search",
            textStyle: GoogleFonts.poppins(),
          ),
        ),
        PersistentTabConfig(
          screen: CryptoNewsPage(),
          item: ItemConfig(
            activeForegroundColor:  Color.fromARGB(255, 0, 38, 255),
            icon: Icon(Icons.auto_graph_rounded),
            title: "Trending",
            textStyle: GoogleFonts.poppins(),
          ),
        ),
        PersistentTabConfig(
          screen: ConverterPage(),
          item: ItemConfig(
            activeForegroundColor:  Color.fromARGB(255, 0, 38, 255),
            icon: Icon(Icons.calculate_rounded),
            title: "Converter",
            textStyle: GoogleFonts.poppins(),
          ),
        ),
        PersistentTabConfig(
          screen: ChatScreen(),
          item: ItemConfig(
            activeForegroundColor:  Color.fromARGB(255, 0, 38, 255),
            icon: Icon(Icons.calculate_rounded),
            title: "Binary AI",
            textStyle: GoogleFonts.poppins(),
          ),
        ),

      ],
      navBarBuilder: (NavBarConfig) => Style6BottomNavBar(
        height: MediaQuery.of(context).size.height * 0.075,
        navBarDecoration: NavBarDecoration(
          
          boxShadow: [
            // This gives a subtle top border line
            const BoxShadow(
              color: Colors.grey, // your border color
              spreadRadius: 0,
              blurRadius: 0,
              offset: Offset(0, -1), // negative Y = top border
            ),
          ],
        ),
        navBarConfig: NavBarConfig,
      ),
    );
  }
}
