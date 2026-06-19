import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/features/home_screen/domain/home_bloc/home_bloc.dart';
import 'package:paytrack/features/home_screen/domain/home_bloc/home_event.dart';
import 'package:paytrack/features/home_screen/presentation/page/homescreen.dart';
import 'package:paytrack/features/receipt_screen/domain/receipt_list_bloc/receipt_list_bloc.dart';
import 'package:paytrack/features/receipt_screen/domain/receipt_list_bloc/receipt_list_event.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/receipt_screen.dart';
import 'package:paytrack/features/setting_screen/domain/settings_bloc/settings_bloc.dart';
import 'package:paytrack/features/setting_screen/domain/settings_bloc/settings_event.dart';
import 'package:paytrack/features/setting_screen/presentation/page/setting_screen.dart';

import '../widgets/home_shell_widgets/navbar.dart';

class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _currentIndex = 0;

  void _goToReceipts() => setState(() => _currentIndex = 1);

  void _onReceiptSaved(BuildContext blocContext) {
    blocContext.read<HomeBloc>().add(const HomeRefresh());
    blocContext.read<ReceiptListBloc>().add(const ReceiptListRefresh());
    blocContext.read<SettingsBloc>().add(const SettingsRefresh());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => HomeBloc()..add(const HomeStarted()),
        ),
        BlocProvider(
          create: (_) => ReceiptListBloc()..add(const ReceiptListStarted()),
        ),
        BlocProvider(
          create: (_) => SettingsBloc()..add(const SettingsStarted()),
        ),
      ],
      child: Builder(
        builder: (blocContext) {
          final screens = [
            Homescreen(
              onViewAllReceipts: _goToReceipts,
              onReceiptSaved: () => _onReceiptSaved(blocContext),
            ),
            ReceiptScreen(
              onReceiptSaved: () => _onReceiptSaved(blocContext),
            ),
            SettingScreen(
              onBusinessUpdated: () {
                blocContext.read<HomeBloc>().add(const HomeRefresh());
                blocContext.read<SettingsBloc>().add(const SettingsRefresh());
              },
            ),
          ];

          return Scaffold(
            backgroundColor: AppColors.lightGray,
            extendBody: true,
            body: IndexedStack(index: _currentIndex, children: screens),
            bottomNavigationBar: CustomBottomNavBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                if (index == 0) {
                  blocContext.read<HomeBloc>().add(const HomeRefresh());
                }
                if (index == 2) {
                  blocContext.read<SettingsBloc>().add(const SettingsRefresh());
                }
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
          );
        },
      ),
    );
  }
}
