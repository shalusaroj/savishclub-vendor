import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/splash_screen.dart';


class AppRoutes {
  static const String splash = '/';


  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => SplashScreen());

      default:
        return MaterialPageRoute(builder: (_) => SplashScreen());
    }
  }
}


