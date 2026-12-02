import 'package:flutter/material.dart';

/// Page 5 : à propos (Stateless).
class AboutPage extends StatelessWidget {
  static const route = '/about';
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('À propos')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.spa, size: 80),
              SizedBox(height: 12),
              Text('Parfum Magazin',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Mini-projet Flutter + MySQL\nVersion 1.0.0',
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
