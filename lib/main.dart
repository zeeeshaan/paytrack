import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/business/business_settings_store.dart';
import 'package:paytrack/core/config/supabase_config.dart';
import 'package:paytrack/core/services/auth/auth_recovery_handler.dart';
import 'package:paytrack/features/business_setup/data/repo/business_repository.dart';
import 'package:paytrack/features/authentication/presentation/page/reset_password_screen/reset_password_screen.dart';
import 'package:paytrack/core/receipt_mode/receipt_mode_store.dart';
import 'package:paytrack/features/setting_screen/data/repo/receipt_design_repository.dart';
import 'package:paytrack/features/splash_screen/presentation/page/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.clientKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );

  AuthRecoveryHandler.setup(rootNavigatorKey);

  // Load saved default receipt design when session exists.
  try {
    await ReceiptDesignRepository().loadAndApplyDefaultTemplate();
  } catch (_) {
    // Not logged in yet — splash/login flow will load preferences later.
  }

  try {
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      final business = await BusinessRepository().getBusinessProfile();
      BusinessSettingsStore.instance.apply(business);
      await ReceiptModeStore.instance.ensureLoaded();
    }
  } catch (_) {
    // Business profile loads again on home screen.
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void dispose() {
    AuthRecoveryHandler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: rootNavigatorKey,
      title: 'PayTrack',
      debugShowCheckedModeBanner: false,
      theme: AppColors.lightTheme,
      darkTheme: AppColors.darkTheme,
      themeMode: ThemeMode.dark,
      home: AuthRecoveryHandler.isRecoveryMode
          ? const ResetPasswordScreen()
          : const SplashScreen(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.noScaling,
          ),
          child: child!,
        );
      },
    );
  }
}
