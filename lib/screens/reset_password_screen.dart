import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_colors.dart';
import '../helpers/auth_error_mapper.dart';
import '../helpers/password_validator.dart';
import '../helpers/responsive_helper.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    required this.onResetCompleted,
    super.key,
    @visibleForTesting this.updatePassword,
  });

  final VoidCallback onResetCompleted;

  @visibleForTesting
  final Future<void> Function(String password)? updatePassword;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isSubmitting = false;
  bool _isCancelling = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _passwordController.text) {
      return 'Ulangi password baru belum sama.';
    }
    return null;
  }

  Future<void> _savePassword() async {
    if (_isSubmitting || _isCancelling) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final password = _passwordController.text;
    try {
      final request = widget.updatePassword?.call(password) ??
          Supabase.instance.client.auth.updateUser(
            UserAttributes(password: password),
          );
      await request.timeout(const Duration(seconds: 20));
      if (!mounted) return;

      TextInput.finishAutofillContext();
      _clearPasswordFields();
      widget.onResetCompleted();
      await Supabase.instance.client.auth.signOut(
        scope: SignOutScope.local,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthErrorMapper.messageFor(error))),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _cancelReset() async {
    if (_isSubmitting || _isCancelling) return;
    setState(() => _isCancelling = true);
    _clearPasswordFields();
    TextInput.finishAutofillContext(shouldSave: false);

    try {
      await Supabase.instance.client.auth.signOut(
        scope: SignOutScope.local,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthErrorMapper.messageFor(error))),
      );
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }

  void _clearPasswordFields() {
    _passwordController.clear();
    _confirmPasswordController.clear();
    _isPasswordVisible = false;
    _isConfirmPasswordVisible = false;
  }

  @override
  Widget build(BuildContext context) {
    final statusBarInset = ResponsiveHelper.statusBarHeight(context);
    final cardMargin = ResponsiveHelper.cardHorizontalMargin(context);
    final contentWidth = ResponsiveHelper.maxContentWidth(context);
    final headerHeight = ResponsiveHelper.hp(context, 36) + statusBarInset;
    final fieldScrollPadding = EdgeInsets.symmetric(
      vertical: ResponsiveHelper.hp(context, 2),
    );
    const overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    );

    return PopScope(
      canPop: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlayStyle,
        child: Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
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
                            bottom: Radius.circular(
                              ResponsiveHelper.sp(context, 30),
                            ),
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
                              'Buat password baru',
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
                              'Gunakan password yang kuat untuk melindungi akunmu.',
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
                            child: _passwordCard(
                              context,
                              fieldScrollPadding: fieldScrollPadding,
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
      ),
    );
  }

  Widget _passwordCard(
    BuildContext context, {
    required EdgeInsets fieldScrollPadding,
  }) {
    final horizontalPadding = ResponsiveHelper.wp(context, 5.3);
    final verticalPadding = ResponsiveHelper.hp(context, 3.5);
    final isBusy = _isSubmitting || _isCancelling;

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
            color: AppColors.indigo.withValues(alpha: 0.12),
            blurRadius: ResponsiveHelper.sp(context, 28),
            offset: Offset(0, ResponsiveHelper.hp(context, 1.5)),
          ),
        ],
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Simpan password baru',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF172033),
                  fontSize: ResponsiveHelper.sp(context, 22),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
              TextFormField(
                controller: _passwordController,
                scrollPadding: fieldScrollPadding,
                obscureText: !_isPasswordVisible,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                validator: PasswordValidator.validate,
                decoration: InputDecoration(
                  labelText: 'Password baru',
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
              SizedBox(height: ResponsiveHelper.hp(context, 1.75)),
              TextFormField(
                controller: _confirmPasswordController,
                scrollPadding: fieldScrollPadding,
                obscureText: !_isConfirmPasswordVisible,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                validator: _validateConfirmPassword,
                onFieldSubmitted: (_) => _savePassword(),
                decoration: InputDecoration(
                  labelText: 'Ulangi password baru',
                  prefixIcon: const Icon(Icons.verified_user_outlined),
                  suffixIcon: IconButton(
                    tooltip: _isConfirmPasswordVisible
                        ? 'Sembunyikan Password'
                        : 'Tampilkan Password',
                    onPressed: () => setState(() {
                      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                    }),
                    icon: Icon(
                      _isConfirmPasswordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
              _actionButton(
                context,
                label: _isSubmitting ? 'Menyimpan...' : 'Simpan password baru',
                icon: Icons.check_rounded,
                isLoading: _isSubmitting,
                onPressed: _savePassword,
              ),
              SizedBox(height: ResponsiveHelper.hp(context, 1.5)),
              OutlinedButton(
                onPressed: isBusy ? null : _cancelReset,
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
                  _isCancelling ? 'Membatalkan...' : 'Batal',
                  style: TextStyle(
                    color: AppColors.blue,
                    fontSize: ResponsiveHelper.sp(context, 14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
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
          onTap: isLoading || _isCancelling ? null : onPressed,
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
                  )
                else
                  Icon(icon, color: Colors.white),
                SizedBox(width: ResponsiveHelper.wp(context, 2)),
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
