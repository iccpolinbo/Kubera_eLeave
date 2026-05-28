import 'package:flutter/material.dart';

import '../../../../data/services/auth_service.dart';
import '../../../shared_widgets/button_navigator_bar.dart';
import '../../../shared_widgets/leave_calendar.dart';
import '../../../shared_widgets/profile_row.dart';
import '../../../shared_widgets/recent_activities.dart';
import '../../../shared_widgets/tab_bar.dart';
import '../../../shared_widgets/view_leave_policy.dart';
import '../../administrator/leave_policy/views/leave_policy_screen.dart';
import '../../body/views/body_screen.dart';
import '../../drawer_menu/views/drawer_menu_screen.dart';
import '../../e_request/onside_report/views/onside_report_screen.dart';
import '../../e_request/onside_request/views/onside_request_screen.dart';
import '../../leave/leave_request/views/leave_request_screen.dart';
import '../../leave/leave_status/views/leave_status_screen.dart';
import '../../notifications/views/notifications_screen.dart';
import '../../profile/views/profile_screen.dart';
import '../../reports/forecast_activities/views/forecast_activities_screen.dart';
import '../../reports/leave_balance/views/leave_balance_screen.dart';

// ─── Global tab switcher ──────────────────────────────────────────────────────
// Sub-pages call MainTabController.of(context)?.switchTab(index) to change
// tabs without pushing a new route.
// ─────────────────────────────────────────────────────────────────────────────
class MainTabController extends InheritedWidget {
  const MainTabController({
    super.key,
    required this.switchTab,
    required super.child,
  });

  final void Function(int index) switchTab;

  static MainTabController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MainTabController>();

  @override
  bool updateShouldNotify(MainTabController old) => false;
}

// ─── _DepthObserver ───────────────────────────────────────────────────────────
// Tracks route push/pop in a tab navigator and notifies the parent so the
// bottom nav bar can be shown/hidden accordingly.
// ─────────────────────────────────────────────────────────────────────────────
class _DepthObserver extends NavigatorObserver {
  _DepthObserver({required this.onDepthChanged});

  final VoidCallback onDepthChanged;

  @override
  void didPush(Route route, Route? previousRoute) => onDepthChanged();

  @override
  void didPop(Route route, Route? previousRoute) => onDepthChanged();

  @override
  void didRemove(Route route, Route? previousRoute) => onDepthChanged();

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) => onDepthChanged();
}

