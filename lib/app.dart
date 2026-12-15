import 'package:flutter/material.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/premium_background.dart';
import 'features/splash/presentation/views/splash_view.dart';
import 'features/splash/presentation/widgets/blocked_screen.dart';
import 'services/installation_sync_service.dart';

class SalaryApp extends StatefulWidget {
  const SalaryApp({super.key});

  @override
  State<SalaryApp> createState() => _SalaryAppState();
}

class _SalaryAppState extends State<SalaryApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      InstallationSyncService.sync();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        return ValueListenableBuilder<bool>(
          valueListenable: InstallationSyncService.isBlocked,
          builder: (context, blocked, _) => Directionality(
            textDirection: TextDirection.rtl,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const PremiumBackground(),
                child ?? const SizedBox.shrink(),
                if (blocked) const Positioned.fill(child: BlockedScreen()),
              ],
            ),
          ),
        );
      },
      home: const SplashView(),
    );
  }
}
