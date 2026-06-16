import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/features/home_screen/presentation/page/home_shell_screen.dart';
import 'package:paytrack/features/splash_screen/presentation/page/splash_screen.dart';
// import 'package:paytrack/features/splash_screen/presentation/page/splash_screen.dart';
// import 'package:paytrack/features/business_setup/presentation/page/business_setup.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PayTrack',
      debugShowCheckedModeBanner: false,
      theme: AppColors.lightTheme,
      darkTheme: AppColors.darkTheme,
      themeMode: ThemeMode.dark,
      home: const HomeShellScreen(),

      // Optional: Add this for better Cupertino widget support
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.noScaling, // Prevents font scaling issues
          ),
          child: child!,
        );
      },
    );
  }
}