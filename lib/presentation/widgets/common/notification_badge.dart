// lib/presentation/widgets/common/notification_badge.dart
// ════════════════════════════════════════════════════════════════════════════
// NOTIFICATION BADGE — Icon lonceng dengan badge jumlah notif belum dibaca
// ════════════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../data/providers/notification_provider.dart';

class NotificationBadge extends StatelessWidget {
  final VoidCallback? onTap;
  final Color? iconColor;
  final double iconSize;

  const NotificationBadge({
    super.key,
    this.onTap,
    this.iconColor,
    this.iconSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, provider, _) {
        final count = provider.unreadCount;
        return GestureDetector(
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                count > 0
                    ? Icons.notifications_rounded
                    : Icons.notifications_none_rounded,
                size: iconSize,
                color: iconColor ?? const Color(0xFF1A1F36),
              ),
              if (count > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    constraints:
                        const BoxConstraints(minWidth: 16, minHeight: 16),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF44336),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ).animate(key: ValueKey(count)).scale(
                        begin: const Offset(0, 0),
                        end: const Offset(1, 1),
                        curve: Curves.elasticOut,
                        duration: 400.ms,
                      ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ── In-App Notification Toast (muncul saat notif masuk di foreground) ───────
class NotificationToast extends StatelessWidget {
  final String title;
  final String body;
  final String type;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  const NotificationToast({
    super.key,
    required this.title,
    required this.body,
    required this.type,
    this.onTap,
    this.onDismiss,
  });

  static final Map<String, Map<String, dynamic>> _typeConfig = {
    'new_order': {'icon': Icons.shopping_cart_rounded, 'color': 0xFF3D5AFE},
    'payment_confirmed': {
      'icon': Icons.check_circle_rounded,
      'color': 0xFF00C853
    },
    'low_stock': {'icon': Icons.warning_amber_rounded, 'color': 0xFFFF6D00},
    'new_review': {'icon': Icons.star_rounded, 'color': 0xFFFFB300},
    'shipping_update': {
      'icon': Icons.local_shipping_rounded,
      'color': 0xFF7C4DFF
    },
    'system_alert': {'icon': Icons.settings_rounded, 'color': 0xFFF44336},
  };

  @override
  Widget build(BuildContext context) {
    final config = _typeConfig[type] ??
        {'icon': Icons.notifications_rounded, 'color': 0xFF1A1F36};
    final color = Color(config['color'] as int);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(config['icon'] as IconData, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1F36),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style:
                        const TextStyle(fontSize: 12, color: Color(0xFF697386)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onDismiss,
              child: const Icon(Icons.close_rounded,
                  size: 16, color: Color(0xFFCDD5DF)),
            ),
          ],
        ),
      ),
    )
        .animate()
        .slideY(begin: -1, end: 0, duration: 350.ms, curve: Curves.easeOutBack)
        .fadeIn(duration: 300.ms);
  }

  // Tampilkan toast di atas layar
  static void show(
    BuildContext context, {
    required String title,
    required String body,
    required String type,
    VoidCallback? onTap,
    Duration duration = const Duration(seconds: 4),
  }) {
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        top: MediaQuery.of(context).padding.top + 8,
        left: 0,
        right: 0,
        child: Material(
          color: Colors.transparent,
          child: NotificationToast(
            title: title,
            body: body,
            type: type,
            onTap: () {
              entry.remove();
              onTap?.call();
            },
            onDismiss: () => entry.remove(),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(entry);
    Future.delayed(duration, () {
      if (entry.mounted) entry.remove();
    });
  }
}
