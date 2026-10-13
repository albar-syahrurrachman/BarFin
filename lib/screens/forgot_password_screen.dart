import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:albarfin_ai/helpers/responsive_helper.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const _blue = Color(0xFF3B82F6);
  static const _indigo = Color(0xFF4F46E5);

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSending = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSending = true);

    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        _emailController.text.trim(),
      );
      if (mounted) setState(() => _emailSent = true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardMargin = ResponsiveHelper.cardHorizontalMargin(context);
    final contentWidth = ResponsiveHelper.maxContentWidth(context);
    final fieldScrollPadding = EdgeInsets.symmetric(
      vertical: ResponsiveHelper.hp(context, 2),
    );
    final verticalPadding = ResponsiveHelper.hp(context, 2.75);
    const overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: Text(
            'Lupa Password',
            style: TextStyle(fontSize: ResponsiveHelper.sp(context, 20)),
          ),
          backgroundColor: const Color(0xFFF8FAFC),
          systemOverlayStyle: overlayStyle,
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.symmetric(horizontal: cardMargin),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: verticalPadding),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: contentWidth),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _emailSent
                              ? _successView(context)
                              : _requestForm(
                                  context,
                                  fieldScrollPadding: fieldScrollPadding,
                                ),
                          SizedBox(height: ResponsiveHelper.hp(context, 3)),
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
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _requestForm(
    BuildContext context, {
    required EdgeInsets fieldScrollPadding,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Image.asset(
          'assets/images/forgot_password_illustration.png',
          height:
              ResponsiveHelper.hp(context, 20).clamp(132.0, 160.0).toDouble(),
          fit: BoxFit.contain,
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 1.5)),
        _iconBadge(context, Icons.mark_email_read_outlined),
        SizedBox(height: ResponsiveHelper.hp(context, 3)),
        Text(
          'Atur ulang password',
          style: TextStyle(
            color: const Color(0xFF172033),
            fontSize: ResponsiveHelper.sp(context, 23),
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 1)),
        Text(
          'Masukkan email akunmu. Kami akan mengirimkan tautan untuk mengatur ulang password.',
          style: TextStyle(
            color: const Color(0xFF64748B),
            fontSize: ResponsiveHelper.sp(context, 14),
            height: 1.5,
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 3)),
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _emailController,
            scrollPadding: fieldScrollPadding,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) return 'Masukkan alamat email';
              if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
                return 'Format email belum valid';
              }
              return null;
            },
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.mail_outline),
            ),
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
        _primaryButton(
          context,
          label: 'Kirim tautan reset',
          icon: Icons.send_outlined,
          isLoading: _isSending,
          onPressed: _sendResetEmail,
        ),
      ],
    );
  }

  Widget _successView(BuildContext context) {
    return Column(
      children: [
        _iconBadge(context, Icons.mark_email_read_outlined),
        SizedBox(height: ResponsiveHelper.hp(context, 3)),
        Text(
          'Periksa emailmu',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF172033),
            fontSize: ResponsiveHelper.sp(context, 23),
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 1)),
        Text(
          'Jika ${_emailController.text.trim()} terdaftar, tautan reset akan segera dikirim.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF64748B),
            fontSize: ResponsiveHelper.sp(context, 14),
            height: 1.5,
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 3)),
        _primaryButton(
          context,
          label: 'Kembali ke login',
          icon: Icons.arrow_back_rounded,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _iconBadge(BuildContext context, IconData icon) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: ResponsiveHelper.wp(context, 17).clamp(56.0, 68.0).toDouble(),
        height: ResponsiveHelper.wp(context, 17).clamp(56.0, 68.0).toDouble(),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [_blue, _indigo]),
          borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 18)),
        ),
        child: Icon(icon,
            color: Colors.white, size: ResponsiveHelper.sp(context, 30)),
      ),
    );
  }

  Widget _primaryButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_blue, _indigo]),
        borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
        boxShadow: [
          BoxShadow(
            color: _indigo.withValues(alpha: 0.22),
            blurRadius: ResponsiveHelper.sp(context, 14),
            offset: Offset(0, ResponsiveHelper.hp(context, 0.75)),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: ResponsiveHelper.hp(context, 2),
            ),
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
                  Icon(icon, color: Colors.white),
                SizedBox(width: ResponsiveHelper.wp(context, 2.4)),
                Text(
                  isLoading ? 'Mengirim...' : label,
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
