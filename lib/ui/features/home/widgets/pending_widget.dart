// import 'package:flutter/material.dart';
// import 'package:kubera_eleave/services/auth_service.dart';  // ✅ add this
// import 'package:kubera_eleave/views/Drawer_menu_page/administrator/leave_policy_page/leave_policy_page.dart';
// import 'package:kubera_eleave/views/Drawer_menu_page/e_request/onside_report_page/onside_report_page.dart';
// import 'package:kubera_eleave/views/Drawer_menu_page/e_request/onside_request_page/onside_request_page.dart';
// import 'package:kubera_eleave/views/Drawer_menu_page/leave/leave_request_page/leave_request_page.dart';
// import 'package:kubera_eleave/views/Drawer_menu_page/leave/leave_status_page/leave_status_page.dart';
// import 'package:kubera_eleave/views/Drawer_menu_page/reports/forcast_activities_page/forcast_activities_page.dart';
// import 'package:kubera_eleave/views/home_page/home_page.dart';
// import 'package:kubera_eleave/views/home_page/rejected_page.dart';
// import 'package:kubera_eleave/views/profile_page/profile_page.dart';
// import '../widgets/leave_calendar/leave_calendar.dart';
// import '../widgets/profile_row/profile_row.dart';
// import '../widgets/recent_activities/recent_activies.dart';
// import '../widgets/tab_bar/tab_bar.dart';
// import '../Drawer_menu_page/drawer_menu_page.dart';
// import '../body_page/body_page.dart';
// import '../widgets/button_navigator_bar/button_navigator_bar.dart';
// import '../widgets/view_leave_policy/view_leave_policy.dart';
// import 'approved.dart';
// import 'canceled_page.dart';
//
// class PendingPage extends StatefulWidget {
//   const PendingPage({super.key});
//
//   @override
//   State<PendingPage> createState() => _PandingPage();
// }
//
// class _PandingPage extends State<PendingPage> {
//   static const Color _blue = Color(0xFF29ABE2);
//   int _currentNavIndex = 0;
//   bool _openDrawer = false;
//
//   // ✅ Add these
//   String _userName = 'User Name';
//   String _position = 'Position';
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadUserInfo(); // ✅ load on start
//   }
//
//   // ✅ Add this method
//   Future<void> _loadUserInfo() async {
//     final data = await AuthService.getUserInfo();
//     if (mounted) {
//       setState(() {
//         _userName = data['UserName'] ?? 'User Name';
//         _position = data['Position'] ?? 'Position';
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Scaffold(
//           body: BodyPage(
//             leading: Padding(
//               padding: const EdgeInsets.only(left: 12),
//               child: IconButton(
//                 icon: const Icon(Icons.menu, color: Colors.white, size: 26),
//                 onPressed: () {
//                   setState(() {
//                     _openDrawer = true;
//                   });
//                 },
//               ),
//             ),
//             title: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   width: 40,
//                   height: 40,
//                   decoration: const BoxDecoration(
//                     color: Colors.white,
//                     shape: BoxShape.circle,
//                   ),
//                   child: ClipOval(
//                     child: Image.asset(
//                       'assets/images/logo_eleave.png',
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 const Text(
//                   'eLeave',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 21,
//                   ),
//                 ),
//               ],
//             ),
//             actions: [
//               IconButton(
//                 icon: const Icon(
//                   Icons.notifications_outlined,
//                   color: Colors.white,
//                   size: 26,
//                 ),
//                 onPressed: () {},
//               ),
//               Padding(
//                 padding: const EdgeInsets.only(right: 12),
//                 child: GestureDetector(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (_) => ProfilePage()),
//                     );
//                   },
//                   child: Container(
//                     width: 36,
//                     height: 36,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: Colors.white,
//                       border: Border.all(color: Colors.white, width: 1.5),
//                     ),
//                     child: const Icon(
//                       Icons.person,
//                       color: Color(0xFF29ABE2),
//                       size: 22,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//             child: _buildBody(),
//           ),
//           bottomNavigationBar: CustomBottomNav(
//             currentIndex: _currentNavIndex,
//             onTap: (index) {
//               setState(() => _currentNavIndex = index);
//               switch (index) {
//                 case 1:
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => OnsideRequestPage()),
//                   );
//                   break;
//                 case 2:
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => OnsideReportPage()),
//                   );
//                   break;
//                 case 3:
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => ProfilePage()),
//                   );
//                   break;
//               }
//             },
//           ),
//         ),
//         if (_openDrawer)
//           Positioned.fill(
//             child: GestureDetector(
//               onTap: () {
//                 setState(() {
//                   _openDrawer = false;
//                 });
//               },
//               child: Container(color: Colors.black.withAlpha(102)),
//             ),
//           ),
//         AnimatedPositioned(
//           duration: const Duration(milliseconds: 250),
//           left: _openDrawer ? 0 : -MediaQuery.of(context).size.width * 0.8,
//           top: 0,
//           bottom: 0,
//           width: MediaQuery.of(context).size.width * 0.8,
//           child: DrawerMenuPage(
//             drawerMenu: const SizedBox(),
//             onClose: () {
//               setState(() {
//                 _openDrawer = false;
//               });
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildBody() {
//     // ✅ Show loader while fetching
//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(color: _blue),
//       );
//     }
//
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
//           child: Column(
//             children: [
//               GestureDetector(
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => ProfilePage()),
//                   );
//                 },
//                 child: ProfileRow(
//                   blueColor: _blue,
//                   userName: _userName,   // ✅ was hardcoded 'User Name'
//                   position: _position,   // ✅ was hardcoded 'Position'
//                 ),
//               ),
//               const SizedBox(height: 12),
//               StatusTabsWidget(
//                 initialIndex: 1,
//                 onTabSelected: (i) {},
//                 onLeaveBalanceTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => HomePage()),
//                   );
//                 },
//                 onPendingTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => PendingPage()),
//                 ),
//                 onApprovedTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => ApprovedPage()),
//                 ),
//                 onRejectedTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => RejectedPage()),
//                 ),
//                 onCanceledTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => CanceledPage()),
//                 ),
//               ),
//               const SizedBox(height: 10),
//             ],
//           ),
//         ),
//         Expanded(
//           child: Container(
//             decoration: const BoxDecoration(color: Colors.white),
//             child: ClipRRect(
//               child: SingleChildScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 padding: const EdgeInsets.fromLTRB(14, 6, 14, 30),
//                 child: Column(
//                   children: [
//                     _buildPendingCard(
//                       title: 'Pending',
//                       count: 0,
//                       asOfDate: 'Apr 2026',
//                       onNewTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(builder: (_) => LeaveRequestPage()),
//                         );
//                       },
//                       onDetailsTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(builder: (_) => LeaveStatusPage()),
//                         );
//                       },
//                     ),
//                     const SizedBox(height: 14),
//                     RecentActivitiesCard(
//                       blueColor: _blue,
//                       onViewAllTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                               builder: (_) => ForecastActivitiesPage()),
//                         );
//                       },
//                     ),
//                     const SizedBox(height: 14),
//                     ViewLeavePolicyButton(
//                       buttonColor: _blue,
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(builder: (_) => LeavePolicyPage()),
//                         );
//                       },
//                     ),
//                     const SizedBox(height: 14),
//                     LeaveCalendarCard(
//                       primaryColor: _blue,
//                       onViewAllTap: () {},
//                       onDateTap: () {},
//                       onSearchTap: () {},
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ─── PENDING CARD ─────────────────────────────────────────────────────────
//   Widget _buildPendingCard({
//     required String title,
//     required int count,
//     required String asOfDate,
//     required VoidCallback onNewTap,
//     required VoidCallback onDetailsTap,
//   }) {
//     return Container(
//       width: double.infinity,
//       decoration: _cardDecoration,
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 28,
//                 height: 28,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFFFF3E0),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: const Icon(
//                   Icons.pending_outlined,
//                   color: Colors.orange,
//                   size: 16,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.black87,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Text(
//             '$count',
//             style: const TextStyle(
//               fontSize: 36,
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             'As of $asOfDate',
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF29ABE2),
//             ),
//           ),
//           const SizedBox(height: 14),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               OutlinedButton.icon(
//                 onPressed: onNewTap,
//                 icon: const Icon(Icons.add, size: 14, color: Colors.orange),
//                 label: const Text(
//                   'New',
//                   style: TextStyle(color: Colors.orange, fontSize: 13),
//                 ),
//                 style: OutlinedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//                   side: const BorderSide(color: Colors.orange),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 50),
//               OutlinedButton(
//                 onPressed: onDetailsTap,
//                 style: OutlinedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//                   side: const BorderSide(color: Color(0xFFCCCCCC)),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 child: const Text(
//                   'Details',
//                   style: TextStyle(color: Colors.black54, fontSize: 13),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   BoxDecoration get _cardDecoration => BoxDecoration(
//     color: Colors.white,
//     borderRadius: BorderRadius.circular(12),
//     boxShadow: [
//       BoxShadow(
//         color: Colors.black.withAlpha(51),
//         blurRadius: 8,
//         spreadRadius: 0,
//         offset: const Offset(0, 2),
//       ),
//     ],
//   );
// }