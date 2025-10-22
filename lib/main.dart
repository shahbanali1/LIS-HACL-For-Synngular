import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/screen_route_name.dart';
import 'package:lis_desktop_app/screens/splash.dart';

void main() {
  //HttpOverrides.global = MyHttpOverrides(); // Add this line
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Labmatic | Adventics',
      theme: ThemeData(
          scrollbarTheme: ScrollbarThemeData(
            thumbColor: MaterialStateProperty.all<Color>(Colors.white),
            trackColor: MaterialStateProperty.all<Color>(
                const Color.fromARGB(64, 255, 255, 255)),
            thumbVisibility: MaterialStateProperty.all<bool>(true),
            thickness: MaterialStateProperty.all<double>(4.0),
          ),
          fontFamily: GoogleFonts.montserrat().fontFamily,
          scaffoldBackgroundColor: LisColor.colorWhite,
          primarySwatch: LisColor.primaryColorMat,
          textTheme: const TextTheme(
              bodyMedium: TextStyle(color: LisColor.textColor))),
      initialRoute: ScreenRouteName.splashScreenRoute,
      onGenerateRoute: (routeSettings) {
        return MaterialPageRoute(builder: (context) => const Splash());
      },
    );
  }
}
