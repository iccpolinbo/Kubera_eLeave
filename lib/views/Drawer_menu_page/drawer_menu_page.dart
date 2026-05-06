import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/administrator/define_leave_type_page/define_leave_type_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/administrator/leave_policy_page/leave_policy_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/administrator/user_infomation_page/user_information_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/help_desk/about_us_page/about_us_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/help_desk/faq_page/faq_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/help_desk/knowledge/knowledge_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/leave/leave_decicsion_page/leave_decision_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/leave/leave_request_page/leave_request_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/leave/leave_status_page/leave_status_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/reports/forcast_activities_page/forcast_activities_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/reports/leave_balance_page/leave_balance_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/reports/leave_history_page/leave_history_page.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import 'e_request/expense_claim_page/expense_claim_page.dart';
import 'e_request/expense_claim_report_page/expense_claim_report_page.dart';
import 'e_request/onside_report_page/onside_report_page.dart';
import 'e_request/onside_request_page/onside_request_page.dart';

class DrawerMenuPage extends StatefulWidget {
  const DrawerMenuPage({
    Key? key,
    required this.drawerMenu,
    required Null Function() onClose,
    this.activePage,                          // ← pass the current page name
  }) : super(key: key);

  final Widget drawerMenu;
  final String? activePage;                   // ← e.g. 'Home', 'Leave Request', etc.

  @override
  State<DrawerMenuPage> createState() => _DrawerMenuPageState();
}

class _DrawerMenuPageState extends State<DrawerMenuPage> {
  static const Color primaryBlue = Color(0xFF0099CB);
  static const Color cardGray = Color(0xFFF5F5F5);
  static const Color hoverColor = Color(0xFFEEF7FB);
  static const Color activeColor = Color(0xFFD6F0FA);   // ← active background
  static const Color activeBorder = Color(0xFF0099CB);  // ← active left border

  bool _eRequestOpen = false;
  bool _leaveOpen = false;
  bool _reportsOpen = false;
  bool _adminOpen = false;
  late bool _helpdeskOpen = false;

  String? _activePage;

  @override
  void initState() {
    super.initState();
    _activePage = widget.activePage;

    // Auto-open the parent section if a sub-item is active
    const eRequestPages = ['Onside Request', 'Onside Report', 'Expense Claim', 'Expense Claim Report'];
    const leavePages = ['Leave Request', 'Leave Status', 'Leave Decision'];
    const reportPages = ['Forecast Activities', 'Leave Balance', 'Leave History'];
    const adminPages = ['Define Leave Type', 'User Information', 'Leave Policy'];
    const helpPages = ['About Us', 'FAQ', 'Knowledge'];

    if (eRequestPages.contains(_activePage)) _eRequestOpen = true;
    if (leavePages.contains(_activePage)) _leaveOpen = true;
    if (reportPages.contains(_activePage)) _reportsOpen = true;
    if (adminPages.contains(_activePage)) _adminOpen = true;
    if (helpPages.contains(_activePage)) _helpdeskOpen = true;
  }

  void _navigate(BuildContext context, String pageLabel, Widget page) {
    setState(() => _activePage = pageLabel);
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Right dim overlay
          Positioned(
            left: screenWidth * 0.80,
            top: 0, right: 0, bottom: 0,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(color: Colors.black.withOpacity(0.4)),
            ),
          ),

