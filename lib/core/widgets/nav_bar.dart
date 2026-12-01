import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

typedef NavItem = ({IconData icon, String label});

class AppNavBar extends StatelessWidget {
  const AppNavBar(
      {super.key,
      required this.items,
      required this.index,
      required this.onTap});

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.porcelain,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == index,
                      button: true,
                      child: InkWell(
                        onTap: () => onTap(i),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              width: i == index ? 60 : 40,
                              height: 32,
                              decoration: BoxDecoration(
                                color: i == index
                                    ? AppColors.celadon
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Icon(items[i].icon,
                                  size: 22,
                                  color: i == index
                                      ? Colors.white
                                      : AppColors.muted),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              items[i].label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: i == index
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: i == index
                                    ? AppColors.celadonDeep
                                    : AppColors.muted,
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
