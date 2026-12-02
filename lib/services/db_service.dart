import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/parfum.dart';

/// Erreur lisible par l'utilisateur (connexion, requête...).
class DbException implements Exception {
  final String message;
  DbException(this.message);
  @override
  String toString() => message;
}

/// Accès aux données via l'API PHP (XAMPP) qui parle à MySQL.
/// Dossier de l'API : www/gestion_parfum/ (WampServer)
/// - Émulateur Android : 10.0.2.2 (alias du PC)
/// - Web / Windows : localhost
/// - Téléphone réel : remplacer par l'IP du PC (ex. 192.168.1.15)
class DbService {
  DbService._();
  static final DbService instance = DbService._();

  static String get baseUrl {
    const folder = 'gestion-parfum';
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2/$folder';
    }
    return 'http://localhost/$folder';
  }

  static const _timeout = Duration(seconds: 8);
  static const _jsonHeaders = {'Content-Type': 'application/json'};

  /// Envoie la requête et décode le JSON, en transformant toute erreur
  /// (réseau, délai, HTTP, JSON) en DbException.
  Future<dynamic> _request(String script,
      {Map<String, dynamic>? body, Map<String, String>? query}) async {
    final uri = Uri.parse('$baseUrl/$script').replace(queryParameters: query);
    try {
      final http.Response res = body == null
          ? await http.get(uri).timeout(_timeout)
          : await http
              .post(uri, headers: _jsonHeaders, body: jsonEncode(body))
              .timeout(_timeout);
      // Retire un éventuel BOM (fichier PHP enregistré en "UTF-8 avec BOM").
      final texte = utf8.decode(res.bodyBytes).replaceFirst('﻿', '').trim();
      final dynamic data;
      try {
        data = jsonDecode(texte);
      } on FormatException {
        final extrait = texte.length > 200 ? texte.substring(0, 200) : texte;
        throw DbException(
            'Réponse invalide du serveur (code ${res.statusCode}) :\n$extrait');
      }
      if (data is Map && data['success'] == false) {
        throw DbException(data['message']?.toString() ?? 'Erreur serveur');
      }
      return data;
    } on TimeoutException {
      throw DbException('Délai dépassé : serveur injoignable.');
    } on DbException {
      rethrow;
    } catch (e) {
      throw DbException(
          'Connexion au serveur impossible. Apache/MySQL sont-ils démarrés ?\n($e)');
    }
  }

  // ---------- Authentification ----------
  /// Retourne false si identifiants incorrects.
  Future<bool> login(String username, String pwd) async {
    try {
      await _request('login.php',
          body: {'username': username, 'password': pwd});
      return true;
    } on DbException catch (e) {
      if (e.message.contains('incorrect')) return false;
      rethrow;
    }
  }

  Future<void> register(String username, String pwd) =>
      _request('register.php', body: {'username': username, 'password': pwd});

  // ---------- CRUD parfums ----------
  Future<List<Parfum>> getParfums({String search = '', String? categorie}) async {
    final data = await _request('get_parfums.php', query: {
      if (search.trim().isNotEmpty) 'search': search.trim(),
      if (categorie != null && categorie != 'Tous') 'categorie': categorie,
    });
    if (data is! List) throw DbException('Format de réponse inattendu.');
    return data
        .map((e) => Parfum.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Map<String, dynamic> _toJson(Parfum p) => {
        if (p.id != null) 'id': p.id,
        'nom': p.nom,
        'marque': p.marque,
        'categorie': p.categorie,
        'prix': p.prix,
        'stock': p.stock,
        'description': p.description,
      };

  Future<void> addParfum(Parfum p) => _request('add_parfum.php', body: _toJson(p));

  Future<void> updateParfum(Parfum p) =>
      _request('edit_parfum.php', body: _toJson(p));

  Future<void> deleteParfum(int id) =>
      _request('delete_parfum.php', body: {'id': id});
}