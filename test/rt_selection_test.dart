import 'package:flutter_test/flutter_test.dart';
import 'package:qurban_app/models/models.dart';

void main() {
  test('RT is preserved for family and transaction data', () {
    final family = FamilyModel(
      id: 'FAM_99',
      headName: 'Pak RT Test',
      phone: '081111111111',
      members: ['Istri'],
      savingsTarget: 3500000,
      targetType: 'Kambing',
      joinDate: DateTime.now(),
      rt: 'RT 03',
    );

    final transaction = TransactionModel(
      id: 'TX_TEST',
      familyId: family.id,
      familyName: family.headName,
      type: 'Setoran',
      amount: 500000,
      date: DateTime.now(),
      status: 'Pending',
      notes: 'Setoran via aplikasi',
      rt: 'RT 03',
    );

    expect(family.rt, 'RT 03');
    expect(transaction.rt, 'RT 03');

    final familyMap = family.toMap();
    final transactionMap = transaction.toMap();

    expect(familyMap['rt'], 'RT 03');
    expect(transactionMap['rt'], 'RT 03');

    final restoredFamily = FamilyModel.fromMap(familyMap);
    final restoredTransaction = TransactionModel.fromMap(transactionMap);

    expect(restoredFamily.rt, 'RT 03');
    expect(restoredTransaction.rt, 'RT 03');
  });
}
