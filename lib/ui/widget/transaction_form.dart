import 'package:financial_tracker/common/errors/errors_classes.dart';
import 'package:financial_tracker/common/patterns/command.dart';
import 'package:financial_tracker/common/utils/category_visuals.dart';
import 'package:financial_tracker/domain/entity/transaction_entity.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:signals_flutter/signals_flutter.dart';

/// Categorias oferecidas para cada tipo de transação.
List<TransactionCategory> categoriesForType(TransactionType type) {
  return type == TransactionType.income
      ? const [
        TransactionCategory.salario,
        TransactionCategory.investimentos,
        TransactionCategory.outros,
      ]
      : const [
        TransactionCategory.alimentacao,
        TransactionCategory.transporte,
        TransactionCategory.moradia,
        TransactionCategory.lazer,
        TransactionCategory.saude,
        TransactionCategory.educacao,
        TransactionCategory.outros,
      ];
}

/// Um widget reutilizável de formulário para adicionar transações de receita ou despesa
class TransactionForm extends StatefulWidget {
  /// Comando que deve ser observado o estado de execução
  /// e o resultado da execução
  final Command1<void, Failure, TransactionEntity> submitCommand;

  /// Função de callback quando o formulário é enviado
  //final Function(TransactionEntity newTransaction) onSubmit;

  /// Tipo de transação (receita ou despesa)
  final TransactionType type;

  /// Cor do tema para o formulário
  final Color color;

  /// Transação a ser editada. Quando `null`, o formulário cria uma nova
  /// transação; quando informada, o formulário entra em modo de edição,
  /// preservando o id e o tipo originais.
  final TransactionEntity? initial;

  const TransactionForm({
    super.key,
    //required this.onSubmit,
    required this.type,
    required this.color,
    required this.submitCommand,
    this.initial,
  });

  bool get isEditing => initial != null;

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late DateTime _selectedDate;
  late TransactionCategory _selectedCategory;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _titleController = TextEditingController(text: initial?.title ?? '');
    _amountController = TextEditingController(
      text: initial != null ? initial.amount.toString() : '',
    );
    _selectedDate = initial?.date ?? DateTime.now();
    _selectedCategory =
        initial?.category ?? categoriesForType(widget.type).first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  /// Exibe o seletor de datas e atualiza a data selecionada
  void _presentDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  /// Envia o formulário se a validação for bem-sucedida
  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final enteredTitle = _titleController.text;
      final enteredAmount = double.parse(_amountController.text);

      // Em edição preserva id/tipo originais via copyWith; em criação gera nova.
      final newTransaction =
          widget.initial?.copyWith(
            title: enteredTitle,
            amount: enteredAmount,
            date: _selectedDate,
            category: _selectedCategory,
          ) ??
          TransactionEntity(
            title: enteredTitle,
            amount: enteredAmount,
            date: _selectedDate,
            type: widget.type,
            category: _selectedCategory,
          );

      //widget.onSubmit(newTransaction);
      await widget.submitCommand.execute(newTransaction);

      if (!mounted) return; // evita usar o context após dispose

      if (widget.submitCommand.resultSignal.value?.isFailure ?? false) {
        // Se o comando falhar, exibe uma mensagem de erro
        final verbo = widget.isEditing ? 'atualizar' : 'adicionar';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erro ao $verbo ${widget.type.nameSingular}: ${widget.submitCommand.resultSignal.value?.failureValueOrNull ?? 'Erro desconhecido'}',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
        return;
      }

      // Limpa os campos do formulário
      _titleController.clear();
      _amountController.clear();
      setState(() {
        _selectedDate = DateTime.now();
      });

      // Mostra uma mensagem de sucesso
      final sucesso =
          widget.isEditing
              ? 'Atualizada com Sucesso!'
              : 'Adicionada com Sucesso!';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.type.nameSingular} $sucesso'),
          backgroundColor: widget.color,
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Valor em destaque
            _label(context, 'Valor'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _amountController,
              autofocus: !widget.isEditing,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: widget.color,
              ),
              decoration: const InputDecoration(
                prefixText: 'R\$ ',
                hintText: '0,00',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Informe um valor';
                }
                if (double.tryParse(value) == null) {
                  return 'Digite um número válido';
                }
                if (double.parse(value) <= 0) {
                  return 'O valor deve ser maior que zero';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),

            // Descrição
            _label(context, 'Descrição'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Ex.: Mercado, Salário...',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Informe uma descrição';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Categoria como chips selecionáveis
            _label(context, 'Categoria'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  categoriesForType(widget.type).map((category) {
                    final isSelected = category == _selectedCategory;
                    return ChoiceChip(
                      avatar: Icon(
                        category.icon,
                        size: 18,
                        color: isSelected ? Colors.white : widget.color,
                      ),
                      label: Text(category.label),
                      selected: isSelected,
                      selectedColor: widget.color,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : null,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                      },
                    );
                  }).toList(),
            ),
            const SizedBox(height: 20),

            // Data como card tocável
            _label(context, 'Data'),
            const SizedBox(height: 8),
            InkWell(
              onTap: _presentDatePicker,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, size: 20, color: widget.color),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        DateFormat(
                          "d 'de' MMMM 'de' y",
                          'pt_BR',
                        ).format(_selectedDate),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Botão de envio do formulário
            Watch((context) {
              final isRunning = widget.submitCommand.runningSignal.value;

              return SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: isRunning ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.color,
                    disabledBackgroundColor: widget.color.withValues(
                      alpha: 0.6,
                    ),
                  ),
                  icon:
                      isRunning
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                          : Icon(
                            widget.isEditing ? Icons.check : Icons.add,
                            color: Colors.white,
                          ),
                  label: Text(
                    widget.isEditing
                        ? 'Salvar Alterações'
                        : 'Adicionar ${widget.type.nameSingular}',
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: Theme.of(context).colorScheme.outline,
        letterSpacing: 0.8,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
