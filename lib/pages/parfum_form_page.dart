import 'package:flutter/material.dart';
import '../models/parfum.dart';
import '../services/db_service.dart';
import '../widgets/dialogs.dart';

/// Page 3 : formulaire d'ajout / modification (Stateful).
/// Reçoit un Parfum? en argument de route (null = ajout).
class ParfumFormPage extends StatefulWidget {
  static const route = '/form';
  const ParfumFormPage({super.key});

  @override
  State<ParfumFormPage> createState() => _ParfumFormPageState();
}

class _ParfumFormPageState extends State<ParfumFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _marque = TextEditingController();
  final _prix = TextEditingController();
  final _stock = TextEditingController();
  final _desc = TextEditingController();
  String _categorie = 'Mixte';
  Parfum? _edit;
  bool _init = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    //Gets the current navigation route associated with this widget.  
    //Gets the data passed from the previous page when navigating.
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Parfum) {
      _edit = arg;
      _nom.text = arg.nom;
      _marque.text = arg.marque;
      _prix.text = arg.prix.toString();
      _stock.text = arg.stock.toString();
      _desc.text = arg.description;
      _categorie = arg.categorie;
    }
  }

  @override
  void dispose() {
    for (final c in [_nom, _marque, _prix, _stock, _desc]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await Dialogs.confirm(context,
        title: _edit == null ? 'Ajouter' : 'Modifier',
        message: _edit == null
            ? 'Enregistrer ce nouveau parfum ?'
            : 'Enregistrer les modifications ?');
    if (!ok) return;

    final p = Parfum(
      id: _edit?.id,
      nom: _nom.text.trim(),
      marque: _marque.text.trim(),
      categorie: _categorie,
      prix: double.parse(_prix.text.trim().replaceAll(',', '.')),
      stock: int.parse(_stock.text.trim()),
      description: _desc.text.trim(),
    );

    setState(() => _saving = true);
    try {
      if (_edit == null) {
        await DbService.instance.addParfum(p);
      } else {
        await DbService.instance.updateParfum(p);
      }
      if (!mounted) return;
      await Dialogs.info(context,
          title: 'Succès',
          message: _edit == null ? 'Parfum ajouté.' : 'Parfum modifié.');
      if (mounted) Navigator.pop(context, true);
    } on DbException catch (e) {
      if (mounted) {
        await Dialogs.info(context,
            title: 'Erreur', message: e.message, error: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_edit == null ? 'Nouveau parfum' : 'Modifier le parfum')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nom,
                decoration: const InputDecoration(labelText: 'Nom'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _marque,
                decoration: const InputDecoration(labelText: 'Marque'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _categorie,
                decoration: const InputDecoration(labelText: 'Catégorie'),
                items: const ['Homme', 'Femme', 'Mixte']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _categorie = v ?? 'Mixte'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _prix,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Prix (DT)'),
                validator: (v) {
                  if (_required(v) != null) return 'Champ obligatoire';
                  final n = double.tryParse(v!.trim().replaceAll(',', '.'));
                  if (n == null) return 'Nombre invalide';
                  if (n <= 0) return 'Le prix doit être > 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock'),
                validator: (v) {
                  if (_required(v) != null) return 'Champ obligatoire';
                  final n = int.tryParse(v!.trim());
                  if (n == null) return 'Entier invalide';
                  if (n < 0) return 'Le stock ne peut pas être négatif';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _desc,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Enregistrer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
