import 'dart:async';
import 'package:flutter/material.dart';
import './pages/weather_page.dart';

void main() {
  runZonedGuarded(() {
    runApp(const MyApp());
  }, (e, st) {
    // ignore: avoid_print
    print('Uncaught: $e\n$st');
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherPage(),
    );
  }
}
