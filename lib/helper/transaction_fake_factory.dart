import 'dart:math';

import 'package:faker_dart/faker_dart.dart';
import '../domain/entity/transaction_entity.dart';

abstract class TransactionFakeFactory {
  static TransactionEntity factory() {
    final faker = Faker.instance;
    faker.setLocale(FakerLocaleType.pt_PT);

    final type =
        (faker.datatype.boolean())
            ? TransactionType.income
            : TransactionType.expense;

    var instance = TransactionEntity(
      title: faker.commerce.productName(),
      type: type,
      category: _randomCategory(type),
      date: faker.date.between(
        DateTime.now().subtract(Duration(days: 30)),
        DateTime.now(),
      ),
      amount: faker.datatype.float(
        min: 100.0,
        // min: 1.0 * math.pow(10.0, faker.datatype.number(min: 1, max: 3)),
        max: 2000.0,
        precision: 2,
      ),
    );
    return instance;
  }

  // Sorteia uma categoria plausível para o tipo informado.
  static TransactionCategory _randomCategory(TransactionType type) {
    final options =
        type == TransactionType.income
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
    return options[Random().nextInt(options.length)];
  }
}
