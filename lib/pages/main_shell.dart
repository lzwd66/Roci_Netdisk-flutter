import 'package:flutter/material.dart';

import 'package:net_disk/pages/file_list_page.dart';
import 'package:net_disk/pages/home_page.dart';
import 'package:net_disk/pages/profile_page.dart';

/// 应用主壳：底部导航 + 三个顶层页面。
/// 文件标签有自己的路由栈，进入子目录和切换标签时都保留底栏。
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _filesTabIndex = 1;

  final _filesNavigatorKey = GlobalKey<NavigatorState>();
  int _currentIndex = _filesTabIndex;

  @override
  Widget build(BuildContext context) {
    final isFilesTab = _currentIndex == _filesTabIndex;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const HomePage(),
          NavigatorPopHandler<void>(
            enabled: isFilesTab,
            onPopWithResult: (_) {
              if (isFilesTab) {
                _filesNavigatorKey.currentState?.maybePop();
              }
            },
            child: TickerMode(
              enabled: isFilesTab,
              child: Navigator(
                key: _filesNavigatorKey,
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => const FileListPage(),
                ),
              ),
            ),
          ),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Files',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
