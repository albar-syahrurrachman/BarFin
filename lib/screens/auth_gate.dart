import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:albarfin_ai/helpers/auth_error_mapper.dart';

import 'auth_screen.dart';
import 'home_screen.dart';
import 'reset_password_screen.dart';
import 'splash_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    @visibleForTesting this.authStateChanges,
    @visibleForTesting this.getCurrentSession,
  });

  @visibleForTesting
  final Stream<AuthState>? authStateChanges;

  @visibleForTesting
  final Session? Function()? getCurrentSession;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Session? _session;
  late final StreamSubscription<AuthState> _authSubscription;
  bool _showSplash = true;
  bool _isPasswordRecovery = false;
  bool _passwordResetCompleted = false;
  bool _showResetSuccessMessage = false;
  String? _pendingAuthErrorMessage;

  @override
  void initState() {
    super.initState();
    final authStateChanges = widget.authStateChanges ??
        Supabase.instance.client.auth.onAuthStateChange;
    _authSubscription = authStateChanges.listen(
      _handleAuthState,
      onError: _handleAuthError,
    );
    _resolveSessionAfterSplash();
  }

  void _handleAuthState(AuthState authState) {
    if (!mounted) return;
    final isPasswordRecovery =
        authState.event == AuthChangeEvent.passwordRecovery;
    setState(() {
      _session = authState.session;
      if (isPasswordRecovery) {
        _isPasswordRecovery = true;
      } else if (authState.event == AuthChangeEvent.signedOut) {
        _isPasswordRecovery = false;
        if (_passwordResetCompleted) {
          _showResetSuccessMessage = true;
          _passwordResetCompleted = false;
        }
      }
    });
    if (isPasswordRecovery) _closeRoutesForPasswordRecovery();
    _showPendingMessages();
  }

  void _closeRoutesForPasswordRecovery() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isPasswordRecovery) return;
      Navigator.maybeOf(context)?.popUntil((route) => route.isFirst);
    });
  }

  void _handleAuthError(Object error, StackTrace stackTrace) {
    if (!mounted) return;
    setState(() {
      _pendingAuthErrorMessage = AuthErrorMapper.messageFor(error);
    });
    _showPendingMessages();
  }

  void _markPasswordResetCompleted() {
    _passwordResetCompleted = true;
  }

  void _showPendingMessages() {
    if (_showSplash || _isPasswordRecovery) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _showSplash || _isPasswordRecovery) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;

      if (_showResetSuccessMessage) {
        _showResetSuccessMessage = false;
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Password berhasil diubah. Silakan masuk dengan password baru.',
            ),
          ),
        );
      }
      final errorMessage = _pendingAuthErrorMessage;
      if (errorMessage != null) {
        _pendingAuthErrorMessage = null;
        messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    });
  }

  Future<void> _resolveSessionAfterSplash() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    setState(() {
      _session = widget.getCurrentSession != null
          ? widget.getCurrentSession!()
          : Supabase.instance.client.auth.currentSession;
      _showSplash = false;
    });
    if (_isPasswordRecovery) _closeRoutesForPasswordRecovery();
    _showPendingMessages();
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) return const SplashScreen();
    if (_isPasswordRecovery) {
      return ResetPasswordScreen(
        onResetCompleted: _markPasswordResetCompleted,
      );
    }
    return _session == null ? const AuthScreen() : const HomeScreen();
  }
}
