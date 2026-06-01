import 'dart:convert';

import 'package:uuid/uuid.dart';

enum TransactionType { income, expense }

extension TransactionTypeExtension on TransactionType {
  String get nameSingular {
    switch (this) {
      case TransactionType.income:
        return 'Receita';
      case TransactionType.expense:
        return 'Despesa';
    }
  }

  String get namePlural {
    switch (this) {
      case TransactionType.income:
        return 'Receitas';
      case TransactionType.expense:
        return 'Despesas';
    }
  }
}

/// Categorias possíveis de uma transação. O rótulo fica no domínio (apenas
/// texto); o ícone/cor associados ficam na camada de UI.
enum TransactionCategory {
  salario,
  investimentos,
  alimentacao,
  transporte,
  moradia,
  lazer,
  saude,
  educacao,
  outros,
}

extension TransactionCategoryExtension on TransactionCategory {
  String get label {
    switch (this) {
      case TransactionCategory.salario:
        return 'Salário';
      case TransactionCategory.investimentos:
        return 'Investimentos';
      case TransactionCategory.alimentacao:
        return 'Alimentação';
      case TransactionCategory.transporte:
        return 'Transporte';
      case TransactionCategory.moradia:
        return 'Moradia';
      case TransactionCategory.lazer:
        return 'Lazer';
      case TransactionCategory.saude:
        return 'Saúde';
      case TransactionCategory.educacao:
        return 'Educação';
      case TransactionCategory.outros:
        return 'Outros';
    }
  }

  static TransactionCategory fromName(String? name) {
    return TransactionCategory.values.firstWhere(
      (e) => e.name == name,
      orElse: () => TransactionCategory.outros,
    );
  }
}

class TransactionEntity {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final TransactionCategory category;

  // Instância estática do Uuid para usar generate()
  static final Uuid _uuid = Uuid();

  TransactionEntity({
    String? id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    this.category = TransactionCategory.outros,
  }) : id = id ?? _uuid.v4();

  TransactionEntity copyWith({
    String? id,
    String? title,
    double? amount,
    DateTime? date,
    TransactionType? type,
    TransactionCategory? category,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      type: type ?? this.type,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toUtc().toIso8601String(),
      'type': type.name,
      'category': category.name,
    };
  }

  String toJson() => jsonEncode(toMap());

  factory TransactionEntity.fromMap(Map<String, dynamic> map) {
    return TransactionEntity(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      date: DateTime.parse(map['date']).toLocal(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => TransactionType.expense,
      ),
      category: TransactionCategoryExtension.fromName(map['category']),
    );
  }

  factory TransactionEntity.sampleExpense() {
    return TransactionEntity(
      title: 'Almoço',
      amount: 30.0,
      date: DateTime.now(),
      type: TransactionType.expense,
      category: TransactionCategory.alimentacao,
    );
  }

  factory TransactionEntity.sampleIncome() {
    return TransactionEntity(
      title: 'Salário',
      amount: 2500.0,
      date: DateTime.now(),
      type: TransactionType.income,
      category: TransactionCategory.salario,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is TransactionEntity &&
        other.id == id &&
        other.title == title &&
        other.amount == amount &&
        other.date == date &&
        other.type == type &&
        other.category == category;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        amount.hashCode ^
        date.hashCode ^
        type.hashCode ^
        category.hashCode;
  }
}
