// lib/core/animations/app_animations.dart
// ════════════════════════════════════════════════════════════════════════════
// Centralized Animation System — AdminPanel Pro
// Gunakan extension ini di semua widget/screen
// ════════════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

// ── Durations ────────────────────────────────────────────────────────────────
class AppDurations {
  static const fast = Duration(milliseconds: 200);
  static const normal = Duration(milliseconds: 350);
  static const slow = Duration(milliseconds: 500);
  static const slower = Duration(milliseconds: 700);
  static const page = Duration(milliseconds: 400);
}

// ── Curves ───────────────────────────────────────────────────────────────────
class AppCurves {
  static const standard = Curves.easeInOut;
  static const enter = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;
  static const bounce = Curves.elasticOut;
  static const smooth = Curves.fastLinearToSlowEaseIn;
}

// ════════════════════════════════════════════════════════════════════════════
// EXTENSION: Widget.animate() shortcuts
// Pemakaian:
//   Text('Hello').fadeIn()
//   Card(...).slideUp()
//   ListView(...).fadeSlideUp(delay: 200.ms)
// ════════════════════════════════════════════════════════════════════════════
extension AppAnimationExtension on Widget {
  // Fade in sederhana
  Widget fadeIn({Duration? delay, Duration? duration}) =>
      animate(delay: delay ?? Duration.zero).fadeIn(
          duration: duration ?? AppDurations.normal, curve: AppCurves.enter);

  // Slide dari bawah + fade
  Widget slideUp({Duration? delay, Duration? duration, double offset = 0.08}) =>
      animate(delay: delay ?? Duration.zero)
          .fadeIn(duration: duration ?? AppDurations.normal)
          .slideY(
              begin: offset,
              end: 0,
              duration: duration ?? AppDurations.normal,
              curve: AppCurves.enter);

  // Slide dari kanan + fade (untuk detail screens)
  Widget slideInRight({Duration? delay, Duration? duration}) =>
      animate(delay: delay ?? Duration.zero)
          .fadeIn(duration: duration ?? AppDurations.normal)
          .slideX(
              begin: 0.05,
              end: 0,
              duration: duration ?? AppDurations.normal,
              curve: AppCurves.enter);

  // Slide dari kiri
  Widget slideInLeft({Duration? delay, Duration? duration}) =>
      animate(delay: delay ?? Duration.zero)
          .fadeIn(duration: duration ?? AppDurations.normal)
          .slideX(
              begin: -0.05,
              end: 0,
              duration: duration ?? AppDurations.normal,
              curve: AppCurves.enter);

  // Scale up + fade (untuk cards)
  Widget scaleIn({Duration? delay, Duration? duration}) =>
      animate(delay: delay ?? Duration.zero)
          .fadeIn(duration: duration ?? AppDurations.normal)
          .scale(
              begin: const Offset(0.95, 0.95),
              end: const Offset(1, 1),
              duration: duration ?? AppDurations.normal,
              curve: AppCurves.enter);

  // Kombinasi fade + slide + scale (untuk stat cards, KPI)
  Widget cardEntrance({Duration? delay}) =>
      animate(delay: delay ?? Duration.zero)
          .fadeIn(duration: AppDurations.normal)
          .slideY(
              begin: 0.06,
              end: 0,
              duration: AppDurations.normal,
              curve: AppCurves.enter)
          .scale(
              begin: const Offset(0.97, 0.97),
              end: const Offset(1, 1),
              duration: AppDurations.normal,
              curve: AppCurves.enter);

  // Shimmer effect (loading state)
  Widget shimmerLoading({bool enabled = true}) => enabled
      ? animate(onPlay: (c) => c.repeat())
          .shimmer(duration: 1200.ms, color: Colors.white.withOpacity(0.3))
      : this;

