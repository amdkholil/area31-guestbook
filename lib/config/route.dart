import 'package:flutter/material.dart';
import 'package:guestbook/app/app.dart';

class AppRoute {
  static Map<String, Widget Function(BuildContext)> router = {
    '/': (p0) => const HomePage(),
    '/init': (p0) => const InitPage(),
    '/login': (p0) => const LoginPage(),
    '/checkin': (p0) => const CheckInPage(),
    '/checkout': (p0) => const CheckOutPage(),
  };
}
