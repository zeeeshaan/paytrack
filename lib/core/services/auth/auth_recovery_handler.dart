import 'dart:async';

import 'package:flutter/material.dart';
import 'package:paytrack/features/authentication/presentation/page/reset_password_screen/reset_password_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Listens for Supabase password-recovery deep links and opens reset screen.
class AuthRecoveryHandler {
  AuthRecoveryHandler._();

  static bool isRecoveryMode = false;
  static StreamSubscription<AuthState>? _subscription;

  static void setup(GlobalKey<NavigatorState> navigatorKey) {
    _subscription?.cancel();

    _subscription =
        Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event != AuthChangeEvent.passwordRecovery) return;

      isRecoveryMode = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
          (route) => false,
        );
      });
    });
  }

  static void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }

  static void clearRecoveryMode() {
    isRecoveryMode = false;
  }
}
