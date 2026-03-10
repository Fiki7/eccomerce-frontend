// lib/presentation/widgets/common/skeleton_loader.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

// ════════════════════════════════════════════════════════════════════════════
// SHIMMER ANIMATION BASE
// ════════════════════════════════════════════════════════════════════════════
class Shimmer extends StatefulWidget {
  final Widget child;
  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat();
    _anim = Tween<double>(begin: -1.5, end: 2.5)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF2A2F42) : const Color(0xFFE8ECF0);
    final shine = isDark ? const Color(0xFF353B52) : const Color(0xFFF5F7FA);

    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [base, shine, base],
          stops: [
            (_anim.value - 0.5).clamp(0.0, 1.0),
            _anim.value.clamp(0.0, 1.0),
            (_anim.value + 0.5).clamp(0.0, 1.0),
          ],
        ).createShader(bounds),
        child: widget.child,
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SKELETON BOX (basic building block)
// ════════════════════════════════════════════════════════════════════════════
class SkeletonBox extends StatelessWidget {
  final double width, height;
  final double radius;
  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 6,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2F42) : const Color(0xFFE8ECF0),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// DASHBOARD SKELETON
// ════════════════════════════════════════════════════════════════════════════
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SkeletonBox(width: 200, height: 22, radius: 6),
                const SizedBox(height: 6),
                const SkeletonBox(width: 140, height: 14, radius: 4),
              ]),
              const Spacer(),
              const SkeletonBox(width: 120, height: 36, radius: 8),
            ]),
            const SizedBox(height: 20),
            // Stat cards
            Row(
                children: List.generate(
                    4,
                    (i) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i < 3 ? 12 : 0),
                            child: Container(
                              height: 100,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? const Color(0xFF2A2F42)
                                    : const Color(0xFFE8ECF0),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  SkeletonBox(width: 36, height: 36, radius: 8),
                                  SizedBox(height: 10),
                                  SkeletonBox(width: 80, height: 20, radius: 4),
                                ],
                              ),
                            ),
                          ),
                        ))),
            const SizedBox(height: 20),
            // Charts row
            Row(children: [
              Expanded(
                  flex: 3,
                  child: Container(
                    height: 260,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF2A2F42)
                          : const Color(0xFFE8ECF0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  )),
              const SizedBox(width: 16),
              Expanded(
                  flex: 2,
                  child: Container(
                    height: 260,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF2A2F42)
                          : const Color(0xFFE8ECF0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  )),
            ]),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// TABLE SKELETON
// ════════════════════════════════════════════════════════════════════════════
class TableSkeleton extends StatelessWidget {
  final int rows;
  final int columns;
  const TableSkeleton({super.key, this.rows = 6, this.columns = 5});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header bar
            Row(
              children: [
                const Expanded(
                    child: SkeletonBox(
                        width: double.infinity, height: 40, radius: 8)),
                const SizedBox(width: 12),
                const SkeletonBox(width: 120, height: 40, radius: 8),
                const SizedBox(width: 8),
                const SkeletonBox(width: 100, height: 40, radius: 8),
              ],
            ),
            const SizedBox(height: 16),
            // Table header
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF2A2F42)
                    : const Color(0xFFE8ECF0),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(8)),
              ),
            ),
            // Table rows
            ...List.generate(
                rows,
                (i) => Container(
                      height: 56,
                      margin: const EdgeInsets.only(top: 1),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF1E2335)
                          : Colors.white,
                      child: Row(
                        children: List.generate(
                            columns,
                            (j) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 16),
                                    child: SkeletonBox(
                                      width: double.infinity,
                                      height: 14,
                                      radius: 4,
                                    ),
                                  ),
                                )),
                      ),
                    )),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// CARD GRID SKELETON (for products)
// ════════════════════════════════════════════════════════════════════════════
class CardGridSkeleton extends StatelessWidget {
  final int count;
  const CardGridSkeleton({super.key, this.count = 8});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Filter bar
            Row(children: const [
              Expanded(
                  child: SkeletonBox(
                      width: double.infinity, height: 42, radius: 8)),
              SizedBox(width: 10),
              SkeletonBox(width: 130, height: 42, radius: 8),
              SizedBox(width: 10),
              SkeletonBox(width: 80, height: 42, radius: 8),
            ]),
            const SizedBox(height: 16),
            // Grid
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisExtent: 240,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: count,
                itemBuilder: (_, __) => Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF2A2F42)
                        : const Color(0xFFE8ECF0),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      SkeletonBox(
                          width: double.infinity, height: 100, radius: 0),
                      Padding(
                        padding: EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonBox(
                                width: double.infinity, height: 14, radius: 4),
                            SizedBox(height: 8),
                            SkeletonBox(width: 80, height: 12, radius: 4),
                            SizedBox(height: 10),
                            SkeletonBox(width: 100, height: 16, radius: 4),
                          ],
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
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// EMPTY STATE WIDGET (reusable)
// ════════════════════════════════════════════════════════════════════════════
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? iconColor;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: (iconColor ?? AppTheme.textMuted).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child:
                  Icon(icon, size: 40, color: iconColor ?? AppTheme.textMuted),
            ),
            const SizedBox(height: 20),
            Text(title,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            Text(subtitle,
                style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(actionLabel!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.secondaryColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
