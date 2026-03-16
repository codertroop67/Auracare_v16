import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const BottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    final logicalIndex = selectedIndex;

    final items = <Widget>[
      Icon(Icons.help_outline,
          size: 30.sp, color: logicalIndex == 0 ? Colors.amber : Colors.white),
      Icon(Icons.home,
          size: 30.sp, color: logicalIndex == 1 ? Colors.amber : Colors.white),
      Icon(Icons.settings,
          size: 30.sp, color: logicalIndex == 2 ? Colors.amber : Colors.white),
    ];

    final visualIndex = (logicalIndex >= 0 && logicalIndex < items.length) ? logicalIndex : 1;

    return CurvedNavigationBar(
      index: visualIndex,
      height: 60.0.h,
      items: items,
      color: Theme.of(context).bottomNavigationBarTheme.backgroundColor!,
      buttonBackgroundColor: Theme.of(context).bottomNavigationBarTheme.backgroundColor!,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      animationCurve: Curves.easeInOut,
      animationDuration: const Duration(milliseconds: 600),
      onTap: onItemTapped,
      letIndexChange: (index) => true,
    );
  }
}
