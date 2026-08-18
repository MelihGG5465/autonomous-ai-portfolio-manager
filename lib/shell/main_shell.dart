import 'package:flutter/material.dart';

import '../features/ai_decisions/ai_decisions_page.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/markets/markets_page.dart';
import '../features/portfolio/portfolio_page.dart';
import '../features/reports/reports_page.dart';
import '../features/settings/settings_page.dart';
import '../features/trades/trades_page.dart';
import '../widgets/app_sidebar.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

  final pages = const [
    DashboardPage(),
    PortfolioPage(),
    MarketsPage(),
    AIDecisionsPage(),
    TradesPage(),
    ReportsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            selectedIndex: selectedIndex,
            onSelected: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
          ),
          Expanded(
            child: IndexedStack(
              index: selectedIndex,
              children: pages,
            ),
          ),
        ],
      ),
    );
  }
}