// ─── HomePage ─────────────────────────────────────────────────────────────────
// Persistent shell: IndexedStack keeps all 4 tabs alive.
// Each tab has its own NavigatorKey so internal pushes are isolated.
// The body NEVER reloads when switching tabs.
// ─────────────────────────────────────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  bool _openDrawer = false;
  bool _showBottomNav = true;

  // One navigator key per tab — isolates push/pop within each tab.
  final List<GlobalKey<NavigatorState>> _navKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  void _onNavDepthChanged() {
    final nav = _navKeys[_currentIndex].currentState;
    final atRoot = nav == null || !nav.canPop();
    if (atRoot != _showBottomNav) {
      setState(() => _showBottomNav = atRoot);
    }
  }

  void _switchTab(int index) {
    if (_currentIndex == index) {
      // Tap active tab → pop to root of that tab.
      _navKeys[index].currentState?.popUntil((r) => r.isFirst);
      WidgetsBinding.instance.addPostFrameCallback((_) => _onNavDepthChanged());
      return;
    }
    setState(() {
      _currentIndex = index;
      // Check depth of the tab we're switching to
      final nav = _navKeys[index].currentState;
      _showBottomNav = nav == null || !nav.canPop();
    });
  }

  // Android back: pop within current tab first, then go to tab 0, then exit.
  Future<bool> _onWillPop() async {
    final nav = _navKeys[_currentIndex].currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      WidgetsBinding.instance.addPostFrameCallback((_) => _onNavDepthChanged());
      return false;
    }
    if (_currentIndex != 0) {
      setState(() {
        _currentIndex = 0;
        _showBottomNav = true;
      });
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return MainTabController(
      switchTab: _switchTab,
      child: WillPopScope(
        onWillPop: _onWillPop,
        child: Stack(
          children: [
            // ── MAIN SCAFFOLD ──────────────────────────────────────────────
            Scaffold(
              resizeToAvoidBottomInset: false,
              backgroundColor: const Color(0xFF29ABE2),
              body: IndexedStack(
                index: _currentIndex,
                children: [
                  // Tab 0 – Home
                  _TabNavigator(
                    navigatorKey: _navKeys[0],
                    onDepthChanged: _onNavDepthChanged,
                    child: _HomeBodyWidget(
                      key: const ValueKey('home_body'),
                      onOpenDrawer: () =>
                          setState(() => _openDrawer = true),
                    ),
                  ),
                  // Tab 1 – E-Request
                  _TabNavigator(
                    navigatorKey: _navKeys[1],
                    onDepthChanged: _onNavDepthChanged,
                    child: OnsideRequestPage(),
                  ),
                  // Tab 2 – Reports
                  _TabNavigator(
                    navigatorKey: _navKeys[2],
                    onDepthChanged: _onNavDepthChanged,
                    child: OnsideReportPage(),
                  ),
                  // Tab 3 – Profile
                  _TabNavigator(
                    navigatorKey: _navKeys[3],
                    onDepthChanged: _onNavDepthChanged,
                    child: const ProfilePage(),
                  ),
                ],
              ),
              bottomNavigationBar: _showBottomNav
                  ? CustomBottomNav(
                      currentIndex: _currentIndex,
                      onTap: _switchTab,
                    )
                  : null,
            ),

            // ── DARK OVERLAY ───────────────────────────────────────────────
            if (_openDrawer)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => setState(() => _openDrawer = false),
                  child: Container(color: Colors.black.withAlpha(102)),
                ),
              ),

            // ── ANIMATED DRAWER ────────────────────────────────────────────
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              left: _openDrawer
                  ? 0
                  : -MediaQuery.of(context).size.width * 0.8,
              top: 0,
              bottom: 0,
              width: MediaQuery.of(context).size.width * 0.8,
              child: DrawerMenuPage(
                drawerMenu: const SizedBox(),
                onClose: () => setState(() => _openDrawer = false),
                onNavigate: (page) {
                  setState(() {
                    _openDrawer = false;
                    _currentIndex = 0; // always switch to Home tab when navigating from drawer
                    _showBottomNav = false; // sub-page is about to be pushed
                  });
                  // Pop any existing sub-pages in tab 0 first, then push new one
                  _navKeys[0].currentState?.popUntil((r) => r.isFirst);
                  _navKeys[0].currentState?.push(
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => page,
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── _TabNavigator ────────────────────────────────────────────────────────────
// Wraps each tab in its own Navigator so pushes/pops are isolated per tab.
// Uses StatefulWidget so the Navigator widget identity is stable across
// parent rebuilds — prevents GlobalKey conflicts.
// ─────────────────────────────────────────────────────────────────────────────
class _TabNavigator extends StatefulWidget {
  const _TabNavigator({
    required this.navigatorKey,
    required this.child,
    required this.onDepthChanged,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;
  final VoidCallback onDepthChanged;

  @override
  State<_TabNavigator> createState() => _TabNavigatorState();
}

class _TabNavigatorState extends State<_TabNavigator> {
  late final _DepthObserver _observer;

  @override
  void initState() {
    super.initState();
    _observer = _DepthObserver(onDepthChanged: widget.onDepthChanged);
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: widget.navigatorKey,
      observers: [_observer],
      onGenerateRoute: (_) =>
          MaterialPageRoute(builder: (_) => widget.child),
    );
  }
}

// ─── _HomeBodyWidget ──────────────────────────────────────────────────────────
// Home tab content. Kept alive via AutomaticKeepAliveClientMixin.
// ─────────────────────────────────────────────────────────────────────────────
class _HomeBodyWidget extends StatefulWidget {
  const _HomeBodyWidget({
    super.key,
    required this.onOpenDrawer,
  });

  final VoidCallback onOpenDrawer;

  @override
  State<_HomeBodyWidget> createState() => _HomeBodyWidgetState();
}

class _HomeBodyWidgetState extends State<_HomeBodyWidget>
    with AutomaticKeepAliveClientMixin {
  static const Color _blue = Color(0xFF29ABE2);

  int _selectedTab = 0;
  String _userName = '';
  String _position = '';
  bool _isLoading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final data = await AuthService.getUserInfo();
    if (mounted) {
      setState(() {
        _userName = data['UserName'] ?? 'User Name';
        _position = data['Position'] ?? 'Position';
        _isLoading = false;
      });
    }
  }

  Future<void> _push(Widget page) async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
    if (mounted) _loadUserInfo();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BodyPage(
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white, size: 26),
          onPressed: widget.onOpenDrawer,
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo_eleave.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'eLeave',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 21,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined,
              color: Colors.white, size: 26),
          onPressed: () => _push(const NotificationsPage()),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () => _push(const ProfilePage()),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const Icon(Icons.person,
                  color: Color(0xFF29ABE2), size: 22),
            ),
          ),
        ),
      ],
      child: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _blue))
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => _push(const ProfilePage()),
                child: ProfileRow(
                  blueColor: _blue,
                  userName: _userName,
                  position: _position,
                ),
              ),
              const SizedBox(height: 12),
              StatusTabsWidget(
                initialIndex: _selectedTab,
                onTabSelected: (i) => setState(() => _selectedTab = i),
                onLeaveBalanceTap: () => setState(() => _selectedTab = 0),
                onPendingTap: () => setState(() => _selectedTab = 1),
                onApprovedTap: () => setState(() => _selectedTab = 2),
                onRejectedTap: () => setState(() => _selectedTab = 3),
                onCanceledTap: () => setState(() => _selectedTab = 4),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: Colors.white,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 30),
              child: Column(
                children: [
                  _buildActiveCard(),
                  const SizedBox(height: 14),
                  RecentActivitiesCard(
                    blueColor: _blue,
                    onViewAllTap: () =>
                        _push(const ForecastActivitiesPage()),
                  ),
                  const SizedBox(height: 14),
                  ViewLeavePolicyButton(
                    buttonColor: _blue,
                    onPressed: () => _push(const LeavePolicyPage()),
                  ),
                  const SizedBox(height: 14),
                  LeaveCalendarCard(
                    primaryColor: _blue,
                    onViewAllTap: () {},
                    onDateTap: () {},
                    onSearchTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveCard() {
    switch (_selectedTab) {
      case 1: return _buildPendingCard();
      case 2: return _buildApprovedCard();
      case 3: return _buildRejectedCard();
      case 4: return _buildCanceledCard();
      default: return _buildLeaveBalanceCard();
    }
  }

  Widget _buildLeaveBalanceCard() {
    return Container(
      decoration: _cardDeco,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F6FD),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.account_balance_wallet, color: _blue, size: 16),
            ),
            const SizedBox(width: 8),
            const Text('Leave Balance',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
          ]),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(children: [
              Expanded(
                child: Column(children: [
                  const Text('0', style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 4),
                  const Text('Onside Support', style: TextStyle(color: _blue, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => _push(OnsideReportPage()),
                    style: _outlineStyle,
                    child: const Text('Details', style: TextStyle(color: Colors.black54, fontSize: 13)),
                  ),
                ]),
              ),
              const VerticalDivider(color: Color(0xFFEEEEEE), thickness: 1, width: 1),
              Expanded(
                child: Column(children: [
                  const Text('1', style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 4),
                  const Text('Leave Request', style: TextStyle(color: _blue, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => _push(const LeaveBalancePage()),
                    style: _outlineStyle,
                    child: const Text('Details', style: TextStyle(color: Colors.black54, fontSize: 13)),
                  ),
                ]),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingCard() {
    return Container(
      width: double.infinity,
      decoration: _cardDeco,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        _statusRow(Icons.pending_outlined, Colors.orange, const Color(0xFFFFF3E0), 'Pending'),
        const SizedBox(height: 10),
        const Text('0', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 4),
        _asOfText,
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          OutlinedButton.icon(
            onPressed: () => _push(const LeaveRequestPage()),
            icon: const Icon(Icons.add, size: 14, color: Colors.orange),
            label: const Text('New', style: TextStyle(color: Colors.orange, fontSize: 13)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              side: const BorderSide(color: Colors.orange),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(width: 50),
          OutlinedButton(
            onPressed: () => _push(const LeaveStatusPage()),
            style: _outlineStyle,
            child: const Text('Details', style: TextStyle(color: Colors.black54, fontSize: 13)),
          ),
        ]),
      ]),
    );
  }

  Widget _buildApprovedCard() => _simpleStatusCard(
    icon: Icons.check_circle, iconColor: Colors.green, iconBg: const Color(0xFFE8F5E9), label: 'Approved');

  Widget _buildRejectedCard() => _simpleStatusCard(
    icon: Icons.block_outlined, iconColor: Colors.red, iconBg: const Color(0xFFFFEBEE), label: 'Rejected');

  Widget _buildCanceledCard() => _simpleStatusCard(
    icon: Icons.cancel_outlined, iconColor: Colors.grey, iconBg: const Color(0xFFF5F5F5), label: 'Canceled');

  Widget _simpleStatusCard({required IconData icon, required Color iconColor, required Color iconBg, required String label}) {
    return Container(
      width: double.infinity,
      decoration: _cardDeco,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        _statusRow(icon, iconColor, iconBg, label),
        const SizedBox(height: 10),
        const Text('0', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 4),
        _asOfText,
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => _push(const LeaveStatusPage()),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: const BorderSide(color: Color(0xFFCCCCCC)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Details', style: TextStyle(color: Colors.black54, fontSize: 13)),
          ),
        ),
      ]),
    );
  }

  Widget _statusRow(IconData icon, Color iconColor, Color iconBg, String label) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 28, height: 28,
        decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(20)),
        child: Icon(icon, color: iconColor, size: 16),
      ),
      const SizedBox(width: 8),
      Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
    ]);
  }

  static const _asOfText = Text('As of Apr 2026',
      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF29ABE2)));

  static final _outlineStyle = OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
    side: const BorderSide(color: Color(0xFFCCCCCC)),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  BoxDecoration get _cardDeco => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(color: Colors.black.withAlpha(51), blurRadius: 8, spreadRadius: 0, offset: const Offset(0, 2)),
    ],
  );
}
