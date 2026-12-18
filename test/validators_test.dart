import 'package:campus_trouves/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('refuse un email vide ou mal formé', () {
    expect(Validators.email(''), 'L\'email est obligatoire.');
    expect(Validators.email('etudiant'), 'Adresse email invalide.');
    expect(Validators.email('etudiant@campus.fr'), isNull);
  });

  test('signale un mot de passe trop court', () {
    expect(Validators.password(''), 'Le mot de passe est obligatoire.');
    expect(
      Validators.password('12345'),
      'Mot de passe trop court (6 caractères minimum).',
    );
    expect(Validators.password('secret'), isNull);
  });

  test('exige un nom d\'au moins deux caractères', () {
    expect(Validators.displayName(' '), 'Le nom est obligatoire.');
    expect(
      Validators.displayName('A'),
      'Le nom doit contenir au moins 2 caractères.',
    );
    expect(Validators.displayName('Léa'), isNull);
  });
}
