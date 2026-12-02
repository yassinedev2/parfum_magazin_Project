import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../widgets/dialogs.dart';
import 'home_page.dart';

/// Page 1 : authentification (Stateful : formulaire + boutons).
class LoginPage extends StatefulWidget {
  static const route = '/';
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _hide = true;
  bool _loading = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final ok = await DbService.instance
          .login(_userCtrl.text.trim(), _passCtrl.text);
      if (!mounted) return;
      if (ok) {
        Navigator.pushReplacementNamed(context, HomePage.route);
      } else {
        await Dialogs.info(context,
            title: 'Échec', message: 'Identifiants incorrects.', error: true);
      }
    } on DbException catch (e) {
      if (mounted) {
        await Dialogs.info(context,
            title: 'Erreur', message: e.message, error: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await DbService.instance
          .register(_userCtrl.text.trim(), _passCtrl.text);
      if (mounted) {
        await Dialogs.info(context,
            title: 'Compte créé', message: 'Vous pouvez vous connecter.');
      }
    } on DbException catch (e) {
      if (mounted) {
        await Dialogs.info(context,
            title: 'Erreur', message: e.message, error: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Icon(Icons.spa, size: 72, color: cs.primary),
                  const SizedBox(height: 8),
                  Text('Parfum Magazin',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _userCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Nom d\'utilisateur',
                        prefixIcon: Icon(Icons.person)),
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isEmpty) return 'Champ obligatoire';
                      if (s.length < 3) return 'Minimum 3 caractères';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _hide,
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                            _hide ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Champ obligatoire';
                      if (v.length < 6) return 'Minimum 6 caractères';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _loading ? null : _login,
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Se connecter'),
                    ),
                  ),
                  TextButton(
                    onPressed: _loading ? null : _register,
                    child: const Text('Créer un compte'),
                  ),
                  const SizedBox(height: 8),
                  Text('Démo : admin / admin123',
                      style: TextStyle(color: cs.outline)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
