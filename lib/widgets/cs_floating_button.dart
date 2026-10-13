import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_colors.dart';
import '../constants/support_contact.dart';
import '../helpers/responsive_helper.dart';

class CsFloatingButton extends StatefulWidget {
  const CsFloatingButton({super.key});

  @override
  State<CsFloatingButton> createState() => _CsFloatingButtonState();
}

class _CsFloatingButtonState extends State<CsFloatingButton>
    with TickerProviderStateMixin {
  static final _wiggleSequence = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0), weight: 76),
    TweenSequenceItem(tween: Tween(begin: 0, end: 0.07), weight: 5),
    TweenSequenceItem(tween: Tween(begin: 0.07, end: -0.07), weight: 8),
    TweenSequenceItem(tween: Tween(begin: -0.07, end: 0.04), weight: 5),
    TweenSequenceItem(tween: Tween(begin: 0.04, end: 0), weight: 6),
  ]);

  late final AnimationController _floatController;
  late final AnimationController _pulseController;
  late final AnimationController _wiggleController;
  late final AnimationController _pressController;
  bool? _animationsDisabled;
  bool _isTouching = false;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _wiggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    if (_animationsDisabled == disableAnimations) return;

    _animationsDisabled = disableAnimations;
    if (disableAnimations) {
      _stopLoopAnimations();
    } else if (!_isTouching) {
      _startLoopAnimations();
    }
  }

  void _startLoopAnimations() {
    _floatController.repeat(reverse: true);
    _pulseController.repeat();
    _wiggleController.repeat();
  }

  void _stopLoopAnimations() {
    _floatController
      ..stop()
      ..value = 0;
    _pulseController
      ..stop()
      ..value = 0;
    _wiggleController
      ..stop()
      ..value = 0;
  }

  void _handleTapDown(TapDownDetails details) {
    _isTouching = true;
    _stopLoopAnimations();
    _pressController.forward();
  }

  void _handleTapEnd() {
    _isTouching = false;
    _pressController.reverse();
    if (_animationsDisabled == false) _startLoopAnimations();
  }

  Future<void> _openWhatsApp() async {
    unawaited(HapticFeedback.lightImpact());
    final message = SupportContact.messageFor(DateTime.now());
    final uri = Uri.parse(
      'https://wa.me/${SupportContact.phoneNumber}'
      '?text=${Uri.encodeComponent(message)}',
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) _showLaunchFailure();
    } on Exception {
      _showLaunchFailure();
    }
  }

  void _showLaunchFailure() {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Tidak dapat membuka WhatsApp. Pastikan aplikasi WhatsApp sudah terpasang.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _pulseController.dispose();
    _wiggleController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = ResponsiveHelper.wp(context, 14).clamp(48.0, 60.0).toDouble();
    final floatDistance = ResponsiveHelper.hp(context, 0.8);
    final iconSize = ResponsiveHelper.sp(context, 25);
    final ringWidth = ResponsiveHelper.wp(context, 0.6);

    return Semantics(
      button: true,
      label: 'Hubungi Customer Service',
      child: Tooltip(
        message: 'Hubungi Customer Service',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _handleTapDown,
          onTapUp: (_) => _handleTapEnd(),
          onTapCancel: _handleTapEnd,
          onTap: () => unawaited(_openWhatsApp()),
          child: AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              final floatOffset = _animationsDisabled == true || _isTouching
                  ? 0.0
                  : -floatDistance * _floatController.value;
              return Transform.translate(
                offset: Offset(0, floatOffset),
                child: child,
              );
            },
            child: SizedBox.square(
              dimension: size,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (_animationsDisabled != true)
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final progress = _pulseController.value;
                          return Transform.scale(
                            scale: 0.88 + (0.22 * progress),
                            child: Opacity(
                              opacity: (1 - progress) * 0.42,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.indigoLight,
                                    width: ringWidth,
                                  ),
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  AnimatedBuilder(
                    animation: Listenable.merge([
                      _wiggleController,
                      _pressController,
                    ]),
                    builder: (context, child) {
                      final wiggle = _animationsDisabled == true || _isTouching
                          ? 0.0
                          : _wiggleAngle(_wiggleController.value);
                      final scale = 1 - (_pressController.value * 0.1);

                      return Transform.rotate(
                        angle: wiggle,
                        child: Transform.scale(
                          scale: scale,
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.blue, AppColors.indigo],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: ringWidth,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.indigo.withValues(alpha: 0.24),
                            blurRadius: ResponsiveHelper.sp(context, 12),
                            offset: Offset(
                              0,
                              ResponsiveHelper.hp(context, 0.5),
                            ),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.support_agent_rounded,
                        color: Colors.white,
                        size: iconSize,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _wiggleAngle(double progress) {
    return _wiggleSequence.transform(progress);
  }
}
