import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_colors.dart';
import '../helpers/auth_error_mapper.dart';
import '../helpers/responsive_helper.dart';

enum VerifyEmailResult { editEmail, login }

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({required this.email, super.key});

  final String email;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const _resendInterval = Duration(seconds: 60);
  static const _requestTimeout = Duration(seconds: 20);

  Timer? _countdownTimer;
  int _remainingSeconds = _resendInterval.inSeconds;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      _onCountdownTick,
    );
  }

  void _onCountdownTick(Timer timer) {
    if (!mounted) {
      timer.cancel();
      return;
    }

    if (_remainingSeconds <= 1) {
      timer.cancel();
      _countdownTimer = null;
      setState(() => _remainingSeconds = 0);
      return;
    }

    setState(() => _remainingSeconds--);
  }

  void _restartCountdown() {
    _countdownTimer?.cancel();
    setState(() => _remainingSeconds = _resendInterval.inSeconds);
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      _onCountdownTick,
    );
  }

  Future<void> _resendEmail() async {
    if (_isResending || _remainingSeconds > 0) return;

    setState(() => _isResending = true);
    try {
      await Supabase.instance.client.auth
          .resend(type: OtpType.signup, email: widget.email)
          .timeout(_requestTimeout);

      if (!mounted) return;
      _restartCountdown();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Email verifikasi berhasil dikirim ulang.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthErrorMapper.messageFor(error))),
      );
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statusBarInset = ResponsiveHelper.statusBarHeight(context);
    final cardMargin = ResponsiveHelper.cardHorizontalMargin(context);
    final contentWidth = ResponsiveHelper.maxContentWidth(context);
    final badgeSize =
        ResponsiveHelper.wp(context, 18).clamp(60.0, 76.0).toDouble();
    final headerHeight = ResponsiveHelper.hp(context, 36) + statusBarInset;
    final resendLabel = _isResending
        ? 'Mengirim...'
        : _remainingSeconds > 0
            ? 'Kirim ulang email '
                '(${(_remainingSeconds ~/ 60).toString().padLeft(2, '0')}:'
                '${(_remainingSeconds % 60).toString().padLeft(2, '0')})'
            : 'Kirim ulang email';
    const overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Stack(
                  children: [
                    Container(
                      width: ResponsiveHelper.screenWidth(context),
                      height: headerHeight,
                      padding: EdgeInsets.fromLTRB(
                        ResponsiveHelper.wp(context, 5.9),
                        ResponsiveHelper.hp(context, 3) + statusBarInset,
                        ResponsiveHelper.wp(context, 5.9),
                        ResponsiveHelper.hp(context, 4.5),
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.blue, AppColors.indigo],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom:
                              Radius.circular(ResponsiveHelper.sp(context, 30)),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BarFin',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: ResponsiveHelper.sp(context, 22),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: ResponsiveHelper.hp(context, 3)),
                          Text(
                            'Verifikasi email',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: ResponsiveHelper.sp(context, 21),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: ResponsiveHelper.hp(context, 0.75)),
                          Text(
                            'Satu langkah lagi untuk mengaktifkan akunmu.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: ResponsiveHelper.sp(context, 14),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        cardMargin,
                        ResponsiveHelper.hp(context, 23) +
                            statusBarInset -
                            ResponsiveHelper.hp(context, 2),
                        cardMargin,
                        ResponsiveHelper.hp(context, 3.5),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: contentWidth),
                          child: _verificationCard(
                            context,
                            badgeSize: badgeSize,
                            resendLabel: resendLabel,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _verificationCard(
    BuildContext context, {
    required double badgeSize,
    required String resendLabel,
  }) {
    final horizontalPadding = ResponsiveHelper.wp(context, 5.3);
    final verticalPadding = ResponsiveHelper.hp(context, 3.5);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 20)),
        border: Border.all(color: const Color(0xFFE8EDF5)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.12),
            blurRadius: ResponsiveHelper.sp(context, 28),
            offset: Offset(0, ResponsiveHelper.hp(context, 1.5)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.blue, AppColors.indigo],
                ),
                borderRadius:
                    BorderRadius.circular(ResponsiveHelper.sp(context, 22)),
              ),
              child: Icon(
                Icons.mark_email_read_outlined,
                color: Colors.white,
                size: ResponsiveHelper.sp(context, 34),
              ),
            ),
          ),
          SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
          Text(
            'Cek email kamu',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF172033),
              fontSize: ResponsiveHelper.sp(context, 22),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: ResponsiveHelper.hp(context, 1.5)),
          Text(
            'Kami sudah mengirim tautan verifikasi ke ${widget.email}. '
            'Buka email tersebut untuk mengaktifkan akunmu.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF475569),
              fontSize: ResponsiveHelper.sp(context, 14),
              height: 1.5,
            ),
          ),
          SizedBox(height: ResponsiveHelper.hp(context, 1)),
          Text(
            'Tidak menemukan email? Periksa folder spam.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF64748B),
              fontSize: ResponsiveHelper.sp(context, 12),
              height: 1.4,
            ),
          ),
          SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
          _primaryButton(
            context,
            label: resendLabel,
            onPressed:
                _remainingSeconds == 0 && !_isResending ? _resendEmail : null,
            isLoading: _isResending,
          ),
          SizedBox(height: ResponsiveHelper.hp(context, 1.5)),
          OutlinedButton(
            onPressed: _isResending
                ? null
                : () => Navigator.pop(context, VerifyEmailResult.editEmail),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical: ResponsiveHelper.hp(context, 1.7),
              ),
              side: const BorderSide(color: AppColors.blue),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
              ),
            ),
            child: Text(
              'Ganti email',
              style: TextStyle(
                color: AppColors.blue,
                fontSize: ResponsiveHelper.sp(context, 14),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: _isResending
                ? null
                : () => Navigator.pop(context, VerifyEmailResult.login),
            child: Text(
              'Kembali ke Masuk',
              style: TextStyle(fontSize: ResponsiveHelper.sp(context, 14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton(
    BuildContext context, {
    required String label,
    required VoidCallback? onPressed,
    required bool isLoading,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.blue, AppColors.indigo],
        ),
        borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: 0.22),
            blurRadius: ResponsiveHelper.sp(context, 14),
            offset: Offset(0, ResponsiveHelper.hp(context, 0.75)),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: ResponsiveHelper.hp(context, 1.8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  SizedBox.square(
                    dimension: ResponsiveHelper.sp(context, 18),
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                if (isLoading) SizedBox(width: ResponsiveHelper.wp(context, 2)),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: ResponsiveHelper.sp(context, 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