  // Pulse (untuk badge notifikasi, alert)
  Widget pulse({Duration? delay}) => animate(
          delay: delay ?? Duration.zero, onPlay: (c) => c.repeat(reverse: true))
      .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.06, 1.06),
          duration: AppDurations.slow,
          curve: Curves.easeInOut);

  // Shake (untuk error validation)
  Widget shake({Duration? delay}) => animate(delay: delay ?? Duration.zero)
      .shake(duration: AppDurations.slow, hz: 4, offset: const Offset(4, 0));

  // Bounce in (untuk success state)
  Widget bounceIn({Duration? delay}) =>
      animate(delay: delay ?? Duration.zero).scale(
          begin: const Offset(0, 0),
          end: const Offset(1, 1),
          duration: AppDurations.slow,
          curve: AppCurves.bounce);

  // Flip horizontal (untuk toggle)
  Widget flipX({Duration? delay}) => animate(delay: delay ?? Duration.zero)
      .flipH(duration: AppDurations.normal, curve: AppCurves.enter);
}

// ════════════════════════════════════════════════════════════════════════════
// STAGGERED LIST — animate list items berurutan
// Pemakaian:
//   StaggeredList(children: myWidgets)
// ════════════════════════════════════════════════════════════════════════════
class StaggeredList extends StatelessWidget {
  final List<Widget> children;
  final Duration staggerDelay;
  final Duration initialDelay;
  final Axis direction;
  final ScrollController? controller;
  final EdgeInsets? padding;

  const StaggeredList({
    super.key,
    required this.children,
    this.staggerDelay = const Duration(milliseconds: 60),
    this.initialDelay = const Duration(milliseconds: 100),
    this.direction = Axis.vertical,
    this.controller,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: controller,
      scrollDirection: direction,
      padding: padding,
      child: direction == Axis.vertical
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _staggered(),
            )
          : Row(children: _staggered()),
    );
  }

  List<Widget> _staggered() {
    return children.asMap().entries.map((e) {
      final delay = initialDelay + (staggerDelay * e.key);
      return e.value.slideUp(delay: delay);
    }).toList();
  }
}

