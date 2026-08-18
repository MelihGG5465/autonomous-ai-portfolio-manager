import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'shell/main_shell.dart';

class AutonomousAIPortfolioManager extends StatelessWidget {
  const AutonomousAIPortfolioManager({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Autonomous AI Portfolio Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainShell(),
    );
  }
}