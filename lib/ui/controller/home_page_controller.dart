import 'package:financial_tracker/common/types/date_filter_type.dart';
import 'package:financial_tracker/domain/usecase/use_case_facade.dart';
import 'package:flutter/foundation.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../common/errors/errors_classes.dart';
import '../../common/patterns/command.dart';
import '../../common/patterns/result.dart';
import '../../domain/entity/transaction_entity.dart';

/// Resumo financeiro de um mês — usado pelo gráfico de barras mensal.
class MonthlySummary {
  final DateTime month;
  final double income;
  final double expense;

  const MonthlySummary({
    required this.month,
    this.income = 0,
    this.expense = 0,
  });

  double get balance => income - expense;

  MonthlySummary addIncome(double value) =>
      MonthlySummary(month: month, income: income + value, expense: expense);

  MonthlySummary addExpense(double value) =>
      MonthlySummary(month: month, income: income, expense: expense + value);
}

class HomePageController {
  // HomePageController({required TransactionRepositoryContract repo})
  // : _repo = repo {
  HomePageController({
    required TransactionFacadeUseCases transactionsUseCases,
    // required GetAllTransactionsUseCaseImpl getAllTransactions,
    // required GetTransactionUseCaseImpl getTransaction,
  }) : _transactionsUseCases = transactionsUseCases {
    //  _getAllTransactions = getAllTransactions,
    //  _getTransaction = getTransaction,
    load = Command0(_loadTransactions);
    searchTransactionsByDate = Command2(_searchTransactionsByDate);
    saveTransaction = Command1(_saveTransaction);
    updateTransaction = Command1(_updateTransaction);
    undoDelectedTransaction = Command1(_undoDelectedTransaction);
    deleteTransaction = Command1(_deleteTransaction);
    //loadSample = Command0<void, void>(_resetToSample);
    incomes = Computed(
      () =>
          _transactions.value
              .where((e) => e.type == TransactionType.income)
              .where(_matchesCategory)
              .where(_matchesSearch)
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date)),
    );

    expenses = Computed(
      () =>
          _transactions.value
              .where((e) => e.type == TransactionType.expense)
              .where(_matchesCategory)
              .where(_matchesSearch)
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date)),
    );

    totalIncome = Computed(
      () => _transactions.value
          .where((t) => t.type == TransactionType.income)
          .fold(0.0, (sum, t) => sum + t.amount),
    );

    totalExpense = Computed(
      () => _transactions.value
          .where((t) => t.type == TransactionType.expense)
          .fold(0.0, (sum, t) => sum + t.amount),
    );

    balance = Computed(() => totalIncome.value - totalExpense.value);

    monthlySummaries = Computed(
      () => _buildMonthlySummaries(_transactions.value),
    );
  }

  //final TransactionRepositoryContract _repo;
  final TransactionFacadeUseCases _transactionsUseCases;
  // final GetAllTransactionsUseCaseImpl _getAllTransactions;
  // final GetTransactionUseCaseImpl _getTransaction;

  // commands
  late final Command0<List<TransactionEntity>, Failure> load;
  late final Command1<void, Failure, TransactionEntity> saveTransaction;
  late final Command1<void, Failure, TransactionEntity> updateTransaction;
  late final Command1<void, Failure, TransactionEntity> undoDelectedTransaction;
  late final Command1<void, Failure, String> deleteTransaction;
  late final Command2<List<TransactionEntity>, Failure, DateTime, DateTime>
  searchTransactionsByDate;
  //late final Command0<void, void> loadSample;

  // signals
  final Signal<List<TransactionEntity>> _transactions = Signal([]);
  final Signal<bool> _isFilterVisible = Signal(false);

  // Filtro de categoria (null = todas as categorias)
  final Signal<TransactionCategory?> _categoryFilter = Signal(null);
  ReadonlySignal<TransactionCategory?> get categoryFilter => _categoryFilter;

  void setCategoryFilter(TransactionCategory? category) {
    _categoryFilter.value = category;
  }

  bool _matchesCategory(TransactionEntity t) {
    final filter = _categoryFilter.value;
    return filter == null || t.category == filter;
  }

  // Busca textual por título ou rótulo de categoria (case-insensitive)
  final Signal<String> _searchQuery = Signal('');
  ReadonlySignal<String> get searchQuery => _searchQuery;

  void setSearchQuery(String query) {
    _searchQuery.value = query;
  }

  bool _matchesSearch(TransactionEntity t) {
    final query = _searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return true;
    return t.title.toLowerCase().contains(query) ||
        t.category.label.toLowerCase().contains(query);
  }

  // no signal, apenas variáveis de controle da tela
  TransactionEntity? _lastDeleted;
  int? _lastDeletedIndex;

  DateFilterType _currentFilterType = DateFilterType.all;
  DateTime? _startDate;
  DateTime? _endDate;
  DateFilterType get filterType => _currentFilterType;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;

  // computed signals
  late final Computed<List<TransactionEntity>> incomes;
  late final Computed<List<TransactionEntity>> expenses;
  late final Computed<double> totalIncome;
  late final Computed<double> totalExpense;
  late final Computed<double> balance;
  late final Computed<List<MonthlySummary>> monthlySummaries;

  // Agrega as transações por mês (ano+mês), em ordem cronológica, limitando
  // aos 6 meses mais recentes para o gráfico de barras.
  List<MonthlySummary> _buildMonthlySummaries(
    List<TransactionEntity> transactions,
  ) {
    final Map<DateTime, MonthlySummary> byMonth = {};
    for (final t in transactions) {
      final key = DateTime(t.date.year, t.date.month);
      final current = byMonth[key] ?? MonthlySummary(month: key);
      byMonth[key] =
          t.type == TransactionType.income
              ? current.addIncome(t.amount)
              : current.addExpense(t.amount);
    }
    final ordered =
        byMonth.values.toList()..sort((a, b) => a.month.compareTo(b.month));
    return ordered.length > 6 ? ordered.sublist(ordered.length - 6) : ordered;
  }

  ReadonlySignal<List<TransactionEntity>> get transctions => _transactions;
  ReadonlySignal<bool> get isFilterVisible => _isFilterVisible;

  // ReadonlySignal<List<TransactionEntity>> get readonlyExpenses => expenses;

  // Carrega lista de transações do repositório
  Future<Result<List<TransactionEntity>, Failure>> _searchTransactionsByDate(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final result = await _transactionsUseCases.getByDate.call((
      startDate: startDate,
      endDate: endDate,
    ));
    // final result = await _getAllTransactions.call();
    // final result = await _repo.getAllTransacions();

    result.fold(
      onSuccess: (transactions) {
        _transactions.value = transactions;
      },
      onFailure: (_) {
        _transactions.value = [];
        debugPrint('sem transações carregadas na consulta por data');
      },
    );

    return result;
  }

  // Carrega lista de transações do repositório
  Future<Result<List<TransactionEntity>, Failure>> _loadTransactions() async {
    final result = await _transactionsUseCases.getAll.call(());
    // final result = await _getAllTransactions.call();
    // final result = await _repo.getAllTransacions();

    result.fold(
      onSuccess: (transactions) {
        _transactions.value = transactions;
      },
      onFailure: (_) => debugPrint('sem transações carregadas'),
    );

    return result;
  }

  // Salva nova transação e atualiza signal
  Future<Result<void, Failure>> _saveTransaction(
    TransactionEntity transaction,
  ) async {
    final result = await _transactionsUseCases.addTransaction.call((
      transaction: transaction,
    ));

    if (result.isSuccess) {
      _transactions.value = [..._transactions.value, transaction];
    }

    return result;
  }

  // Atualiza transação existente e substitui na lista pelo id
  Future<Result<void, Failure>> _updateTransaction(
    TransactionEntity transaction,
  ) async {
    final result = await _transactionsUseCases.updateTransaction.call((
      transaction: transaction,
    ));

    if (result.isSuccess) {
      _transactions.value =
          _transactions.value
              .map((e) => e.id == transaction.id ? transaction : e)
              .toList();
    }

    return result;
  }

  // Restaura transação excluída e atualiza signal
  Future<Result<void, Failure>> _undoDelectedTransaction(
    TransactionEntity transaction,
  ) async {
    final last = _lastDeleted;
    final index = _lastDeletedIndex;

    if (last != null && index != null && transaction == last) {
      final result = await _transactionsUseCases.addTransaction.call((
        transaction: last,
      ));

      if (result.isSuccess) {
        final list = [..._transactions.value];
        list.insert(index, last);
        _transactions.value = list;

        _lastDeleted = null;
        _lastDeletedIndex = null;
      }

      return result;
    }

    return Error(DefaultError('Nenhuma transação excluída para restaurar.'));
  }

  // exclui transação e atualiza signal
  Future<Result<void, Failure>> _deleteTransaction(String id) async {
    final result = await _transactionsUseCases.deleteById.call((id: id));

    result.fold(
      onSuccess: (_) {
        _lastDeletedIndex = _transactions.value.indexWhere(
          (e) => e.id == id,
        ); // armazena o índice do último deletado
        _lastDeleted =
            _transactions
                .value[_lastDeletedIndex!]; // armazena o último deletado

        _transactions.value =
            _transactions.value
                .where((e) => e.id != id)
                .toList(); // nova lista = nova referência
      },
      onFailure: (failure) => debugPrint('Erro ao excluir transação: $failure'),
    );

    return result;
  }

  /// Alterna a visibilidade do filtro de transações.
  void toggleFilterVisibility() {
    _isFilterVisible.value = !_isFilterVisible.value;
  }

  void setFiltersParams(
    DateFilterType type,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    _currentFilterType = type;
    _startDate = startDate;
    _endDate = endDate;
  }

  // Recarrega a lista com dados fictícios
  // Future<Result<void, void>> _resetToSample() async {
  //   transactions.value = TransactionEntity.sampleList();
  //   return const Success(null);
  // }
}
