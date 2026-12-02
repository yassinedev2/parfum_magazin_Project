import 'package:flutter/material.dart';
import '../models/parfum.dart';

/// Page 4 : détail d'un parfum (Stateless : affichage simple).
class ParfumDetailPage extends StatelessWidget {
  static const route = '/detail';
  const ParfumDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = ModalRoute.of(context)!.settings.arguments as Parfum;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(p.nom)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: Icon(Icons.spa, size: 96, color: cs.primary)),
          const SizedBox(height: 16),
          Text(p.nom,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          Text(p.marque,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.outline, fontSize: 16)),
          const SizedBox(height: 24),
          _row(Icons.category, 'Catégorie', p.categorie),
          _row(Icons.payments, 'Prix', '${p.prix.toStringAsFixed(2)} DT'),
          _row(Icons.inventory_2, 'Stock',
              p.stock == 0 ? 'Rupture de stock' : '${p.stock} unités'),
          const Divider(height: 32),
          Text(p.description.isEmpty ? 'Aucune description.' : p.description),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold)),
      );
}
