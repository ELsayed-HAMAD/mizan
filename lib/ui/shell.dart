import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../features/activity/activity_page.dart';
import '../features/budgets/budgets_page.dart';
import '../features/editor/transaction_editor.dart';
import '../features/goals/goals_page.dart';
import '../features/overview/overview_page.dart';
import '../features/settings/settings_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.donut_large_rounded),
      selectedIcon: Icon(Icons.donut_large_rounded),
      label: 'Overview',
    ),
    NavigationDestination(
      icon: Icon(Icons.receipt_long_rounded),
      selectedIcon: Icon(Icons.receipt_long_rounded),
      label: 'Activity',
    ),
    NavigationDestination(
      icon: Icon(Icons.savings_rounded),
      selectedIcon: Icon(Icons.savings_rounded),
      label: 'Budgets',
    ),
    NavigationDestination(
      icon: Icon(Icons.flag_rounded),
      selectedIcon: Icon(Icons.flag_rounded),
      label: 'Goals',
    ),
    NavigationDestination(
      icon: Icon(Icons.tune_rounded),
      selectedIcon: Icon(Icons.tune_rounded),
      label: 'Settings',
    ),
  ];

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pages = <Widget>[
      OverviewPage(
        onOpenBudgets: () => _goTo(2),
        onOpenGoals: () => _goTo(3),
        onOpenActivity: () => _goTo(1),
      ),
      const ActivityPage(),
      const BudgetsPage(),
      const GoalsPage(),
      const SettingsPage(),
    ];

    final content = IndexedStack(index: _index, children: pages);

    return Scaffold(
      body: wide
          ? Row(
              children: [
                _Rail(index: _index, onSelected: _goTo),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            )
          : content,
      floatingActionButton: _index >= 3
          ? null
          : FloatingActionButton(
              onPressed: () => showTransactionEditor(context),
              tooltip: 'Add transaction',
              child: const Icon(Icons.add_rounded, size: 28),
            ),
      bottomNavigationBar: wide
          ? null
          : Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.hairline)),
              ),
              child: NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: _goTo,
                destinations: _destinations,
              ),
            ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.index, required this.onSelected});

  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: NavigationRail(
        selectedIndex: index,
        onDestinationSelected: onSelected,
        extended: true,
        minExtendedWidth: 232,
        labelType: NavigationRailLabelType.none,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.accentSoft,
        useIndicator: true,
        leading: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Text(
                    'M',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text('Mizan', style: inter(18, weight: 700, letterSpacing: -0.3)),
            ],
          ),
        ),
        destinations: const [
          NavigationRailDestination(
            icon: Icon(Icons.donut_large_rounded),
            label: Text('Overview'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.receipt_long_rounded),
            label: Text('Activity'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.savings_rounded),
            label: Text('Budgets'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.flag_rounded),
            label: Text('Goals'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.tune_rounded),
            label: Text('Settings'),
          ),
        ],
      ),
    );
  }
}
