import '../../common/config/dependencies.dart';
import '../../common/theme/app_colors.dart';
import '../../common/utils/category_visuals.dart';
import '../../domain/entity/transaction_entity.dart';
import 'package:financial_tracker/ui/controller/home_page_controller.dart';
import 'package:financial_tracker/ui/controller/theme_controller.dart';
import 'package:financial_tracker/ui/widget/balance_header.dart';
import 'package:financial_tracker/ui/widget/date_filter_transactions.dart';
import 'package:financial_tracker/ui/widget/insights_section.dart';
import 'package:financial_tracker/ui/widget/transaction_sheet.dart';
import 'package:financial_tracker/ui/widget/transactions_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:signals_flutter/signals_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late HomePageController viewModelController;
  late ThemeController themeController;
  bool _isDateFilterVisible = false;

  @override
  void initState() {
    viewModelController = injector.get<HomePageController>();
    themeController = injector.get<ThemeController>();
    viewModelController.load.execute();
    super.initState();
  }

  void _toggleDateFilter() {
    setState(() => _isDateFilterVisible = !_isDateFilterVisible);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddChooser,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho hero com saldo
            Watch((context) {
              return BalanceHeader(
                totalIncome: viewModelController.totalIncome.value,
                totalExpense: viewModelController.totalExpense.value,
                isDark: themeController.isDark(
                  MediaQuery.platformBrightnessOf(context),
                ),
                onToggleTheme:
                    () => themeController.toggle(
                      MediaQuery.platformBrightnessOf(context),
                    ),
              );
            }).animate().fadeIn(duration: 400.ms).slideY(begin: -0.05, end: 0),

            const SizedBox(height: 20),
            _buildSearchBar(context),
            _buildDateFilter(),

            const SizedBox(height: 20),
            _sectionTitle(context, 'Análise', Icons.insights),
            const SizedBox(height: 12),
            Watch((context) {
              return InsightsSection(
                totalIncome: viewModelController.totalIncome.value,
                totalExpense: viewModelController.totalExpense.value,
                monthlySummaries: viewModelController.monthlySummaries.value,
              );
            }).animate().fadeIn(duration: 400.ms, delay: 100.ms),

            const SizedBox(height: 24),
            _sectionTitle(context, 'Transações', Icons.receipt_long),
            const SizedBox(height: 4),
            Watch((context) {
              return TransactionsList(
                incomeTransactions: viewModelController.incomes.value,
                expenseTransactions: viewModelController.expenses.value,
                onDelete:
                    (id) => viewModelController.deleteTransaction.execute(id),
                onEdit: (transaction) => _showEditSheet(context, transaction),
                undoDelete: viewModelController.undoDelectedTransaction,
                scaffoldContext: context,
              );
            }).animate().fadeIn(duration: 400.ms, delay: 150.ms),

            const SizedBox(height: 96),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: viewModelController.setSearchQuery,
                  decoration: const InputDecoration(
                    hintText: 'Buscar por descrição ou categoria',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: _toggleDateFilter,
                tooltip: 'Filtrar por período',
                icon: Icon(
                  _isDateFilterVisible ? Icons.event_busy : Icons.date_range,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: Watch((context) {
              final selected = viewModelController.categoryFilter.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('Todas'),
                      selected: selected == null,
                      onSelected:
                          (_) => viewModelController.setCategoryFilter(null),
                    ),
                  ),
                  ...TransactionCategory.values.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: Icon(category.icon, size: 18),
                        label: Text(category.label),
                        selected: selected == category,
                        onSelected:
                            (isSelected) =>
                                viewModelController.setCategoryFilter(
                                  isSelected ? category : null,
                                ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilter() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      child:
          _isDateFilterVisible
              ? DateFilterTransactions(
                filtro: (
                  type: viewModelController.filterType,
                  startDate: viewModelController.startDate,
                  endDate: viewModelController.endDate,
                ),
                onFilterChanged: (startDate, endDate) {
                  viewModelController.searchTransactionsByDate.execute(
                    startDate!,
                    endDate!,
                  );
                },
                onUpdateFilter: (type, startDate, endDate) {
                  viewModelController.setFiltersParams(
                    type,
                    startDate,
                    endDate,
                  );
                },
                onAllTransactionsFiltered: () {
                  viewModelController.load.execute();
                },
                onTapHideFilter: _toggleDateFilter,
              )
              : const SizedBox.shrink(),
    );
  }

  /// Abre um seletor para escolher o tipo da nova transação.
  void _showAddChooser() {
    final colorScheme = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.income.withValues(alpha: 0.15),
                  child: const Icon(Icons.south_west, color: AppColors.income),
                ),
                title: const Text('Nova receita'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showAddSheet(TransactionType.income);
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.expense.withValues(alpha: 0.15),
                  child: const Icon(Icons.north_east, color: AppColors.expense),
                ),
                title: const Text('Nova despesa'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showAddSheet(TransactionType.expense);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _showAddSheet(TransactionType type) {
    TransactionSheet.show(
      context: context,
      type: type,
      submitCommand: viewModelController.saveTransaction,
    );
  }

  /// Abre o sheet em modo edição para a transação informada.
  void _showEditSheet(BuildContext context, TransactionEntity transaction) {
    TransactionSheet.show(
      context: context,
      type: transaction.type,
      submitCommand: viewModelController.updateTransaction,
      initial: transaction,
    );
  }
}
