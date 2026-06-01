import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../common/errors/errors_classes.dart';
import '../../common/patterns/command.dart';
import '../../common/theme/app_colors.dart';
import '../../common/utils/category_visuals.dart';
import '../../common/utils/formatter.dart';
import '../../domain/entity/transaction_entity.dart';

/// Seção de transações redesenhada: um seletor segmentado (Receitas/Despesas)
/// e uma lista de linhas customizadas (sem ListTile), com swipe para excluir,
/// desfazer e toque para editar. Substitui o antigo TransactionCardSheets.
class TransactionsList extends StatefulWidget {
  final List<TransactionEntity> incomeTransactions;
  final List<TransactionEntity> expenseTransactions;
  final Function(String id) onDelete;
  final Function(TransactionEntity transaction) onEdit;
  final Command1<void, Failure, TransactionEntity> undoDelete;
  final BuildContext scaffoldContext;

  const TransactionsList({
    super.key,
    required this.incomeTransactions,
    required this.expenseTransactions,
    required this.onDelete,
    required this.onEdit,
    required this.undoDelete,
    required this.scaffoldContext,
  });

  @override
  State<TransactionsList> createState() => _TransactionsListState();
}

class _TransactionsListState extends State<TransactionsList> {
  TransactionType _selected = TransactionType.expense;

  @override
  Widget build(BuildContext context) {
    final isIncome = _selected == TransactionType.income;
    final transactions =
        isIncome ? widget.incomeTransactions : widget.expenseTransactions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: _SegmentedToggle(
            selected: _selected,
            onChanged: (t) => setState(() => _selected = t),
          ),
        ),
        if (transactions.isEmpty)
          _buildEmptyState(context, isIncome)
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: transactions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              return _TransactionTile(
                    transaction: transaction,
                    isIncome: isIncome,
                    onTap: () => widget.onEdit(transaction),
                    onDismissed: () => _handleDismiss(transaction),
                  )
                  .animate()
                  .fadeIn(duration: 300.ms, delay: (40 * index).ms)
                  .slideX(begin: 0.08, end: 0);
            },
          ),
      ],
    );
  }

  Future<void> _handleDismiss(TransactionEntity transaction) async {
    final undoTransaction = transaction.copyWith();
    await widget.onDelete(transaction.id);

    final messenger = ScaffoldMessenger.of(widget.scaffoldContext);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${transaction.title} excluída'),
        action: SnackBarAction(
          label: 'DESFAZER',
          onPressed: () async {
            await widget.undoDelete.execute(undoTransaction);
            final ok = widget.undoDelete.resultSignal.value?.isSuccess ?? false;
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  ok
                      ? '${transaction.title} restaurada'
                      : '${widget.undoDelete.resultSignal.value?.failureValueOrNull ?? 'Erro desconhecido'}',
                ),
                backgroundColor: ok ? Colors.green : Colors.red,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isIncome) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.5,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isIncome ? Icons.savings_outlined : Icons.shopping_bag_outlined,
              size: 40,
              color: theme.colorScheme.outline,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isIncome
                ? 'Nenhuma receita registrada'
                : 'Nenhuma despesa registrada',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Use o botão + para adicionar',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

/// Seletor segmentado custom (duas pílulas) para alternar entre receitas e
/// despesas.
class _SegmentedToggle extends StatelessWidget {
  final TransactionType selected;
  final ValueChanged<TransactionType> onChanged;

  const _SegmentedToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _segment(
            context,
            TransactionType.expense,
            'Despesas',
            Icons.arrow_outward,
            AppColors.expense,
          ),
          _segment(
            context,
            TransactionType.income,
            'Receitas',
            Icons.arrow_downward,
            AppColors.income,
          ),
        ],
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    TransactionType type,
    String label,
    IconData icon,
    Color activeColor,
  ) {
    final isActive = selected == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive ? Colors.white : Theme.of(context).hintColor,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isActive ? Colors.white : Theme.of(context).hintColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Linha de transação redesenhada.
class _TransactionTile extends StatelessWidget {
  final TransactionEntity transaction;
  final bool isIncome;
  final VoidCallback onTap;
  final Future<void> Function() onDismissed;

  const _TransactionTile({
    required this.transaction,
    required this.isIncome,
    required this.onTap,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = isIncome ? AppColors.income : AppColors.expense;
    final sign = isIncome ? '+' : '-';

    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: theme.brightness == Brightness.dark ? 0.25 : 0.05,
              ),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(transaction.category.icon, color: accent),
                  ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${transaction.category.label} • ${Formatter.formatCompactDate(transaction.date)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '$sign ${Formatter.formatCurrency(transaction.amount)}',
                      maxLines: 1,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
