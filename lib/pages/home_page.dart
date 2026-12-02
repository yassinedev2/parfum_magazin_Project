import 'package:flutter/material.dart';
import '../models/parfum.dart';
import '../services/db_service.dart';
import '../widgets/dialogs.dart';
import 'about_page.dart';
import 'login_page.dart';
import 'parfum_detail_page.dart';
import 'parfum_form_page.dart';

/// Page 2 : liste des parfums avec recherche, filtre, suppression.
class HomePage extends StatefulWidget {
  static const route = '/home';
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _categories = ['Tous', 'Homme', 'Femme', 'Mixte'];

//search controller, category filter, list of parfums, loading state, error message

  final _searchCtrl = TextEditingController();
  String _categorie = 'Tous';
  List<Parfum> _parfums = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

///load function
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await DbService.instance
          .getParfums(search: _searchCtrl.text, categorie: _categorie);
      if (!mounted) return;
      setState(() => _parfums = list);
    } on DbException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([Parfum? p]) async {
    final changed =
        await Navigator.pushNamed(context, ParfumFormPage.route, arguments: p);
    if (changed == true) _load();
  }

  Future<void> _delete(Parfum p) async {
    final ok = await Dialogs.confirm(context,
        title: 'Supprimer ?',
        message: 'Voulez-vous vraiment supprimer « ${p.nom} » ?',
        confirmText: 'Supprimer');
    if (!ok) return;
    try {
      await DbService.instance.deleteParfum(p.id!);
      if (!mounted) return;
      Dialogs.snack(context, '« ${p.nom} » supprimé');
      _load();
    } on DbException catch (e) {
      if (mounted) {
        Dialogs.info(context, title: 'Erreur', message: e.message, error: true);
      }
    }
  }

  ///logout function

  Future<void> _logout() async {
    final ok = await Dialogs.confirm(context,
        title: 'Déconnexion',
        message: 'Quitter la session ?',
        confirmText: 'Déconnexion');
    if (ok && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, LoginPage.route, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ///scaffold basic structure of a screen
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes parfums'),
        actions: [
          IconButton(
              tooltip: 'À propos',
              icon: const Icon(Icons.info_outline),
              onPressed: () => Navigator.pushNamed(context, AboutPage.route)),
          IconButton(
              tooltip: 'Déconnexion',
              icon: const Icon(Icons.logout),
              onPressed: _logout),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher par nom ou marque',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _load();
                        }),
              ),
              onChanged: (_) => _load(),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: _categories
                  .map((c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        ///ChoiceChip creates a selectable category button.
                        child: ChoiceChip(
                          label: Text(c),
                          selected: _categorie == c,
                          onSelected: (_) {
                            setState(() => _categorie = c);
                            _load();
                          },
                        ),
                      ))
                  .toList(),
            ),
          ),
          ///Expanded takes the remaining available space inside the Column.
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 56, color: Colors.grey),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }
    if (_parfums.isEmpty) {
      return const Center(child: Text('Aucun parfum trouvé.'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: _parfums.length,
        itemBuilder: (_, i) {
          final p = _parfums[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                  child: Icon(p.categorie == 'Homme'
                      ? Icons.male
                      : p.categorie == 'Femme'
                          ? Icons.female
                          : Icons.transgender)),
              title: Text(p.nom),
              subtitle: Text(
                  '${p.marque} • ${p.prix.toStringAsFixed(2)} DT • stock : ${p.stock}'),
              onTap: () =>
                  Navigator.pushNamed(context, ParfumDetailPage.route,
                      arguments: p),
              trailing: PopupMenuButton<String>(
                onSelected: (v) => v == 'edit' ? _openForm(p) : _delete(p),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Modifier')),
                  PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
