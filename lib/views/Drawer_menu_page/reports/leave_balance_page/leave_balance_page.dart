import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../widgets/pagination/pagination.dart'; // Calling your PaginationWidget

class LeaveBalancePage extends StatefulWidget {
  const LeaveBalancePage({super.key});

  @override
  State<LeaveBalancePage> createState() => _LeaveBalancePageState();
}

class _LeaveBalancePageState extends State<LeaveBalancePage> {
  // Professional Color Palette
  static const Color primaryBlue = Color(0xFF0EA5E9);
  static const Color surfaceColor = Color(0xFFF8FAFC);
  static const Color borderLight = Color(0xFFE2E8F0);

  // --- State Variables ---
  String selectedEmployee = "All";
  String selectedDept = "All";
  String selectedYear = "2026";

  // --- PAGINATION STATE ---
  int _currentPage = 1;
  static const int _itemsPerPage = 2; // Records shown per page

  final List<String> employees = ["All", "Bo Polin", "Geuch Hor", "Sok San"];
  final List<String> departments = ["All", "IT Department", "HR Department", "Finance"];
  final List<String> years = ["2024", "2025", "2026", "2027"];

  // Mock Data List
  final List<Map<String, dynamic>> _allRecords = [
    {
      "name": 'Bo Polin',
      "position": 'Software Developer',
      "anlLimited": '5.00', "anlTaken": '0.00', "anlPlan": '1.50', "anlAvailable": '3.50',
      "wfhLimited": '12.00', "wfhTaken": '2.00', "wfhPlan": '1.00', "wfhAvailable": '9.00',
    },
    {
      "name": 'Geuch Hor',
      "position": 'Senior Developer',
      "anlLimited": '5.00', "anlTaken": '1.00', "anlPlan": '0.00', "anlAvailable": '4.00',
      "wfhLimited": '12.00', "wfhTaken": '5.00', "wfhPlan": '0.00', "wfhAvailable": '7.00',
    },
    {
      "name": 'Sok San',
      "position": 'UI/UX Designer',
      "anlLimited": '5.00', "anlTaken": '2.00', "anlPlan": '1.00', "anlAvailable": '2.00',
      "wfhLimited": '12.00', "wfhTaken": '3.00', "wfhPlan": '2.00', "wfhAvailable": '7.00',
    },
    // Add more here to see your "..." logic trigger
  ];

  @override
  Widget build(BuildContext context) {
    // 1. Filter Logic
    final filtered = _allRecords.where((r) {
      return selectedEmployee == "All" || r['name'] == selectedEmployee;
    }).toList();

    // 2. Pagination Calculation
    final int totalPages = (filtered.length / _itemsPerPage).ceil().clamp(1, 999);
    final int startIndex = (_currentPage - 1) * _itemsPerPage;
    final paginatedRecords = filtered.skip(startIndex).take(_itemsPerPage).toList();

    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE BALANCE REPORT',
          style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.8),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white),
          onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomePage()), (r) => false),
        ),
      ],
      child: Column(
        children: [
          _buildFilterHub(),

          // ── SCROLLABLE AREA ──
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 12),
                  child: Text("EMPLOYEE RECORDS", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 1)),
                ),

                ...paginatedRecords.map((data) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _EmployeeCard(
                    name: data['name'],
                    position: data['position'],
                    anlLimited: data['anlLimited'],
                    anlTaken: data['anlTaken'],
                    anlPlan: data['anlPlan'],
                    anlAvailable: data['anlAvailable'],
                    wfhLimited: data['wfhLimited'],
                    wfhTaken: data['wfhTaken'],
                    wfhPlan: data['wfhPlan'],
                    wfhAvailable: data['wfhAvailable'],
                  ),
                )).toList(),

                const SizedBox(height: 20),
              ],
            ),
          ),

          // ── FIXED BOTTOM AREA ──
          // Move pagination here so it stays fixed at the bottom
          if (filtered.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: borderLight, width: 1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  )
                ],
              ),
              child: SafeArea(
                top: false,
                child: PaginationWidget(
                  currentPage: _currentPage,
                  totalPages: totalPages,
                  onPrev: _currentPage > 1
                      ? () => setState(() => _currentPage--)
                      : null,
                  onNext: _currentPage < totalPages
                      ? () => setState(() => _currentPage++)
                      : null,
                  onPageTap: (page) => setState(() => _currentPage = page),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- Filter and UI Helper Methods (Unchanged) ---

  Widget _buildFilterHub() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderLight),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          _buildSearchBar(),
          const SizedBox(height: 16),
          _realDropdownField("EMPLOYEE", selectedEmployee, employees, (val) => setState(() {
            selectedEmployee = val!;
            _currentPage = 1;
          })),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _realDropdownField("DEPARTMENT", selectedDept, departments, (val) => setState(() {
                selectedDept = val!;
                _currentPage = 1;
              }))),
              const SizedBox(width: 12),
              Expanded(child: _realDropdownField("YEAR", selectedYear, years, (val) => setState(() {
                selectedYear = val!;
                _currentPage = 1;
              }))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderLight)),
      child: TextField(
        onChanged: (v) => setState(() => _currentPage = 1),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey, size: 18),
          hintText: 'Search records...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
        ),
      ),
    );
  }

  Widget _realDropdownField(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 4),
          child: Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 0.5)),
        ),
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(10), border: Border.all(color: borderLight)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.unfold_more_rounded, size: 14, color: Colors.blueGrey),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
              onChanged: onChanged,
              items: items.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  final String name, position, anlLimited, anlTaken, anlPlan, anlAvailable, wfhLimited, wfhTaken, wfhPlan, wfhAvailable;

  const _EmployeeCard({
    required this.name, required this.position, required this.anlLimited, required this.anlTaken,
    required this.anlPlan, required this.anlAvailable, required this.wfhLimited, required this.wfhTaken,
    required this.wfhPlan, required this.wfhAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF0EA5E9).withOpacity(0.1),
                  child: Text(name[0], style: const TextStyle(color: Color(0xFF0EA5E9), fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      Text(position, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
                const Icon(Icons.more_horiz, color: Colors.grey, size: 20),
              ],
            ),
          ),
          _buildTableHeader(),
          _buildRow("Limited", anlLimited, wfhLimited, false),
          _buildRow("Taken", anlTaken, wfhTaken, false),
          _buildRow("Plan", anlPlan, wfhPlan, false),
          const Divider(height: 1, thickness: 0.5, indent: 20, endIndent: 20),
          _buildRow("Available", anlAvailable, wfhAvailable, true),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
      child: const Row(
        children: [
          Expanded(flex: 2, child: Text("DETAILS", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.blueGrey))),
          Expanded(child: Center(child: Text("ANL", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF0EA5E9))))),
          Expanded(child: Center(child: Text("WFH", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF0EA5E9))))),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String anl, String wfh, bool isTotal) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: TextStyle(fontSize: 12, fontWeight: isTotal ? FontWeight.w900 : FontWeight.w600, color: isTotal ? const Color(0xFF0EA5E9) : Colors.black87)),
          ),
          Expanded(child: Center(child: Text(anl, style: TextStyle(fontSize: 12, fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500, color: isTotal ? Colors.black : Colors.black54)))),
          Expanded(child: Center(child: Text(wfh, style: TextStyle(fontSize: 12, fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500, color: isTotal ? Colors.black : Colors.black54)))),
        ],
      ),
    );
  }
}