class Parfum {
  final int? id;
  final String nom;
  final String marque;
  final String categorie; // Homme, Femme, Mixte
  final double prix;
  final int stock;
  final String description;

  const Parfum({
    this.id,
    required this.nom,
    required this.marque,
    required this.categorie,
    required this.prix,
    required this.stock,
    this.description = '',
  });

  /// Construit un Parfum à partir d'une ligne MySQL (ResultRow.fields).
  factory Parfum.fromMap(Map<String, dynamic> m) {
    final desc = m['description'];
    return Parfum(
      id: m['id'] as int?,
      nom: m['nom'].toString(),
      marque: m['marque'].toString(),
      categorie: m['categorie'].toString(),
      prix: double.parse(m['prix'].toString()),
      stock: m['stock'] as int,
      description: desc == null ? '' : desc.toString(),
    );
  }
}
