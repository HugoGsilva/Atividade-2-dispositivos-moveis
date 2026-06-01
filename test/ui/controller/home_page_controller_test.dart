import 'package:financial_tracker/domain/entity/transaction_entity.dart';
import 'package:financial_tracker/domain/usecase/add_transaction_use_case_impl.dart';
import 'package:financial_tracker/domain/usecase/delete_transaction_use_case_impl.dart';
import 'package:financial_tracker/domain/usecase/get_all_%20transactions_use_case_impl.dart';
import 'package:financial_tracker/domain/usecase/get_transaction_by_date_use_case_impl.dart';
import 'package:financial_tracker/domain/usecase/get_transaction_use_case_impl.dart';
import 'package:financial_tracker/domain/usecase/update_transaction_use_case_impl.dart';
import 'package:financial_tracker/domain/usecase/use_case_facade.dart';
import 'package:financial_tracker/ui/controller/home_page_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/in_memory_transaction_repository.dart';

TransactionFacadeUseCases _facade(InMemoryTransactionRepository repo) {
  return TransactionFacadeUseCases(
    getAll: GetAllTransactionsUseCaseImpl(repo),
    getById: GetTransactionUseCaseImpl(repo),
    getByDate: GetTransactionBayDateUseCaseImpl(repo),
    deleteById: DeleteTransactionUseCaseImpl(repo),
    addTransaction: AddTransactionUseCaseImpl(repo),
    updateTransaction: UpdateTransactionUseCaseImpl(repo),
  );
}

void main() {
  group('HomePageController.updateTransaction', () {
    test('substitui a transação na lista mantendo o id', () async {
      final original = TransactionEntity(
        title: 'Aluguel',
        amount: 1000,
        date: DateTime(2026, 2, 1),
        type: TransactionType.expense,
      );
      final repo = InMemoryTransactionRepository([original]);
      final controller = HomePageController(
        transactionsUseCases: _facade(repo),
      );

      await controller.load.execute();
      expect(controller.transctions.value, hasLength(1));

      final edited = original.copyWith(title: 'Aluguel apto', amount: 1200);
      await controller.updateTransaction.execute(edited);

      expect(controller.updateTransaction.result?.isSuccess, isTrue);
      final stored = controller.transctions.value.single;
      expect(stored.id, original.id);
      expect(stored.title, 'Aluguel apto');
      expect(stored.amount, 1200);
    });
  });

  group('HomePageController filtros', () {
    HomePageController buildLoaded(List<TransactionEntity> seed) {
      final repo = InMemoryTransactionRepository(seed);
      return HomePageController(transactionsUseCases: _facade(repo));
    }

    final mercado = TransactionEntity(
      title: 'Mercado',
      amount: 200,
      date: DateTime(2026, 1, 5),
      type: TransactionType.expense,
      category: TransactionCategory.alimentacao,
    );
    final uber = TransactionEntity(
      title: 'Uber',
      amount: 30,
      date: DateTime(2026, 1, 6),
      type: TransactionType.expense,
      category: TransactionCategory.transporte,
    );

    test('busca textual filtra despesas por título', () async {
      final controller = buildLoaded([mercado, uber]);
      await controller.load.execute();

      controller.setSearchQuery('uber');

      expect(controller.expenses.value, hasLength(1));
      expect(controller.expenses.value.single.title, 'Uber');
    });

    test('filtro de categoria restringe a lista', () async {
      final controller = buildLoaded([mercado, uber]);
      await controller.load.execute();

      controller.setCategoryFilter(TransactionCategory.alimentacao);

      expect(controller.expenses.value, hasLength(1));
      expect(
        controller.expenses.value.single.category,
        TransactionCategory.alimentacao,
      );
    });

    test('monthlySummaries agrega receita e despesa por mês', () async {
      final controller = buildLoaded([
        TransactionEntity(
          title: 'Salário',
          amount: 3000,
          date: DateTime(2026, 1, 10),
          type: TransactionType.income,
        ),
        TransactionEntity(
          title: 'Mercado',
          amount: 200,
          date: DateTime(2026, 1, 20),
          type: TransactionType.expense,
        ),
        TransactionEntity(
          title: 'Aluguel',
          amount: 1000,
          date: DateTime(2026, 2, 5),
          type: TransactionType.expense,
        ),
      ]);
      await controller.load.execute();

      final summaries = controller.monthlySummaries.value;
      expect(summaries, hasLength(2));
      expect(summaries.first.month, DateTime(2026, 1));
      expect(summaries.first.income, 3000);
      expect(summaries.first.expense, 200);
      expect(summaries.last.expense, 1000);
      expect(summaries.last.balance, -1000);
    });
  });
}
