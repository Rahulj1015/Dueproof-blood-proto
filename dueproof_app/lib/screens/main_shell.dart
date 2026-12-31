import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/app_labels.dart';
import 'due_list_screen.dart';
import 'add_due_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.state, required this.labels});

  final DueProofState state;
  final AppLabels labels;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final labels = AppLabels(widget.state.language);
    final pages = [
      DueListScreen(state: widget.state, labels: labels),
      AddDueScreen(state: widget.state, labels: labels),
      SettingsScreen(state: widget.state, labels: labels),
    ];
    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        height: 72,
        selectedIndex: index,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE7E3D8),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.list_alt_outlined),
            selectedIcon: const Icon(Icons.list_alt),
            label: labels.get('todayList'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_circle_outline),
            selectedIcon: const Icon(Icons.add_circle),
            label: labels.get('addDue'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: labels.get('settings'),
          ),
        ],
      ),
    );
  }
}
