import 'package:financial_tracker/common/errors/errors_classes.dart';
import 'package:financial_tracker/common/patterns/command.dart';
import 'package:financial_tracker/common/theme/app_colors.dart';
import 'package:financial_tracker/domain/entity/transaction_entity.dart';
import 'package:flutter/material.dart';

import 'transaction_form.dart';

/// Bottom sheet para adicionar transações de receita ou despesa
class TransactionSheet extends StatelessWidget {
  /// Tipo da transação (receita ou despesa)
  final TransactionType type;

  /// Comando que deve ser observado o estado de execução
  /// e o resultado da execução
  final Command1<void, Failure, TransactionEntity> submitCommand;

  /// Transação a editar. `null` = criação de nova transação.
  final TransactionEntity? initial;

  /// Função callback quando a transação é submetida
  // final Function(TransactionEntity newTransaction) onSubmit;

  const TransactionSheet({
    super.key,
    required this.type,
    // required this.onSubmit,
    required this.submitCommand,
    this.initial,
  });

  bool get isEditing => initial != null;

  /// Método auxiliar para exibir o bottom sheet como um modal
  static Future<void> show({
    required BuildContext context,
    required TransactionType type,
    // required Function(TransactionEntity newTransaction) onSubmit,
    required Command1<void, Failure, TransactionEntity> submitCommand,
    TransactionEntity? initial,
  }) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite expandir até o topo
      backgroundColor: Colors.transparent,
      builder:
          (context) => TransactionSheet(
            type: type,
            // onSubmit: onSubmit,
            submitCommand: submitCommand,
            initial: initial,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isIncome = type == TransactionType.income;
    final color = isIncome ? AppColors.income : AppColors.expense;
    final formTitle = type.nameSingular; // Retorna 'Receita' ou 'Despesa'

    // Altura máxima do bottom sheet (90% da tela); o conteúdo se ajusta.
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Alça de arraste
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Cabeçalho: badge do ícone + título/subtítulo + fechar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    isIncome ? Icons.south_west : Icons.north_east,
                    color: color,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditing ? 'Editar $formTitle' : 'Nova $formTitle',
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        isEditing
                            ? 'Atualize os dados abaixo'
                            : 'Preencha os dados abaixo',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  tooltip: 'Fechar',
                ),
              ],
            ),
          ),

          // Formulário para inserir a transação
          Flexible(
            child: SingleChildScrollView(
              child: TransactionForm(
                type: type,
                color: color,
                submitCommand: submitCommand,
                initial: initial,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
