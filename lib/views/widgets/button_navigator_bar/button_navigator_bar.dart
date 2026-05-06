import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/e_request/onside_report_page/onside_report_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/e_request/onside_request_page/onside_request_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/leave/leave_request_page/leave_request_page.dart';

import '../../home_page/home_page.dart';
import '../../profile_page/profile_page.dart';

class CustomBottomNav extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<CustomBottomNav> createState() => _CustomBottomNavState();
}

class _CustomBottomNavState extends State<CustomBottomNav> {
  static const Color _active = Color(0xFF29ABE2);
  static const Color _inactive = Color(0xFF9098B1);
  static const Color _activeBg = Color(0xFFE8F6FD);

  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.currentIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFECEFF3), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _item(icon: Icons.home_rounded,           index: 0, label: 'Home'),
          _item(icon: Icons.mail_outline_rounded,   index: 1, label: 'E-Request'),
          _item(icon: Icons.bar_chart_rounded,      index: 2, label: 'Reports'),
          _item(icon: Icons.person_outline_rounded, index: 3, label: 'Profile'),
        ],
      ),

    );
  }
  void _onItemTap(int index) {
    setState(() {
      var _current = index;
    });

    switch (index) {
      case 0:
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const HomePage()));
        break;

      case 1:
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const OnsideRequestPage()));
        break;

      case 2:
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const OnsideReportPage()));
        break;

      case 3:
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ProfilePage()));
        break;
    }
  }

  Widget _item({
    required IconData icon,
    required int index,
    required String label,
  }) {
    final isActive = index == _currentIndex;

    return GestureDetector(
      onTap: () {
        setState(() => _currentIndex = index);
        widget.onTap(index);
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 80,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isActive ? _activeBg : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isActive ? _active : _inactive,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? _active : _inactive,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}