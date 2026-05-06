import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../profile_page/profile_page.dart';
import '../../../widgets/button_navigator_bar/button_navigator_bar.dart';
import '../../../widgets/pagination/pagination.dart';
import '../onside_request_page/onside_request_page.dart';

class OnsideReportPage extends StatefulWidget {
  const OnsideReportPage({super.key});

  @override
  State<OnsideReportPage> createState() => _OnsideReportPageState();
}

class _OnsideReportPageState extends State<OnsideReportPage> {
  static const Color _primary = Color(0xFF29ABE2);
  static const Color _surface = Color(0xFFF8FAFD);
  static const Color _border = Color(0xFFE4EAF2);
  static const Color _textDark = Color(0xFF1E2A3B);
  static const Color _textMuted = Color(0xFF8C97A8);

  int _currentPage = 1;
  final int _itemsPerPage = 4;

  String? selectedEmployee = 'All';
  String? selectedStatus = 'All';
  int _currentNavIndex = 2;

  final List<OnsideSupportRecord> supportRecords = [
    OnsideSupportRecord(
      id: '001',
      requestDate: '2026-04-25',
      employeeName: 'Bo Porlinh',
      period: 'Full Day',
      time: '08:00 - 17:00',
      clientCompany: 'K-Tech Solution',
      supportType: 'Onsite Support',
      purpose: 'Server Installation and Network setup.',
      status: 'Pending',
    ),
    OnsideSupportRecord(
      id: '002',
      requestDate: '2026-04-26',
      employeeName: 'Run Kanika',
      period: 'Morning',
      time: '08:00 - 12:00',
      clientCompany: 'Coffee Shop API',
      supportType: 'Maintenance',
      purpose: 'Database backup and optimization.',
      status: 'Approved',
    ),
    OnsideSupportRecord(
      id: '003',
      requestDate: '2026-04-27',
      employeeName: 'Bo Porlinh',
      period: 'Afternoon',
      time: '13:00 - 17:00',
      clientCompany: 'SETEC Institute',
      supportType: 'Troubleshooting',
      purpose: 'Fixing Wi-Fi connectivity issues.',
      status: 'Rejected',
    ),
    OnsideSupportRecord(
      id: '004',
      requestDate: '2026-04-28',
      employeeName: 'Bo Porlinh',
      period: 'Full Day',
      time: '08:00 - 17:00',
      clientCompany: 'Smart Tech',
      supportType: 'Onsite Support',
      purpose: 'Software update deployment.',
      status: 'Pending',
    ),
    OnsideSupportRecord(
      id: '005',
      requestDate: '2026-04-29',
      employeeName: 'Run Kanika',
      period: 'Full Day',
      time: '08:00 - 17:00',
      clientCompany: 'S-Language School',
      supportType: 'Installation',
      purpose: 'Lab computer setup.',
      status: 'Approved',
    ),
  ];

