import 'package:financial_tracker/common/errors/errors_classes.dart';
import 'package:financial_tracker/common/patterns/result.dart';
import 'package:financial_tracker/data/repositories/transaction_repository_contract.dart';
import 'package:financial_tracker/domain/entity/transaction_entity.dart';

/// Repositório em memória e determinístico para testes — sem falhas aleatórias.
class InMemoryTransactionRepository implements TransactionRepositoryContract {
  InMemoryTransactionRepository([List<TransactionEntity>? seed])
    : _items = [...?seed];

  final List<TransactionEntity> _items;

  List<TransactionEntity> get items => List.unmodifiable(_items);

  @override
  Future<Result<List<TransactionEntity>, Failure>> getAllTransacions() async {
    return Success(List.of(_items));
  }

  @override
  Future<Result<TransactionEntity, Failure>> getTransacion(String id) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return Error(RecordNotFound());
    return Success(_items[index]);
  }

  @override
  Future<Result<List<TransactionEntity>, Failure>> getTransacionsByTipe(
    TransactionType type,
  ) async {
    return Success(_items.where((e) => e.type == type).toList());
  }

  @override
  Future<Result<List<TransactionEntity>, Failure>> getTransacionsByDate(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return Success(
      _items
          .where((e) => e.date.isAfter(startDate) && e.date.isBefore(endDate))
          .toList(),
    );
  }

  @override
  Future<Result<void, Failure>> saveTransacion(
    TransactionEntity transaction,
  ) async {
    _items.add(transaction);
    return Success(null);
  }

  @override
  Future<Result<void, Failure>> updateTransacion(
    TransactionEntity transaction,
  ) async {
    final index = _items.indexWhere((e) => e.id == transaction.id);
    if (index == -1) return Error(RecordNotFound());
    _items[index] = transaction;
    return Success(null);
  }

  @override
  Future<Result<void, Failure>> deleteTransacion(String id) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return Error(RecordNotFound());
    _items.removeAt(index);
    return Success(null);
  }
}
