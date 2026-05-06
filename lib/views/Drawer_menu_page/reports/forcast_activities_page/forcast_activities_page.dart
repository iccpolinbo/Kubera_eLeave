import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../widgets/pagination/pagination.dart';

class ForecastActivitiesPage extends StatefulWidget {
  const ForecastActivitiesPage({super.key});

  @override
  State<ForecastActivitiesPage> createState() => _ForecastActivitiesPageState();
}

class _ForecastActivitiesPageState extends State<ForecastActivitiesPage> {
  static const Color primaryBlue  = Color(0xFF0EA5E9);
  static const Color surfaceColor = Color(0xFFF8FAFC);
  static const Color borderLight  = Color(0xFFE2E8F0);

  // Filter state
  String selectedType      = 'All';
  String selectedRequester = 'All';
  String selectedYear      = '2026';
  String selectedStatus    = 'All';

  // Pagination state
  int _currentPage         = 1;
  static const int _totalPages = 10;

  final List<Map<String, String>> activityData = const [
    {
      "name": "Bo Polin",
      "position": "Software Developer",
      "id": "001",
      "time": "3w ago",
      "period": "1.5 days\n17–18 Apr 2026",
      "details": "Annual Leave",
      "reason": "Visit Home",
      "status": "Approved",
      "remarks": "Dear Boss, I would like to ask permission."
    },
    {
      "name": "Sara Kim",
      "position": "UI/UX Designer",
      "id": "002",
      "time": "1w ago",
      "period": "2 days\n20–22 May 2026",
      "details": "Sick Leave",
      "reason": "Doctor Appointment",
      "status": "Pending",
      "remarks": "I have a scheduled checkup."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: Center(
        child: const Text(
          'FORECAST ACTIVITIES',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => HomePage()),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
                (r) => false,
          ),
        ),
      ],
      child: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: activityData.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (_, index) => _activityCard(activityData[index]),
            ),
          ),

          // ── Pagination ──────────────────────────────────────
          PaginationWidget(
            currentPage: _currentPage,
            totalPages:  _totalPages,
            onPrev: _currentPage > 1
                ? () => setState(() => _currentPage--)
                : null,
            onNext: _currentPage < _totalPages
                ? () => setState(() => _currentPage++)
                : null,
            onPageTap: (page) => setState(() => _currentPage = page),
          ),
        ],
      ),
    );
  }

  // ── Filter Section ────────────────────────────────────────────────────
  Widget _buildFilterSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderLight),
      ),
      child: Column(
        children: [
          _buildSearchBar(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildDropdown('Type', selectedType,
                  ['All', 'Annual', 'Sick'],
                      (v) => setState(() => selectedType = v!))),
              const SizedBox(width: 10),
              Expanded(child: _buildDropdown('Requester', selectedRequester,
                  ['All', 'Bo Polin', 'Sara Kim'],
                      (v) => setState(() => selectedRequester = v!))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildDropdown('Year', selectedYear,
                  ['2025', '2026'],
                      (v) => setState(() => selectedYear = v!))),
              const SizedBox(width: 10),
              Expanded(child: _buildDropdown('Status', selectedStatus,
                  ['All', 'Approved', 'Pending'],
                      (v) => setState(() => selectedStatus = v!))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderLight),
      ),
      child: TextField(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, size: 18, color: primaryBlue),
          hintText: "Search records...",
          hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items,
      ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        const SizedBox(height: 5),
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderLight),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey),
              style: const TextStyle(
                  fontSize: 12, color: Colors.black, fontWeight: FontWeight.w500),
              items: items
                  .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  // ── Activity Card ─────────────────────────────────────────────────────
  Widget _activityCard(Map<String, String> data) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderLight),
        boxShadow: [
          BoxShadow(
              blurRadius: 10,
              color: Colors.black.withOpacity(0.03),
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: primaryBlue.withOpacity(0.1),
                  child: Text(data['name']![0],
                      style: const TextStyle(
                          color: primaryBlue, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data['name']!,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    Text("${data['position']} • ID: ${data['id']}",
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade600)),
                  ],
                ),
                const Spacer(),
                Text(data['time']!,
                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
          _tableHeader("ACTIVITY DETAILS"),
          _tableRow("Period",  data['period']!,  true),
          _tableRow("Type",    data['details']!, false),
          _tableRow("Reason",  data['reason']!,  true),
          _statusRow(data['status']!),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _tableHeader(String title) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: primaryBlue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(title,
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: primaryBlue,
              letterSpacing: 0.5)),
    );
  }

  Widget _tableRow(String title, String value, bool isAlt) {
    return Container(
      color: isAlt ? surfaceColor : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 90,
              child: Text(title,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey.shade500))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155)))),
        ],
      ),
    );
  }

  Widget _statusRow(String status) {
    final Color color = status == 'Approved'
        ? Colors.green
        : status == 'Rejected'
        ? Colors.red
        : Colors.orange;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 8),
      child: Row(
        children: [
          SizedBox(
              width: 90,
              child: Text("Status",
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey.shade500))),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(status.toUpperCase(),
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w900, fontSize: 10)),
          ),
        ],
      ),
    );
  }
}