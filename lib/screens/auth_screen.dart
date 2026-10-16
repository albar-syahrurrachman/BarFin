import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:albarfin_ai/constants/app_colors.dart';
import 'package:albarfin_ai/helpers/auth_error_mapper.dart';
import 'package:albarfin_ai/helpers/responsive_helper.dart';
import 'package:albarfin_ai/widgets/cs_floating_button.dart';

import 'forgot_password_screen.dart';
import 'verify_email_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isRegistering = false;
  bool _isPasswordVisible = false;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  bool _isResending = false;
  DateTime? _lastVerificationResendAt;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Masukkan alamat email';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Format email belum valid';
    }
    return null;
  }

  String? _validateName(String? value) {
    if (_isRegistering && (value == null || value.trim().length < 2)) {
      return 'Masukkan nama lengkap';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Masukkan password';
    if (_isRegistering &&
        (value.length < 8 ||
            !RegExp(r'[A-Za-z]').hasMatch(value) ||
            !RegExp(r'\d').hasMatch(value))) {
      return 'Password minimal 8 karakter dan mengandung huruf dan angka.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final isRegistering = _isRegistering;
    final email = _emailController.text.trim().toLowerCase();
    setState(() => _isSubmitting = true);

    try {
      final auth = Supabase.instance.client.auth;
      final password = _passwordController.text;

      if (isRegistering) {
        final response = await auth.signUp(
          email: email,
          password: password,
          data: {'full_name': _nameController.text.trim()},
        ).timeout(const Duration(seconds: 20));
        if (!mounted) return;

        if (response.session == null) {
          _passwordController.clear();
          _confirmPasswordController.clear();

          final identities = response.user?.identities;
          if (identities != null && identities.isEmpty) {
            _showAlreadyRegisteredMessage();
            return;
          }

          final result = await Navigator.of(context).push<VerifyEmailResult>(
            MaterialPageRoute<VerifyEmailResult>(
              builder: (context) => VerifyEmailScreen(email: email),
            ),
          );
          if (!mounted) return;
          if (result == VerifyEmailResult.login) {
            _switchToLoginMode();
          }
        }
      } else {
        await auth
            .signInWithPassword(email: email, password: password)
            .timeout(const Duration(seconds: 20));
        TextInput.finishAutofillContext();
      }
    } catch (error) {
      if (mounted) {
        final message = AuthErrorMapper.messageFor(error);
        if (isRegistering && AuthErrorMapper.isEmailAlreadyRegistered(error)) {
          _passwordController.clear();
          _confirmPasswordController.clear();
          _showAlreadyRegisteredMessage();
        } else if (!isRegistering &&
            AuthErrorMapper.isEmailNotConfirmed(error)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              action: SnackBarAction(
                label: 'Kirim ulang',
                onPressed: () => _resendVerificationEmail(email),
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          if (isRegistering) {
            _isPasswordVisible = false;
            _obscureConfirmPassword = true;
          }
        });
      }
    }
  }

  Future<void> _resendVerificationEmail(String email) async {
    if (_isResending) return;

    final lastResendAt = _lastVerificationResendAt;
    if (lastResendAt != null &&
        DateTime.now().difference(lastResendAt) < const Duration(seconds: 60)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tunggu beberapa saat sebelum mengirim ulang.'),
        ),
      );
      return;
    }

    setState(() => _isResending = true);
    try {
      await Supabase.instance.client.auth
          .resend(type: OtpType.signup, email: email)
          .timeout(const Duration(seconds: 20));
      if (!mounted) return;

      _lastVerificationResendAt = DateTime.now();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Email verifikasi dikirim ulang. Cek kotak masuk dan folder spam.',
          ),
        ),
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

  void _showAlreadyRegisteredMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Email ini sudah terdaftar. Silakan masuk.'),
        action: SnackBarAction(
          label: 'Masuk',
          onPressed: () {
            if (!mounted) return;
            _switchToLoginMode();
          },
        ),
      ),
    );
  }

  void _switchToLoginMode() {
    _passwordController.clear();
    _confirmPasswordController.clear();
    setState(() {
      _isRegistering = false;
      _isPasswordVisible = false;
      _obscureConfirmPassword = true;
      _formKey = GlobalKey<FormState>();
    });
  }

  Widget _brandLogo(BuildContext context, double size) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF172554).withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: Image.asset(
          'assets/images/app_icon.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.account_balance_wallet_rounded,
            color: AppColors.blue,
            size: size * 0.55,
          ),
        ),
      ),
    );
  }

  Widget _modeSwitch(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          _modeOption(context, label: 'Masuk', isSelected: !_isRegistering),
          _modeOption(context, label: 'Daftar', isSelected: _isRegistering),
        ],
      ),
    );
  }

  Widget _modeOption(
    BuildContext context, {
    required String label,
    required bool isSelected,
  }) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: () {
            if (_isRegistering != (label == 'Daftar')) {
              setState(() {
                _isRegistering = label == 'Daftar';
                _isPasswordVisible = false;
                _obscureConfirmPassword = true;
              });
              _formKey.currentState?.reset();
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(26),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF1E3A8A).withValues(alpha: 0.09),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.indigo : const Color(0xFF64748B),
                fontSize: ResponsiveHelper.sp(context, 14),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _formCard(BuildContext context, double supportButtonSize) {
    final fieldScrollPadding = EdgeInsets.symmetric(
      vertical: ResponsiveHelper.hp(context, 2),
    );
    final labelFontSize = ResponsiveHelper.sp(context, 13);
    final formInputDecorationTheme =
        Theme.of(context).inputDecorationTheme.copyWith(
              labelStyle: TextStyle(fontSize: labelFontSize),
              floatingLabelStyle: TextStyle(fontSize: labelFontSize),
            );
    final cardContentTopPadding =
        supportButtonSize * 0.5 + ResponsiveHelper.hp(context, 0.75);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(top: supportButtonSize * 0.5),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE8EDF5)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E3A8A).withValues(alpha: 0.12),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              cardContentTopPadding,
              20,
              20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _modeSwitch(context),
                const SizedBox(height: 20),
                Theme(
                  data: Theme.of(context).copyWith(
                    inputDecorationTheme: formInputDecorationTheme,
                  ),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_isRegistering) ...[
                            TextFormField(
                              controller: _nameController,
                              scrollPadding: fieldScrollPadding,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              validator: _validateName,
                              decoration: const InputDecoration(
                                labelText: 'Nama lengkap',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          TextFormField(
                            controller: _emailController,
                            scrollPadding: fieldScrollPadding,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            validator: _validateEmail,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.mail_outline),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            scrollPadding: fieldScrollPadding,
                            obscureText: !_isPasswordVisible,
                            textInputAction: _isRegistering
                                ? TextInputAction.next
                                : TextInputAction.done,
                            autofillHints: _isRegistering
                                ? const [AutofillHints.newPassword]
                                : const [AutofillHints.password],
                            validator: _validatePassword,
                            onFieldSubmitted: (_) {
                              if (!_isRegistering) _submit();
                            },
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _isPasswordVisible
                                    ? 'Sembunyikan Password'
                                    : 'Tampilkan Password',
                                onPressed: () => setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                }),
                                icon: Icon(
                                  _isPasswordVisible
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                              ),
                            ),
                          ),
                          if (_isRegistering) ...[
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _confirmPasswordController,
                              scrollPadding: fieldScrollPadding,
                              obscureText: _obscureConfirmPassword,
                              textInputAction: TextInputAction.done,
                              validator: (value) {
                                if (value != _passwordController.text) {
                                  return 'Konfirmasi Password belum sama';
                                }

                                return null;
                              },
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: 'Ulangi Password',
                                prefixIcon:
                                    const Icon(Icons.verified_user_outlined),
                                suffixIcon: IconButton(
                                  tooltip: _obscureConfirmPassword
                                      ? 'Tampilkan Password'
                                      : 'Sembunyikan Password',
                                  onPressed: () => setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  }),
                                  icon: Icon(
                                    _obscureConfirmPassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (!_isRegistering) ...[
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (context) =>
                                          const ForgotPasswordScreen(),
                                    ),
                                  );
                                },
                                child: const Text('Lupa Password?'),
                              ),
                            ),
                          ] else
                            const SizedBox(height: 20),
                          const SizedBox(height: 6),
                          _PrimaryAuthButton(
                            isLoading: _isSubmitting,
                            label: _isRegistering ? 'Buat Akun' : 'Masuk',
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '© 2026 BarFin • Created by Albar Syahrurrachman',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: ResponsiveHelper.sp(context, 11),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: SizedBox.square(
            dimension: supportButtonSize,
            child: const CsFloatingButton(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusBarInset = ResponsiveHelper.statusBarHeight(context);
    final cardMargin = ResponsiveHelper.cardHorizontalMargin(context);
    final contentWidth = ResponsiveHelper.maxContentWidth(context);
    final supportButtonSize =
        ResponsiveHelper.wp(context, 14).clamp(48.0, 60.0).toDouble();
    final headerHeight = ResponsiveHelper.hp(context, 36) + statusBarInset;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        resizeToAvoidBottomInset: true,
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
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.blue, AppColors.indigo],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _brandLogo(
                                context,
                                ResponsiveHelper.wp(context, 12.8)
                                    .clamp(44.0, 52.0)
                                    .toDouble(),
                              ),
                              SizedBox(
                                width: ResponsiveHelper.wp(context, 3.2),
                              ),
                              Text(
                                'BarFin',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: ResponsiveHelper.sp(context, 22),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: ResponsiveHelper.hp(context, 2.75),
                          ),
                          Text(
                            _isRegistering
                                ? 'Bergabung dengan BarFin'
                                : 'Selamat datang kembali!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: ResponsiveHelper.sp(context, 21),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(
                            height: ResponsiveHelper.hp(context, 0.75),
                          ),
                          Text(
                            _isRegistering
                                ? 'Mulai kelola keuanganmu dengan lebih bijak.'
                                : 'Silakan masuk ke akunmu.',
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
                            supportButtonSize * 0.5,
                        cardMargin,
                        ResponsiveHelper.hp(context, 3.5),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: contentWidth),
                          child: _formCard(context, supportButtonSize),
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
}

class _PrimaryAuthButton extends StatelessWidget {
  const _PrimaryAuthButton({
    required this.isLoading,
    required this.label,
    required this.onPressed,
  });

  final bool isLoading;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.blue, AppColors.indigo],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                else
                  const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                const SizedBox(width: 9),
                Text(
                  isLoading ? 'Memproses...' : label,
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
