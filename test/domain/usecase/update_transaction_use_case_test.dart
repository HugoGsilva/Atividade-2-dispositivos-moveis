import 'package:financial_tracker/common/errors/errors_classes.dart';
import 'package:financial_tracker/domain/entity/transaction_entity.dart';
import 'package:financial_tracker/domain/usecase/update_transaction_use_case_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/in_memory_transaction_repository.dart';

void main() {
  group('UpdateTransactionUseCaseImpl', () {
    test('atualiza uma transação existente preservando o id', () async {
      final original = TransactionEntity(
        title: 'Mercado',
        amount: 100,
        date: DateTime(2026, 1, 1),
        type: TransactionType.expense,
      );
      final repo = InMemoryTransactionRepository([original]);
      final useCase = UpdateTransactionUseCaseImpl(repo);

      final edited = original.copyWith(title: 'Supermercado', amount: 150);
      final result = await useCase.call((transaction: edited));

      expect(result.isSuccess, isTrue);
      expect(repo.items.single.id, original.id);
      expect(repo.items.single.title, 'Supermercado');
      expect(repo.items.single.amount, 150);
    });

    test('retorna RecordNotFound quando o id não existe', () async {
      final repo = InMemoryTransactionRepository();
      final useCase = UpdateTransactionUseCaseImpl(repo);

      final result = await useCase.call((
        transaction: TransactionEntity.sampleIncome(),
      ));

      expect(result.isFailure, isTrue);
      expect(result.failureValueOrNull, isA<RecordNotFound>());
    });
  });
}
