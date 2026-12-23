import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/providers/shell_tabs.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ShellDestination {
  const ShellDestination({required this.label, required this.icon, required this.selectedIcon, required this.page});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}

/// Kerangka bottom navigation. Halaman tab dibuat saat pertama dibuka agar tidak memuat semua data sekaligus.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.destinations});

  final List<ShellDestination> destinations;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final ShellTabs _tabs = ShellTabs();
  final Set<int> _visited = {0};

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ShellTabs>.value(
      value: _tabs,
      child: Consumer<ShellTabs>(
        builder: (context, tabs, _) {
          _visited.add(tabs.index);
          return Scaffold(
            body: IndexedStack(
              index: tabs.index,
              children: [
                for (var i = 0; i < widget.destinations.length; i++)
                  _visited.contains(i) ? widget.destinations[i].page : const SizedBox.shrink(),
              ],
            ),
            bottomNavigationBar: DecoratedBox(
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
              child: NavigationBar(
                selectedIndex: tabs.index,
                onDestinationSelected: tabs.go,
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                indicatorColor: AppColors.indigoSoft,
                elevation: 0,
                height: 66,
                destinations: [
                  for (final d in widget.destinations)
                    NavigationDestination(
                      icon: Icon(d.icon, color: AppColors.textSecondary),
                      selectedIcon: Icon(d.selectedIcon, color: AppColors.indigo),
                      label: d.label,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
