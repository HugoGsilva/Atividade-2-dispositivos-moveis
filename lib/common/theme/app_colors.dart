import 'package:flutter/material.dart';

/// Identidade visual "Aurora" — substitui a antiga paleta azul/vermelho (França).
///
/// Marca em violeta, com cores semânticas dedicadas para receita (esmeralda) e
/// despesa (rosa). As cores semânticas NÃO vêm do `ColorScheme` — use estas
/// constantes diretamente nos widgets que representam entrada/saída de dinheiro.
class AppColors {
  AppColors._();

  // Marca / acento principal
  static const Color brand = Color(0xFF6C5CE7); // violeta
  static const Color brandDeep = Color(0xFF4B3FC4); // violeta profundo (gradiente)
  static const Color brandSoft = Color(0xFF8E7CFF); // violeta claro

  // Cores semânticas
  static const Color income = Color(0xFF10B981); // esmeralda
  static const Color expense = Color(0xFFF43F5E); // rosa/coral

  // Fundos
  static const Color lightBackground = Color(0xFFF4F5FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF0E1014);
  static const Color darkSurface = Color(0xFF191C24);

  /// Cor semântica para um fluxo positivo/negativo.
  static Color flow({required bool positive}) => positive ? income : expense;

  /// Gradiente da marca usado no hero/cabeçalho.
  static const List<Color> brandGradient = [brand, brandDeep];
}