// ════════════════════════════════════════════════════════════════════════════
// PAGE TRANSITION BUILDER — untuk go_router
// ════════════════════════════════════════════════════════════════════════════
class AppPageTransition {
  // Fade transition (default untuk main shell tab changes)
  static Page<T> fade<T>(Widget child) {
    return CustomTransitionPage<T>(
      child: child,
      transitionDuration: AppDurations.page,
      reverseTransitionDuration: AppDurations.fast,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: AppCurves.enter),
          child: child,
        );
      },
    );
  }

  // Slide dari kanan (untuk detail pages)
  static CustomTransitionPage<T> slideRight<T>(Widget child) {
    return CustomTransitionPage<T>(
      child: child,
      transitionDuration: AppDurations.page,
      reverseTransitionDuration: AppDurations.normal,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
            .chain(CurveTween(curve: AppCurves.enter));
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: AppCurves.enter),
            child: child,
          ),
        );
      },
    );
  }

  // Scale + fade (untuk modal-like screens)
  static CustomTransitionPage<T> scaleUp<T>(Widget child) {
    return CustomTransitionPage<T>(
      child: child,
      transitionDuration: AppDurations.page,
      reverseTransitionDuration: AppDurations.fast,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final scaleTween = Tween(begin: 0.92, end: 1.0)
            .chain(CurveTween(curve: AppCurves.enter));
        return ScaleTransition(
          scale: animation.drive(scaleTween),
          child: FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: AppCurves.enter),
            child: child,
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ANIMATED COUNTER — angka berputar saat pertama muncul
// Pemakaian: AnimatedCounter(value: 1284, prefix: 'Rp ', suffix: 'K')
// ════════════════════════════════════════════════════════════════════════════
class AnimatedCounter extends StatefulWidget {
  final double value;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final Duration duration;
  final String Function(double)? formatter;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.duration = const Duration(milliseconds: 1200),
    this.formatter,
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _anim = Tween<double>(begin: 0, end: widget.value).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(AnimatedCounter old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _anim = Tween<double>(begin: old.value, end: widget.value).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
      );
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final formatted = widget.formatter != null
            ? widget.formatter!(_anim.value)
            : _anim.value.toStringAsFixed(0);
        return Text(
          '${widget.prefix}$formatted${widget.suffix}',
          style: widget.style,
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ANIMATED STAT CARD — stat card dengan counter animation
// ════════════════════════════════════════════════════════════════════════════
class AnimatedStatCard extends StatelessWidget {
  final String title;
  final double value;
  final String? prefix;
  final String? suffix;
  final String? change;
  final bool? isUp;
  final IconData icon;
  final Color color;
  final Duration delay;
  final String Function(double)? formatter;

  const AnimatedStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.prefix,
    this.suffix,
    this.change,
    this.isUp,
    this.delay = Duration.zero,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8ECF0)),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ).animate(delay: delay).scale(
              begin: const Offset(0, 0),
              end: const Offset(1, 1),
              duration: AppDurations.slow,
              curve: AppCurves.bounce,
            ),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(fontSize: 11, color: Color(0xFF697386))),
          const SizedBox(height: 2),
          AnimatedCounter(
            value: value,
            prefix: prefix ?? '',
            suffix: suffix ?? '',
            formatter: formatter,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1F36)),
            duration: Duration(milliseconds: 1000 + delay.inMilliseconds),
          ),
          if (change != null && isUp != null)
            Row(children: [
              Icon(isUp! ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 11,
                  color: isUp!
                      ? const Color(0xFF00C853)
                      : const Color(0xFFFF1744)),
              Text(change!,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isUp!
                          ? const Color(0xFF00C853)
                          : const Color(0xFFFF1744))),
            ]).animate(delay: delay + 600.ms).fadeIn().slideX(begin: -0.1),
        ])),
      ]),
    ).cardEntrance(delay: delay);
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ANIMATED FAB — Floating action button dengan expand animation
// ════════════════════════════════════════════════════════════════════════════
class AnimatedFab extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Color? color;

  const AnimatedFab({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.color,
  });

  @override
  State<AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<AnimatedFab>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _ctrl;
  late Animation<double> _width;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppDurations.normal);
    _width = Tween<double>(begin: 48, end: 140).animate(
      CurvedAnimation(parent: _ctrl, curve: AppCurves.enter),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    _expanded ? _ctrl.forward() : _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? const Color(0xFF3D5AFE);
    return AnimatedBuilder(
      animation: _width,
      builder: (_, __) => GestureDetector(
        onTap: _expanded ? widget.onPressed : _toggle,
        onLongPress: _toggle,
        child: Container(
          width: _width.value,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(widget.icon, color: Colors.white, size: 20),
            if (_expanded) ...[
              const SizedBox(width: 8),
              Text(widget.label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ],
          ]),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN WRAPPER — wrap seluruh screen dengan entrance animation
// Pemakaian: ScreenWrapper(child: MyContent())
// ════════════════════════════════════════════════════════════════════════════
class ScreenWrapper extends StatelessWidget {
  final Widget child;
  final bool animate;

  const ScreenWrapper({super.key, required this.child, this.animate = true});

  @override
  Widget build(BuildContext context) {
    if (!animate) return child;
    return child
        .animate()
        .fadeIn(duration: AppDurations.normal, curve: AppCurves.enter)
        .slideY(
            begin: 0.03,
            end: 0,
            duration: AppDurations.normal,
            curve: AppCurves.enter);
  }
}

// ════════════════════════════════════════════════════════════════════════════
// LOADING OVERLAY — fullscreen loading dengan animasi
// ════════════════════════════════════════════════════════════════════════════
class AnimatedLoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? message;

  const AnimatedLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      child,
      AnimatedSwitcher(
        duration: AppDurations.normal,
        child: isLoading
            ? Container(
                key: const ValueKey('loading'),
                color: Colors.black.withOpacity(0.15),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20)
                      ],
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const CircularProgressIndicator(
                          color: Color(0xFF3D5AFE), strokeWidth: 3),
                      if (message != null) ...[
                        const SizedBox(height: 12),
                        Text(message!,
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xFF697386))),
                      ],
                    ]),
                  ).animate().scale(
                      begin: const Offset(0.8, 0.8), curve: AppCurves.bounce),
                ),
              )
            : const SizedBox.shrink(key: ValueKey('idle')),
      ),
    ]);
  }
}

