import 'package:flutter/material.dart';
import '../../../../data/services/auth_service.dart';
import '../../administrator/approval_hierarchy/views/approval_hierarchy.dart';
import '../../administrator/define_leave_type/views/define_leave_type_screen.dart';
import '../../administrator/leave_policy/views/leave_policy_screen.dart';
import '../../administrator/user_information/views/user_information_screen.dart';
import '../../e_request/expense_claim/views/expense_claim_screen.dart';
import '../../e_request/expense_claim_report/views/expense_claim_report_screen.dart';
import '../../e_request/onside_report/views/onside_report_screen.dart';
import '../../e_request/onside_request/views/onside_request_screen.dart';
import '../../help_desk/about_us/views/about_us_screen.dart';
import '../../help_desk/faq/views/faq_screen.dart';
import '../../help_desk/knowledge/views/knowledge_screen.dart';
import '../../home/views/home_screen.dart';
import '../../leave/leave_decision/views/leave_decision_screen.dart';
import '../../leave/leave_request/views/leave_request_screen.dart';
import '../../leave/leave_status/views/leave_status_screen.dart';
import '../../login/views/login_screen.dart';
import '../../reports/forecast_activities/views/forecast_activities_screen.dart';
import '../../reports/leave_balance/views/leave_balance_screen.dart';
import '../../reports/leave_history/views/leave_history_screen.dart';

class DrawerMenuPage extends StatefulWidget {
  const DrawerMenuPage({
    Key? key,
    required this.drawerMenu,
    required this.onClose,
    required this.onNavigate,
    this.activePage,
    this.userName,        // ← add
    this.userPosition,
  }) : super(key: key);

  final Widget drawerMenu;
  final VoidCallback onClose;
  final void Function(Widget page) onNavigate;
  final String? activePage;
  final String? userName;       // ← add
  final String? userPosition;   // ← add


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

  // Add these state variables
  String _userName = 'User Name';
  String _userPosition = 'Position';

  @override
  void initState1() {
    super.initState();
    _activePage = widget.activePage;
    _loadUserInfo(); // ← add this

    // ... existing auto-open logic stays the same
  }

