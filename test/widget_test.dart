import 'package:campus_trouves/models/item_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reconnaît le code de statut stocké dans Firestore', () {
    expect(ItemStatus.fromCode('trouve'), ItemStatus.found);
    expect(ItemStatus.fromCode('inconnu'), ItemStatus.lost);
  });
}
