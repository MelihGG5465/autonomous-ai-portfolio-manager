import 'package:flutter/material.dart';

import 'controllers/currency_controller.dart';
import 'core/theme/app_theme.dart';
import 'shell/main_shell.dart';


class AutonomousAIPortfolioManager
    extends StatefulWidget {
  const AutonomousAIPortfolioManager({
    super.key,
  });

  @override
  State<AutonomousAIPortfolioManager>
      createState() =>
          _AutonomousAIPortfolioManagerState();
}


class _AutonomousAIPortfolioManagerState
    extends State<
        AutonomousAIPortfolioManager
    > {

  @override
  void initState() {
    super.initState();

    CurrencyController.instance
        .loadRates();
  }


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title:
          'Autonomous AI Portfolio Manager',

      debugShowCheckedModeBanner:
          false,

      theme:
          AppTheme.darkTheme,

      home:
          const MainShell(),
    );
  }
}