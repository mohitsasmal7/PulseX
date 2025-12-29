import 'package:cryptox/widgets/bottomnavbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_swipe_button/flutter_swipe_button.dart';
import 'package:google_fonts/google_fonts.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          ClipPath(
            clipper: BottomCurveClipper(),
            child: Image.asset(
              "assets/images/cyberpunk.jpg",
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.65,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.05),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Own Your Edge • Track the Market",
                  style: GoogleFonts.poppins(fontSize: MediaQuery.of(context).size.height * 0.035, fontWeight: FontWeight.w500, color: Colors.black),
                ),
                Text('Stay on top of prices, trends, and your portfolio - no complexity, just clarity.', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w400, color: Colors.black),),
                SizedBox(height: 10,),
                SwipeButton(
                  thumbPadding: EdgeInsets.all(10),
                  activeThumbColor: Color(0xFF3700B3),
                  activeTrackColor: Color.fromARGB(255, 173, 114, 255),
                  height: MediaQuery.of(context).size.height * 0.09,
                  onSwipe: (){Navigator.push(context, MaterialPageRoute(builder: (context) => BottomNavBar()));},
                  child: Text(" Ride the Bull", style: GoogleFonts.quicksand(fontSize: MediaQuery.of(context).size.height * 0.030, color: Colors.white, fontWeight: FontWeight.w500),),
                ),
                SizedBox(height: 15,),
             ],
            )
          ), 
          
        ],
      ),
    );
  }
}

class BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 50);
    path.quadraticBezierTo(
      size.width / 2, size.height,
      size.width, size.height - 50,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}