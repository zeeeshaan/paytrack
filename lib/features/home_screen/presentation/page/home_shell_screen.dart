import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/home_screen/presentation/page/homescreen.dart';

import '../../../receipt_screen/presentation/page/receipt_screen.dart';
import '../../../setting_screen/presentation/page/setting_screen.dart';
import '../widgets/home_shell_widgets/navbar.dart';

class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _currentIndex = 0;

  void _goToReceipts() => setState(() => _currentIndex = 1);

  @override
  Widget build(BuildContext context) {
    final screens = [
      Homescreen(onViewAllReceipts: _goToReceipts),
      const ReceiptScreen(),
      const SettingScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.white,
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
