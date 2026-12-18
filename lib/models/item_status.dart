/// État d'un objet déclaré par l'étudiant.
enum ItemStatus {
  lost('perdu', 'Perdu'),
  found('trouve', 'Trouvé'),
  returned('rendu', 'Rendu');

  const ItemStatus(this.code, this.label);

  final String code;
  final String label;

  static ItemStatus fromCode(String? code) {
    return ItemStatus.values.firstWhere(
      (status) => status.code == code,
      orElse: () => ItemStatus.lost,
    );
  }
}

/// Catégories proposées dans le formulaire.
class ItemCategories {
  const ItemCategories._();

  static const List<String> all = [
    'Clés',
    'Carte étudiante',
    'Électronique',
    'Vêtement',
    'Livre',
    'Autre',
  ];
}
