import 'package:financial_tracker/domain/entity/transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TransactionEntity', () {
    test('toMap/fromMap faz round-trip preservando os campos', () {
      final original = TransactionEntity(
        title: 'Salário',
        amount: 2500.0,
        date: DateTime(2026, 5, 26, 14, 30),
        type: TransactionType.income,
      );

      final restored = TransactionEntity.fromMap(original.toMap());

      expect(restored, original);
    });

    test('copyWith mantém o id e altera apenas o campo informado', () {
      final original = TransactionEntity.sampleExpense();

      final updated = original.copyWith(amount: 99.9);

      expect(updated.id, original.id);
      expect(updated.amount, 99.9);
      expect(updated.title, original.title);
      expect(updated.type, original.type);
      expect(updated.category, original.category);
    });

    test('toMap/fromMap preserva a categoria', () {
      final original = TransactionEntity(
        title: 'Cinema',
        amount: 40,
        date: DateTime(2026, 3, 10),
        type: TransactionType.expense,
        category: TransactionCategory.lazer,
      );

      final restored = TransactionEntity.fromMap(original.toMap());

      expect(restored.category, TransactionCategory.lazer);
      expect(restored, original);
    });

    test('fromMap usa categoria "outros" quando o campo está ausente', () {
      final restored = TransactionEntity.fromMap({
        'id': 'abc',
        'title': 'Antiga',
        'amount': 10.0,
        'date': DateTime(2026, 1, 1).toUtc().toIso8601String(),
        'type': 'expense',
      });

      expect(restored.category, TransactionCategory.outros);
    });
  });
}
