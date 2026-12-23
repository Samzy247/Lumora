import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/soft.dart';
import '../../core/theme.dart';
import 'activity_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.receipt_long_outlined, Icons.receipt_long, 'Activity'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.c;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            HomeTab(onSeeAll: () => setState(() => _index = 1)),
            const ActivityTab(),
            const ProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 6, 22, 14),
          child: SoftBox(
            radius: 30,
            depth: 8,
            padding: const EdgeInsets.all(7),
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _index = i);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: i == _index
                              ? const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [LumoraColors.primaryLight, LumoraColors.primaryDeep],
                                )
                              : null,
                          boxShadow: i == _index
                              ? [BoxShadow(color: LumoraColors.primary.withOpacity(0.45), blurRadius: 14, offset: const Offset(0, 6))]
                              : null,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(i == _index ? _items[i].$2 : _items[i].$1,
                                size: 22, color: i == _index ? Colors.white : p.muted),
                            const SizedBox(height: 3),
                            Text(_items[i].$3,
                                style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: i == _index ? Colors.white : p.muted)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
