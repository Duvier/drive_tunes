import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';

/// Elemento de [DSBottomNav].
class DSBottomNavItem {
  const DSBottomNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Barra de navegación inferior (etiquetas de 11px, activo en glow).
class DSBottomNav extends StatelessWidget {
  const DSBottomNav({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final List<DSBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: DSColors.surface,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == currentIndex,
                    label: items[i].label,
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => onTap(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            items[i].icon,
                            size: 24,
                            color: i == currentIndex
                                ? DSColors.glow
                                : DSColors.textMuted,
                            shadows: i == currentIndex
                                ? const [
                                    Shadow(
                                      color: Color(0x99A855F7),
                                      blurRadius: 12,
                                    ),
                                  ]
                                : null,
                          ),
                          const SizedBox(height: DSSpacing.xxs),
                          Text(
                            items[i].label,
                            style: DSTypography.nav.copyWith(
                              color: i == currentIndex
                                  ? DSColors.glow
                                  : DSColors.textMuted,
                            ),
                          ),
                        ],
                      ),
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