  List<OnsideSupportRecord> get _pagedRecords {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = startIndex + _itemsPerPage;
    if (startIndex >= supportRecords.length) return [];
    return supportRecords.sublist(
      startIndex,
      endIndex > supportRecords.length ? supportRecords.length : endIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayRecords = _pagedRecords;
    final totalPages = (supportRecords.length / _itemsPerPage).ceil();

    return BodyPage(
      title: const Center(
        child: Text(
          'ONSIDE SUPPORT REPORT',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_filled, color: Colors.white, size: 20),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomePage())),
        ),
      ],
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() => _currentNavIndex = index);
          if (index == 0) Navigator.push(context, MaterialPageRoute(builder: (_) => const HomePage()));
          if (index == 1) Navigator.push(context, MaterialPageRoute(builder: (_) => const OnsideRequestPage()));
          if (index == 3) Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
        },
      ),
      child: Column(
        children: [
          Padding(padding: const EdgeInsets.all(16), child: _buildFilterCard()),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _border),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  Expanded(
                    child: displayRecords.isEmpty
                        ? const Center(child: Text("No records available", style: TextStyle(color: _textMuted)))
                        : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: displayRecords.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => _buildSupportCard(displayRecords[index]),
                    ),
                  ),
                  if (totalPages > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: _border, width: 1)),
                      ),
                      child: PaginationWidget(
                        currentPage: _currentPage,
                        totalPages: totalPages,
                        onPrev: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                        onNext: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                        onPageTap: (page) => setState(() => _currentPage = page),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildFilterColumn(
              "Employee",
              _buildDropdown(['All', 'Bo Porlinh', 'Run Kanika'], selectedEmployee, (v) => setState(() { selectedEmployee = v; _currentPage = 1; })),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildFilterColumn(
              "Status",
              _buildDropdown(['All', 'Approved', 'Pending', 'Rejected'], selectedStatus, (v) => setState(() { selectedStatus = v; _currentPage = 1; })),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterColumn(String title, Widget filterWidget) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _textMuted)),
        const SizedBox(height: 5),
        filterWidget,
      ],
    );
  }

  Widget _buildDropdown(List<String> items, String? value, ValueChanged<String?> onChanged) {
    return SizedBox(
      height: 38,
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          filled: true,
          fillColor: _surface,
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _border)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        style: const TextStyle(fontSize: 12, color: _textDark),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSupportCard(OnsideSupportRecord record) {
    final statusInfo = _statusStyle(record.status);
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("#${record.id}", style: const TextStyle(fontWeight: FontWeight.bold, color: _primary)),
              _buildStatusBadge(record.status, statusInfo),
            ],
          ),
          const Divider(height: 20),
          _infoRow(Icons.calendar_today, "Request Date", record.requestDate),
          _infoRow(Icons.person, "Employee Name", record.employeeName),
          _infoRow(Icons.timelapse, "Period", record.period),
          _infoRow(Icons.access_time, "Time", record.time),
          _infoRow(Icons.business, "Client Company", record.clientCompany),
          _infoRow(Icons.build_outlined, "Support Type", record.supportType),
          _infoRow(Icons.description_outlined, "Purpose", record.purpose),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 32,
            child: ElevatedButton(
              onPressed: () => _showDetailDialog(record),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("Detail", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, Map<String, dynamic> info) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: (info['color'] as Color).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: TextStyle(color: info['color'] as Color, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }

  Map<String, dynamic> _statusStyle(String status) {
    switch (status) {
      case 'Approved': return {'color': const Color(0xFF22C55E)};
      case 'Rejected': return {'color': const Color(0xFFEF4444)};
      default: return {'color': const Color(0xFFF59E0B)};
    }
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: _textMuted),
          const SizedBox(width: 8),
          Text("$label: ", style: const TextStyle(fontSize: 12, color: _textMuted)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _textDark),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(OnsideSupportRecord record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          final statusInfo = _statusStyle(record.status);
          final isPending = record.status == 'Pending';

          void _changeStatus(String newStatus) {
            final actionLabel = newStatus == 'Approved' ? 'Approve' : 'Reject';
            final actionColor = newStatus == 'Approved' ? const Color(0xFF22C55E) : const Color(0xFFEF4444);
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Row(
                  children: [
                    Icon(
                      newStatus == 'Approved' ? Icons.check_circle_outline : Icons.cancel_outlined,
                      color: actionColor,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Text('$actionLabel Request',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                content: Text(
                  'Are you sure you want to $actionLabel support request #${record.id} for ${record.employeeName}?',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF8C97A8)),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF8C97A8))),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => record.status = newStatus);
                      setSheetState(() {});
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: actionColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(actionLabel,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(color: _border, borderRadius: BorderRadius.circular(2)),
                ),

                // Header
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.support_agent, color: _primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Support #${record.id}",
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
                          const SizedBox(height: 2),
                          Text(record.clientCompany,
                              style: const TextStyle(fontSize: 12, color: _textMuted)),
                        ],
                      ),
                    ),
                    _buildStatusBadge(record.status, statusInfo),
                  ],
                ),

                const SizedBox(height: 20),

                // Info Grid
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _detailCell(Icons.person_outline, "Employee", record.employeeName)),
                          const SizedBox(width: 12),
                          Expanded(child: _detailCell(Icons.calendar_today_outlined, "Request Date", record.requestDate)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _detailCell(Icons.timelapse_outlined, "Period", record.period)),
                          const SizedBox(width: 12),
                          Expanded(child: _detailCell(Icons.access_time_outlined, "Time", record.time)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _detailCell(Icons.build_outlined, "Support Type", record.supportType)),
                          const SizedBox(width: 12),
                          Expanded(child: _detailCell(Icons.business_outlined, "Client", record.clientCompany)),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Purpose
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.description_outlined, size: 14, color: _textMuted),
                          SizedBox(width: 6),
                          Text("Purpose",
                              style: TextStyle(fontSize: 11, color: _textMuted, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(record.purpose,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _textDark)),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Admin Action Buttons — only show for Pending
                if (isPending)
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () => _changeStatus('Rejected'),
                            icon: const Icon(Icons.close, size: 16, color: Colors.white),
                            label: const Text("Reject",
                                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEF4444),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () => _changeStatus('Approved'),
                            icon: const Icon(Icons.check, size: 16, color: Colors.white),
                            label: const Text("Approve",
                                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF22C55E),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                if (isPending) const SizedBox(height: 10),

                // Close button
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPending ? Colors.white : _primary,
                      elevation: 0,
                      side: isPending ? const BorderSide(color: Color(0xFFE4EAF2)) : BorderSide.none,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      "Close",
                      style: TextStyle(
                        color: isPending ? _textMuted : Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _detailCell(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: _textMuted),
            const SizedBox(width: 5),
            Text(label, style: const TextStyle(fontSize: 11, color: _textMuted, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _textDark),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class OnsideSupportRecord {
  final String id, requestDate, employeeName, period, time, clientCompany, supportType, purpose;
  String status; // mutable so admin can approve/reject

  OnsideSupportRecord({
    required this.id,
    required this.requestDate,
    required this.employeeName,
    required this.period,
    required this.time,
    required this.clientCompany,
    required this.supportType,
    required this.purpose,
    required this.status,
  });
}