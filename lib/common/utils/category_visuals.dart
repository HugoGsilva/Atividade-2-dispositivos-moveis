import 'package:flutter/material.dart';

import '../../domain/entity/transaction_entity.dart';

/// Mapeia cada [TransactionCategory] ao seu ícone na camada de UI, mantendo o
/// domínio livre de dependências do Flutter.
extension TransactionCategoryVisuals on TransactionCategory {
  IconData get icon {
    switch (this) {
      case TransactionCategory.salario:
        return Icons.payments;
      case TransactionCategory.investimentos:
        return Icons.trending_up;
      case TransactionCategory.alimentacao:
        return Icons.restaurant;
      case TransactionCategory.transporte:
        return Icons.directions_car;
      case TransactionCategory.moradia:
        return Icons.home;
      case TransactionCategory.lazer:
        return Icons.sports_esports;
      case TransactionCategory.saude:
        return Icons.health_and_safety;
      case TransactionCategory.educacao:
        return Icons.school;
      case TransactionCategory.outros:
        return Icons.category;
    }
  }
}
