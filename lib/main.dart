import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/parfum_form_page.dart';
import 'pages/parfum_detail_page.dart';
import 'pages/about_page.dart';

void main() => runApp(const ParfumApp());

class ParfumApp extends StatelessWidget {
  const ParfumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parfum Magazin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF7B3F61), brightness: Brightness.light),
        inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
      ),
      initialRoute: LoginPage.route,
      routes: {
        LoginPage.route: (_) => const LoginPage(),
        HomePage.route: (_) => const HomePage(),
        ParfumFormPage.route: (_) => const ParfumFormPage(),
        ParfumDetailPage.route: (_) => const ParfumDetailPage(),
        AboutPage.route: (_) => const AboutPage(),
      },
    );
  }
}