// ════════════════════════════════════════════════════════════════════════════
// HERO TAG CONSTANTS
// ════════════════════════════════════════════════════════════════════════════
class HeroTags {
  static String product(int id) => 'product_$id';
  static String order(int id) => 'order_$id';
  static String customer(int id) => 'customer_$id';
  static String user(int id) => 'user_$id';
}

// ════════════════════════════════════════════════════════════════════════════
// ANIMATED SUCCESS / ERROR FEEDBACK
// ════════════════════════════════════════════════════════════════════════════
class AnimatedFeedback {
  static void show(
    BuildContext context, {
    required bool success,
    required String message,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor:
            success ? const Color(0xFF00C853) : const Color(0xFFFF1744),
        content: Row(children: [
          Icon(success ? Icons.check_circle_outline : Icons.error_outline,
              color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(message,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600)),
        ]),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ANIMATED BUTTON — tombol dengan press feedback
// Pemakaian: AnimatedPressButton(onTap: ()=>{}, child: Text('Simpan'))
// ════════════════════════════════════════════════════════════════════════════
class AnimatedPressButton extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget child;
  final double scaleFactor;

  const AnimatedPressButton({
    super.key,
    required this.onTap,
    required this.child,
    this.scaleFactor = 0.96,
  });

  @override
  State<AnimatedPressButton> createState() => _AnimatedPressButtonState();
}

class _AnimatedPressButtonState extends State<AnimatedPressButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween(begin: 1.0, end: widget.scaleFactor)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: widget.child,
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ANIMATED STATUS BADGE — badge status dengan warna animasi
// ════════════════════════════════════════════════════════════════════════════
class AnimatedStatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final bool pulse;

  const AnimatedStatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.pulse = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: color)),
      ]),
    );

    if (pulse) {
      return badge.animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(
          begin: 1.0, end: 1.03, duration: 900.ms, curve: Curves.easeInOut);
    }
    return badge;
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ANIMATED EMPTY STATE
// ════════════════════════════════════════════════════════════════════════════
class AnimatedEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  const AnimatedEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF3D5AFE).withOpacity(0.06),
            shape: BoxShape.circle,
          ),
          child: Icon(icon,
              size: 48, color: const Color(0xFF3D5AFE).withOpacity(0.5)),
        ).animate().scale(
            begin: const Offset(0, 0),
            end: const Offset(1, 1),
            duration: 500.ms,
            curve: Curves.elasticOut),
        const SizedBox(height: 20),
        Text(title,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1F36)))
            .animate(delay: 150.ms)
            .fadeIn()
            .slideY(begin: 0.1),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!,
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFF697386)))
              .animate(delay: 250.ms)
              .fadeIn(),
        ],
        if (action != null) ...[
          const SizedBox(height: 20),
          action!.animate(delay: 350.ms).fadeIn().slideY(begin: 0.1),
        ],
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ANIMATED NUMBER CHANGE (untuk real-time update count)
// ════════════════════════════════════════════════════════════════════════════
class AnimatedNumberChange extends StatelessWidget {
  final int value;
  final TextStyle? style;

  const AnimatedNumberChange({super.key, required this.value, this.style});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero)
            .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: Text(
        '$value',
        key: ValueKey<int>(value),
        style: style,
      ),
    );
  }
}
