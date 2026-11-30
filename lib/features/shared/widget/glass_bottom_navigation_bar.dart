import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fixhome/common/constants/app_color.dart';
import 'package:flutter/material.dart';

class GlassNavigationItem {
  final IconData icon;
  final String label;

  const GlassNavigationItem({required this.icon, required this.label});
}

class GlassBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<GlassNavigationItem> items;

  const GlassBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  }) : assert(items.length > 0),
       assert(currentIndex >= 0 && currentIndex < items.length);

  static const _radius = BorderRadius.all(Radius.circular(40));

  @override
  Widget build(BuildContext context) {
    final animationDuration = MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 380);

    // Dùng Material transparent để loại bỏ hoàn toàn nền trắng mặc định bao quanh
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              borderRadius: _radius,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.32),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: _radius,
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primaryDark.withValues(alpha: 0.94),
                        const Color(0xFF0F2557).withValues(alpha: 0.92),
                      ],
                    ),
                    borderRadius: _radius,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                      width: 1,
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final slotWidth = constraints.maxWidth / items.length;
                      final spotlightWidth = slotWidth * 1.5;
                      // Bỏ .clamp(...) để tâm spotlight luôn trùng khớp 100% với tâm của tab đầu và tab cuối
                      final left =
                          slotWidth * currentIndex +
                          (slotWidth - spotlightWidth) / 2;

                      return Stack(
                        clipBehavior: Clip
                            .none, // Cho phép quầng sáng tràn nhẹ ra 2 biên trước khi bị ClipRRect cắt bo góc
                        children: [
                          AnimatedPositioned(
                            duration: animationDuration,
                            curve: Curves.easeOutCubic,
                            left: left,
                            top: 0,
                            bottom: 0,
                            width: spotlightWidth,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    center: Alignment.center,
                                    radius: 0.85,
                                    colors: [
                                      const Color(
                                        0xFF93C5FD,
                                      ).withValues(alpha: 0.75),
                                      const Color(
                                        0xFF3B82F6,
                                      ).withValues(alpha: 0.45),
                                      AppColors.primaryLight.withValues(
                                        alpha: 0.15,
                                      ),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.38, 0.72, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Vạch sáng trên đỉnh (đã khớp sẵn với tâm tab)
                          AnimatedPositioned(
                            duration: animationDuration,
                            curve: Curves.easeOutCubic,
                            left: slotWidth * currentIndex + (slotWidth * 0.32),
                            top: 0,
                            width: slotWidth * 0.36,
                            height: 3,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFBFDBFE),
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(4),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF60A5FA,
                                      ).withValues(alpha: 0.9),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              for (var index = 0; index < items.length; index++)
                                Expanded(
                                  child: _GlassNavigationButton(
                                    item: items[index],
                                    selected: index == currentIndex,
                                    animationDuration: animationDuration,
                                    onTap: () => onTap(index),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassNavigationButton extends StatelessWidget {
  final GlassNavigationItem item;
  final bool selected;
  final Duration animationDuration;
  final VoidCallback onTap;

  const _GlassNavigationButton({
    required this.item,
    required this.selected,
    required this.animationDuration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      onTap: onTap,
      child: InkWell(
        excludeFromSemantics: true,
        onTap: onTap,
        splashColor: const Color(0xFF60A5FA).withValues(alpha: 0.25),
        highlightColor: Colors.transparent,
        child: SizedBox.expand(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  item.icon,
                  size: 22,
                  color: selected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.6),
                  shadows: selected
                      ? [
                          const Shadow(
                            color: Color(0xFF93C5FD),
                            blurRadius: 14,
                          ),
                          Shadow(
                            color: Colors.white.withValues(alpha: 0.8),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
                AnimatedSize(
                  duration: animationDuration,
                  curve: Curves.easeOutCubic,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.15,
                            ),
                          ),
                        )
                      : const SizedBox(height: 0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
