import 'dart:async';
import 'package:flutter/material.dart';
import 'responsive_helper.dart';

/// Jenis tipe notifikasi banner
enum AppNotificationType {
  success,
  error,
  info,
  warning,
}

/// Helper sentral untuk menampilkan notifikasi banner floating modern di bagian atas layar
/// (Top Banner Opsi A) seragam di seluruh aplikasi BarFin.
class AppNotification {
  AppNotification._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static OverlayEntry? _currentEntry;
  static _AppNotificationBannerState? _currentState;

  /// Tampilkan notifikasi sukses (hijau fintech)
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 3500),
  }) {
    show(
      context,
      message: message,
      type: AppNotificationType.success,
      duration: duration,
    );
  }

  /// Tampilkan notifikasi error / gagal (merah fintech)
  static void showError(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 3500),
  }) {
    show(
      context,
      message: message,
      type: AppNotificationType.error,
      duration: duration,
    );
  }

  /// Tampilkan notifikasi info (biru BarFin)
  static void showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 3500),
  }) {
    show(
      context,
      message: message,
      type: AppNotificationType.info,
      duration: duration,
    );
  }

  /// Tampilkan notifikasi peringatan (oranye)
  static void showWarning(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 3500),
  }) {
    show(
      context,
      message: message,
      type: AppNotificationType.warning,
      duration: duration,
    );
  }

  /// Tampilkan notifikasi dengan tombol aksi interaktif (misal: "Urungkan" hapus transaksi)
  static void showAction(
    BuildContext context, {
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
    Duration duration = const Duration(milliseconds: 3500),
    AppNotificationType type = AppNotificationType.info,
  }) {
    show(
      context,
      message: message,
      type: type,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Fungsi utama untuk memunculkan top banner
  static void show(
    BuildContext context, {
    required String message,
    AppNotificationType type = AppNotificationType.info,
    Duration duration = const Duration(milliseconds: 3500),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    OverlayState? overlay;
    if (context.mounted) {
      overlay = Overlay.maybeOf(context, rootOverlay: true) ??
          Overlay.maybeOf(context);
    }
    overlay ??= navigatorKey.currentState?.overlay;

    if (overlay == null) {
      throw StateError(
          'AppNotification requires an available Navigator overlay.');
    }

    dismiss();
    _currentState = null;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _AppNotificationBanner(
        message: message,
        type: type,
        duration: duration,
        actionLabel: actionLabel,
        onAction: onAction,
        onDismiss: () {
          entry.remove();
          entry.dispose();
          if (identical(_currentEntry, entry)) {
            _currentEntry = null;
            _currentState = null;
          }
        },
        onStateCreated: (state) {
          if (identical(_currentEntry, entry)) {
            _currentState = state;
          }
        },
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);
  }

  /// Menutup notifikasi banner saat ini dengan segera
  static void dismiss() {
    final currentState = _currentState;
    if (currentState != null) {
      currentState.dismiss();
      return;
    }

    final currentEntry = _currentEntry;
    if (currentEntry != null) {
      currentEntry.remove();
      currentEntry.dispose();
      _currentEntry = null;
      _currentState = null;
    }
  }
}

/// Alias agar kompatibel dan mudah diingat
typedef AppSnackBar = AppNotification;

class _AppNotificationBanner extends StatefulWidget {
  const _AppNotificationBanner({
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismiss,
    required this.onStateCreated,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final AppNotificationType type;
  final Duration duration;
  final VoidCallback onDismiss;
  final void Function(_AppNotificationBannerState) onStateCreated;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<_AppNotificationBanner> createState() => _AppNotificationBannerState();
}

class _AppNotificationBannerState extends State<_AppNotificationBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offsetAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _dismissTimer;
  bool _isDismissed = false;
  double _verticalDragOffset = 0;

  @override
  void initState() {
    super.initState();
    widget.onStateCreated(this);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      reverseDuration: const Duration(milliseconds: 200),
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ));

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    _controller.forward();

    _dismissTimer = Timer(widget.duration, () {
      dismiss();
    });
  }

  void dismiss() {
    if (_isDismissed || !mounted) return;
    _isDismissed = true;
    _dismissTimer?.cancel();
    _controller.reverse().then((_) {
      if (mounted) {
        widget.onDismiss();
      }
    }).catchError((_) {
      if (mounted) {
        widget.onDismiss();
      }
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Color _getBackgroundColor() {
    switch (widget.type) {
      case AppNotificationType.success:
        return const Color(0xFF10B981);
      case AppNotificationType.error:
        return const Color(0xFFEF4444);
      case AppNotificationType.warning:
        return const Color(0xFFF59E0B);
      case AppNotificationType.info:
        return const Color(0xFF3B82F6);
    }
  }

  IconData _getIcon() {
    switch (widget.type) {
      case AppNotificationType.success:
        return Icons.check_circle_rounded;
      case AppNotificationType.error:
        return Icons.error_outline_rounded;
      case AppNotificationType.warning:
        return Icons.warning_amber_rounded;
      case AppNotificationType.info:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final topMargin = topPadding + 8;
    final horizontalPadding = ResponsiveHelper.wp(context, 4);

    return Positioned(
      top: topMargin,
      left: horizontalPadding,
      right: horizontalPadding,
      child: SlideTransition(
        position: _offsetAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: GestureDetector(
            onVerticalDragStart: (_) => _verticalDragOffset = 0,
            onVerticalDragUpdate: (details) {
              _verticalDragOffset += details.delta.dy;
              if (_verticalDragOffset <= -32) dismiss();
            },
            onVerticalDragEnd: (details) {
              if (details.primaryVelocity != null &&
                  details.primaryVelocity! < 0) {
                dismiss();
              }
            },
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                decoration: BoxDecoration(
                  color: _getBackgroundColor(),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveHelper.wp(context, 4),
                  vertical: ResponsiveHelper.hp(context, 1.4),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      _getIcon(),
                      color: Colors.white,
                      size: ResponsiveHelper.sp(context, 22),
                    ),
                    SizedBox(width: ResponsiveHelper.wp(context, 3)),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: ResponsiveHelper.sp(context, 13.5),
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                    if (widget.actionLabel != null &&
                        widget.onAction != null) ...[
                      SizedBox(width: ResponsiveHelper.wp(context, 2)),
                      InkWell(
                        onTap: () {
                          try {
                            widget.onAction?.call();
                          } finally {
                            dismiss();
                          }
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveHelper.wp(context, 3),
                            vertical: ResponsiveHelper.hp(context, 0.6),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.actionLabel!,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: ResponsiveHelper.sp(context, 13),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
