import 'package:flutter/material.dart';
import 'package:signals_flutter/signals_flutter.dart';

/// Controla o modo de tema (claro/escuro/sistema) de forma reativa.
class ThemeController {
  final Signal<ThemeMode> _themeMode = Signal(ThemeMode.system);

  ReadonlySignal<ThemeMode> get themeMode => _themeMode;

  /// Indica se o tema escuro está ativo considerando o brilho da plataforma.
  bool isDark(Brightness platformBrightness) {
    switch (_themeMode.value) {
      case ThemeMode.dark:
        return true;
      case ThemeMode.light:
        return false;
      case ThemeMode.system:
        return platformBrightness == Brightness.dark;
    }
  }

  /// Alterna entre claro e escuro a partir do estado atual da plataforma.
  void toggle(Brightness platformBrightness) {
    _themeMode.value =
        isDark(platformBrightness) ? ThemeMode.light : ThemeMode.dark;
  }

  void setMode(ThemeMode mode) => _themeMode.value = mode;
}
