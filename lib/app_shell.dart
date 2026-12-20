import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'features/calculation/screens/calculation_screen.dart';
import 'features/exhibition/screens/exhibition_screen.dart';
import 'features/management/screens/management_screen.dart';
import 'features/simulator/screens/simulator_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  static const _titles = ['نمایشگاه', 'مدیریت', 'محاسبه', 'شبیه‌ساز'];
  static const _screens = [
    ExhibitionScreen(),
    ManagementScreen(),
    CalculationScreen(),
    SimulatorScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: AppConstants.textDirection,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final content = Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: IndexedStack(index: _selectedIndex, children: _screens),
            ),
          );
          return Scaffold(
            appBar: AppBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.grid_view_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('آوا سرام'),
                  const SizedBox(width: 16),
                  Text(
                    _titles[_selectedIndex],
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            body: wide
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: (index) =>
                            setState(() => _selectedIndex = index),
                        labelType: NavigationRailLabelType.all,
                        destinations: const [
                          NavigationRailDestination(
                            icon: Icon(Icons.storefront_outlined),
                            selectedIcon: Icon(Icons.storefront),
                            label: Text('نمایشگاه'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.inventory_2_outlined),
                            selectedIcon: Icon(Icons.inventory_2),
                            label: Text('مدیریت'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.calculate_outlined),
                            selectedIcon: Icon(Icons.calculate),
                            label: Text('محاسبه'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.view_in_ar_outlined),
                            selectedIcon: Icon(Icons.view_in_ar),
                            label: Text('شبیه‌ساز'),
                          ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: content),
                    ],
                  )
                : content,
            bottomNavigationBar: wide
                ? null
                : NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) =>
                        setState(() => _selectedIndex = index),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.storefront_outlined),
                        selectedIcon: Icon(Icons.storefront),
                        label: 'نمایشگاه',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.inventory_2_outlined),
                        selectedIcon: Icon(Icons.inventory_2),
                        label: 'مدیریت',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.calculate_outlined),
                        selectedIcon: Icon(Icons.calculate),
                        label: 'محاسبه',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.view_in_ar_outlined),
                        selectedIcon: Icon(Icons.view_in_ar),
                        label: 'شبیه‌ساز',
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
