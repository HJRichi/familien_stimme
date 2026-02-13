import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'screens/favoriten_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ← Falls noch nicht da
  await initializeDateFormatting('de_DE', null); // ← NEU: Deutsche Locale

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Familien Stimme',
      theme: ThemeData(
        primaryColor: Colors.blue,
        fontFamily: 'Roboto',
      ),
      home: const FavoritenScreen(), // Start ohne vorausgewählten Kontakt
      debugShowCheckedModeBanner: false,
    );
  }
}