          // Drawer panel
          Positioned(
            left: 0, top: 0, bottom: 0,
            width: screenWidth * 0.80,
            child: Column(
              children: [
                // Blue Header
                Container(
                  decoration: const BoxDecoration(
                    color: primaryBlue,
                    borderRadius: BorderRadius.only(topRight: Radius.circular(24)),
                  ),
                  padding: const EdgeInsets.only(top: 52, left: 16, right: 16, bottom: 20),
                  child: Row(
                    children: [
                      Container(
                        width: 52, height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.5), width: 1.5),
                        ),
                        child: const Icon(Icons.person_rounded, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('User Name', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                          SizedBox(height: 2),
                          Text('Position', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                      const Spacer(),
                      Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => HomePage()));
                          },
                          hoverColor: Colors.white.withOpacity(0.3),
                          splashColor: Colors.white.withOpacity(0.2),
                          highlightColor: Colors.white.withOpacity(0.15),
                          child: Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Menu Body
                Expanded(
                  child: Container(
                    color: cardGray,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      children: [
                        _buildMenuItem(
                          icon: Icons.home_rounded,
                          label: 'Home',
                          onTap: () => _navigate(context, 'Home', HomePage()),
                        ),

                        const Padding(
                          padding: EdgeInsets.only(left: 16, top: 10, bottom: 2),
                          child: Text('MENU', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.black38, letterSpacing: 1.2)),
                        ),

                        // ── E-Request ──
                        _buildDropdownItem(
                          icon: Icons.laptop_outlined,
                          label: 'E-Request',
                          isOpen: _eRequestOpen,
                          onTap: () => setState(() => _eRequestOpen = !_eRequestOpen),
                          children: [
                            _MenuItem(label: 'Onside Request', onTap: () => _navigate(context, 'Onside Request', OnsideRequestPage())),
                            _MenuItem(label: 'Onside Report', onTap: () => _navigate(context, 'Onside Report', OnsideReportPage())),
                            _MenuItem(label: 'Expense Claim', onTap: () => _navigate(context, 'Expense Claim', ExpenseClaimRequestPage())),
                            _MenuItem(label: 'Expense Claim Report', onTap: () => _navigate(context, 'Expense Claim Report', ExpenseClaimReportPage())),
                          ],
                        ),

                        // ── Leave ──
                        _buildDropdownItem(
                          icon: Icons.calendar_today_outlined,
                          label: 'Leave',
                          isOpen: _leaveOpen,
                          onTap: () => setState(() => _leaveOpen = !_leaveOpen),
                          children: [
                            _MenuItem(label: 'Leave Request', onTap: () => _navigate(context, 'Leave Request', LeaveRequestPage())),
                            _MenuItem(label: 'Leave Status', onTap: () => _navigate(context, 'Leave Status', LeaveStatusPage())),
                            _MenuItem(label: 'Leave Decision', onTap: () => _navigate(context, 'Leave Decision', LeaveDecisionPage())),
                          ],
                        ),

                        // ── Reports ──
                        _buildDropdownItem(
                          icon: Icons.bar_chart_rounded,
                          label: 'Reports',
                          isOpen: _reportsOpen,
                          onTap: () => setState(() => _reportsOpen = !_reportsOpen),
                          children: [
                            _MenuItem(label: 'Forecast Activities', onTap: () => _navigate(context, 'Forecast Activities', ForecastActivitiesPage())),
                            _MenuItem(label: 'Leave Balance', onTap: () => _navigate(context, 'Leave Balance', LeaveBalancePage())),
                            _MenuItem(label: 'Leave History', onTap: () => _navigate(context, 'Leave History', LeaveHistoryPage())),
                          ],
                        ),

                        // ── Administrator ──
                        _buildDropdownItem(
                          icon: null,
                          label: 'Administrator',
                          isOpen: _adminOpen,
                          onTap: () => setState(() => _adminOpen = !_adminOpen),
                          useCircleIcon: true,
                          children: [
                            _MenuItem(label: 'Define Leave Type', onTap: () => _navigate(context, 'Define Leave Type', DefineLeaveTypePage())),
                            _MenuItem(label: 'User Information', onTap: () => _navigate(context, 'User Information', UserInformationPage())),
                            _MenuItem(label: 'Leave Policy', onTap: () => _navigate(context, 'Leave Policy', LeavePolicyPage())),
                          ],
                        ),

                        // ── Help Desk ──
                        _buildDropdownItem(
                          icon: null,
                          label: 'Help Desk',
                          isOpen: _helpdeskOpen,
                          onTap: () => setState(() => _helpdeskOpen = !_helpdeskOpen),
                          useCircleIcon: true,
                          children: [
                            _MenuItem(label: 'About Us', onTap: () => _navigate(context, 'About Us', AboutUsPage())),
                            _MenuItem(label: 'FAQ', onTap: () => _navigate(context, 'FAQ', FaqPage())),
                            _MenuItem(label: 'Knowledge', onTap: () => _navigate(context, 'Knowledge', KnowledgePage())),
                          ],
                        ),

                        const SizedBox(height: 16),
                        const Divider(indent: 16, endIndent: 16, height: 1, color: Color(0xFFDDDDDD)),
                        const SizedBox(height: 12),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                            icon: const Icon(Icons.logout_rounded, color: Colors.red, size: 17),
                            label: const Text('Log Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 14)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red, width: 1),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              backgroundColor: Colors.white,
                            ).copyWith(
                              overlayColor: MaterialStateProperty.resolveWith((states) {
                                if (states.contains(MaterialState.pressed)) return Colors.red.withOpacity(0.12);
                                return Colors.red.withOpacity(0.06);
                              }),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData? icon,
    required String label,
    required VoidCallback onTap,
    bool useCircleIcon = false,
  }) {
    final isActive = _activePage == label;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: hoverColor,
        splashColor: primaryBlue.withOpacity(0.12),
        highlightColor: primaryBlue.withOpacity(0.08),
        child: Container(
          decoration: BoxDecoration(
            color: isActive ? activeColor : Colors.transparent,
            border: isActive
                ? const Border(left: BorderSide(color: activeBorder, width: 3))
                : null,
          ),
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
          child: Row(
            children: [
              if (useCircleIcon)
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(
                    color: isActive ? primaryBlue : primaryBlue.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                )
              else if (icon != null)
                Icon(icon, color: isActive ? primaryBlue : primaryBlue.withOpacity(0.6), size: 21),
              const SizedBox(width: 14),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? primaryBlue : const Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownItem({
    required IconData? icon,
    required String label,
    required bool isOpen,
    required VoidCallback onTap,
    required List<_MenuItem> children,
    bool useCircleIcon = false,
  }) {
    // parent is "active" if any of its children is the active page
    final isParentActive = children.any((c) => c.label == _activePage);

    return Column(
      children: [
        Material(
          color: isOpen ? Colors.white : Colors.transparent,
          child: InkWell(
            onTap: onTap,
            hoverColor: hoverColor,
            splashColor: primaryBlue.withOpacity(0.12),
            highlightColor: primaryBlue.withOpacity(0.08),
            child: Container(
              decoration: BoxDecoration(
                border: isParentActive && !isOpen
                    ? const Border(left: BorderSide(color: activeBorder, width: 3))
                    : null,
              ),
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
              child: Row(
                children: [
                  if (useCircleIcon)
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: isParentActive ? primaryBlue : primaryBlue.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                    )
                  else if (icon != null)
                    Icon(icon, color: isParentActive ? primaryBlue : primaryBlue.withOpacity(0.6), size: 21),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isParentActive ? FontWeight.w600 : FontWeight.w500,
                        color: isParentActive ? primaryBlue : const Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black45, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Container(
            color: Colors.white,
            child: Column(
              children: children.map((item) {
                final isActive = _activePage == item.label;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: item.onTap,
                    hoverColor: hoverColor,
                    splashColor: primaryBlue.withOpacity(0.12),
                    highlightColor: primaryBlue.withOpacity(0.08),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isActive ? activeColor : Colors.transparent,
                        border: isActive
                            ? const Border(left: BorderSide(color: activeBorder, width: 3))
                            : null,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Row(
                        children: [
                          const SizedBox(width: 52),
                          Container(
                            width: 4, height: 4,
                            decoration: BoxDecoration(
                              color: isActive ? primaryBlue : primaryBlue.withOpacity(0.6),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                              color: isActive ? primaryBlue : const Color(0xFF555555),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          crossFadeState: isOpen ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
  }
}

class _MenuItem {
  final String label;
  final VoidCallback onTap;
  const _MenuItem({required this.label, required this.onTap});
}