  Future<void> _loadUserInfo() async {
    final data = await AuthService.getUserInfo();
    if (mounted) {
      setState(() {
        _userName = data['UserName'] ?? 'User Name';
        _userPosition = data['Position'] ?? 'Position';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserInfo(); // ← load user info
    _activePage = widget.activePage;

    // Auto-open the parent section if a sub-item is active
    const eRequestPages = ['Onside Request', 'Onside Report', 'Expense Claim', 'Expense Claim Report'];
    const leavePages = ['Leave Request', 'Leave Status', 'Leave Decision'];
    const reportPages = ['Forecast Activities', 'Leave Balance', 'Leave History'];
    const adminPages = ['Approval Hierarchy','Define Leave Type', 'User Information', 'Leave Policy'];
    const helpPages = ['About Us', 'FAQ', 'Knowledge'];

    if (eRequestPages.contains(_activePage)) _eRequestOpen = true;
    if (leavePages.contains(_activePage)) _leaveOpen = true;
    if (reportPages.contains(_activePage)) _reportsOpen = true;
    if (adminPages.contains(_activePage)) _adminOpen = true;
    if (helpPages.contains(_activePage)) _helpdeskOpen = true;
  }

  void _navigate(String pageLabel, Widget page) {
    widget.onClose();
    Future.microtask(() => widget.onNavigate(page));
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
              onTap: widget.onClose,
              child: Container(color: Colors.black.withAlpha(102)),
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
                          color: Colors.white.withAlpha(51),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withAlpha(128), width: 1.5),
                        ),
                        child: const Icon(Icons.person_rounded, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_userName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(_userPosition, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                      const Spacer(),
                      Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            widget.onClose();
                          },
                          hoverColor: Colors.white.withAlpha(76),
                          splashColor: Colors.white.withAlpha(51),
                          highlightColor: Colors.white.withAlpha(38),
                          child: Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(38),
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
                          onTap: () => widget.onClose(),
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
                            _MenuItem(label: 'Onside Request', onTap: () => _navigate('Onside Request', OnsideRequestPage())),
                            _MenuItem(label: 'Onside Report', onTap: () => _navigate('Onside Report', OnsideReportPage())),
                            _MenuItem(label: 'Expense Claim', onTap: () => _navigate('Expense Claim', ExpenseClaimPage())),
                            _MenuItem(label: 'Expense Claim Report', onTap: () => _navigate('Expense Claim Report', ExpenseClaimReportPage())),
                          ],
                        ),

                        // ── Leave ──
                        _buildDropdownItem(
                          icon: Icons.calendar_today_outlined,
                          label: 'Leave',
                          isOpen: _leaveOpen,
                          onTap: () => setState(() => _leaveOpen = !_leaveOpen),
                          children: [
                            _MenuItem(label: 'Leave Request', onTap: () => _navigate('Leave Request', LeaveRequestPage())),
                            _MenuItem(label: 'Leave Status', onTap: () => _navigate('Leave Status', LeaveStatusPage())),
                            _MenuItem(label: 'Leave Decision', onTap: () => _navigate('Leave Decision', LeaveDecisionPage())),
                          ],
                        ),

                        // ── Reports ──
                        _buildDropdownItem(
                          icon: Icons.bar_chart_rounded,
                          label: 'Reports',
                          isOpen: _reportsOpen,
                          onTap: () => setState(() => _reportsOpen = !_reportsOpen),
                          children: [
                            _MenuItem(label: 'Forecast Activities', onTap: () => _navigate('Forecast Activities', ForecastActivitiesPage())),
                            _MenuItem(label: 'Leave Balance', onTap: () => _navigate('Leave Balance', LeaveBalancePage())),
                            _MenuItem(label: 'Leave History', onTap: () => _navigate('Leave History', LeaveHistoryPage())),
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
                            _MenuItem(label: 'Approval Hierarchy', onTap: () => _navigate('Approval Hierarchy', ApprovalHierarchyPage())),
                            _MenuItem(label: 'Define Leave Type', onTap: () => _navigate('Define Leave Type', DefineLeaveTypePage())),
                            _MenuItem(label: 'User Information', onTap: () => _navigate('User Information', UserInformationPage())),
                            _MenuItem(label: 'Leave Policy', onTap: () => _navigate('Leave Policy', LeavePolicyPage())),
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
                            _MenuItem(label: 'About Us', onTap: () => _navigate('About Us', AboutUsPage())),
                            _MenuItem(label: 'FAQ', onTap: () => _navigate('FAQ', FaqPage())),
                            _MenuItem(label: 'Knowledge', onTap: () => _navigate('Knowledge', KnowledgePage())),
                          ],
                        ),

                        const SizedBox(height: 16),
                        const Divider(indent: 16, endIndent: 16, height: 1, color: Color(0xFFDDDDDD)),
                        const SizedBox(height: 12),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (context) => const LoginPage()),
                                    (route) => false, // remove all previous routes
                              );
                            },
                            icon: const Icon(Icons.logout_rounded, color: Colors.red, size: 17),
                            label: const Text(
                              'Log Out',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red, width: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              backgroundColor: Colors.white,
                            ).copyWith(
                              overlayColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.pressed)) {
                                  return Colors.red.withAlpha(31);
                                }
                                return Colors.red.withAlpha(15);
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
        splashColor: primaryBlue.withAlpha(31),
        highlightColor: primaryBlue.withAlpha(20),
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
                    color: isActive ? primaryBlue : primaryBlue.withAlpha(128),
                    shape: BoxShape.circle,
                  ),
                )
              else if (icon != null)
                Icon(icon, color: isActive ? primaryBlue : primaryBlue.withAlpha(153), size: 21),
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
            splashColor: primaryBlue.withAlpha(31),
            highlightColor: primaryBlue.withAlpha(20),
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
                        color: isParentActive ? primaryBlue : primaryBlue.withAlpha(128),
                        shape: BoxShape.circle,
                      ),
                    )
                  else if (icon != null)
                    Icon(icon, color: isParentActive ? primaryBlue : primaryBlue.withAlpha(153), size: 21),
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
                    splashColor: primaryBlue.withAlpha(31),
                    highlightColor: primaryBlue.withAlpha(20),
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
                              color: isActive ? primaryBlue : primaryBlue.withAlpha(153),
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