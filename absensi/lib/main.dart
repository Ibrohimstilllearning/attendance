import 'package:absensi/absensi_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final String baseUrl = 'http://192.168.1.211:5000';

void main () {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white
      ),
      home: Scaffold(
        body: Center(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 100),
            child: Image.asset(
            'assets/img-start.png',
            width: 250,
            height: 250,
            ),
          ),
          Text(
            'Selamat Datang Di Absensi',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 25
            )
          ),
          Padding(
            padding: EdgeInsets.only(top: 15),
            child:  Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AbsensiPage(baseUrl: baseUrl))),
                 style: ElevatedButton.styleFrom(
                 backgroundColor: Colors.lightBlueAccent,
                 foregroundColor: Colors.white,
                 padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15)
          ),
           child: Text('Mulai'),
              ),
          ),
          )
        ],
      )
    ),
      )
    ) ;
  }
}