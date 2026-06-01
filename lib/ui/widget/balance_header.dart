import 'package:flutter/material.dart';

import '../../common/theme/app_colors.dart';
import '../../common/utils/formatter.dart';

/// Cabeçalho "hero" do dashboard: saldo total em destaque sobre um gradiente,
/// com pills de receitas/despesas e o controle de tema. Substitui o antigo
/// SummaryCard.
class BalanceHeader extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;
  final bool isDark;
  final VoidCallback onToggleTheme;

  const BalanceHeader({
    super.key,
    required this.totalIncome,
    required this.totalExpense,
    required this.isDark,
    required this.onToggleTheme,
  });

  double get balance => totalIncome - totalExpense;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 380;
    final horizontalPad = isCompact ? 16.0 : 24.0;
    final balanceFontSize = isCompact ? 30.0 : 38.0;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.brandGradient,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(isCompact ? 28 : 36),
          bottomRight: Radius.circular(isCompact ? 28 : 36),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.brand.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Círculos decorativos translúcidos
          Positioned(
            top: -30,
            right: -20,
            child: _circle(120, Colors.white.withValues(alpha: 0.08)),
          ),
          Positioned(
            bottom: -40,
            left: -30,
            child: _circle(140, Colors.white.withValues(alpha: 0.06)),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                8,
                isCompact ? 8 : 12,
                isCompact ? 22 : 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Controle Financeiro',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onToggleTheme,
                        tooltip: isDark ? 'Tema claro' : 'Tema escuro',
                        icon: Icon(
                          isDark ? Icons.light_mode : Icons.dark_mode,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Saldo total',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      Formatter.formatCurrency(balance),
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: balanceFontSize,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  SizedBox(height: isCompact ? 16 : 20),
                  Row(
                    children: [
                      Expanded(
                        child: _balancePill(
                          icon: Icons.south_west,
                          label: 'Receitas',
                          value: totalIncome,
                          tint: AppColors.income,
                          isCompact: isCompact,
                        ),
                      ),
                      SizedBox(width: isCompact ? 8 : 12),
                      Expanded(
                        child: _balancePill(
                          icon: Icons.north_east,
                          label: 'Despesas',
                          value: totalExpense,
                          tint: AppColors.expense,
                          isCompact: isCompact,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _balancePill({
    required IconData icon,
    required String label,
    required double value,
    required Color tint,
    required bool isCompact,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 14,
        vertical: isCompact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(isCompact ? 14 : 18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isCompact ? 6 : 7),
            decoration: BoxDecoration(
              color: tint,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: tint.withValues(alpha: 0.5),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Icon(icon, size: 16, color: Colors.white),
          ),
          SizedBox(width: isCompact ? 8 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    Formatter.formatCurrency(value),
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
