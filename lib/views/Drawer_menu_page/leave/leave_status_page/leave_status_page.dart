import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../widgets/pagination/pagination.dart';

class LeaveStatusPage extends StatefulWidget {
  const LeaveStatusPage({super.key});

  @override
  State<LeaveStatusPage> createState() => _LeaveStatusPageState();
}

class _LeaveStatusPageState extends State<LeaveStatusPage> {
  // ── PAGINATION STATE ──────────────────────────────────────────────────────
  int _currentPage = 1;
  final int _itemsPerPage = 3;

  // Filter selections
  String selectedEmployee   = 'All';
  String selectedDepartment = 'All';
  String selectedStatus     = 'All';
  String selectedMonth      = 'All';
  String selectedYear       = 'All';
  DateTime? startDate;
  DateTime? endDate;
  String searchQuery = '';

  // ── Palette ──────────────────────────────────────────────────────────────
  static const _teal      = Color(0xFF00897B);
  static const _tealLight = Color(0xFFE0F2F1);
  static const _surface   = Colors.white;
  static const _border    = Color(0xFFE5E9EF);
  static const _text1     = Color(0xFF1A2530);
  static const _text2     = Color(0xFF5C6B78);
  static const _text3     = Color(0xFF9EADB7);
  static const _green     = Color(0xFF2E7D32);
  static const _greenBg   = Color(0xFFE8F5E9);
  static const _orange    = Color(0xFFF57C00);
  static const _orangeBg  = Color(0xFFFFF3E0);
  static const _red       = Color(0xFFC62828);
  static const _redBg     = Color(0xFFFFEBEE);

  // ── DATA ─────────────────────────────────────────────────────────────────
  final List<_LeaveRecord> _leaveRecords = [
    _LeaveRecord(
      id: 'LV001', employee: 'Bo Polin', department: 'IT',
      type: 'Sick Leave', status: 'Approved',
      requestDate: DateTime(2026, 5, 8),
      startDate: DateTime(2026, 5, 10), endDate: DateTime(2026, 5, 12),
      reason: 'Medical checkup',
      remarks: 'Approved by HR manager after reviewing medical certificate.',
    ),
    _LeaveRecord(
      id: 'LV002', employee: 'Peper Emphrant', department: 'HR',
      type: 'Annual Leave', status: 'Pending',
      requestDate: DateTime(2026, 5, 12),
      startDate: DateTime(2026, 5, 15), endDate: DateTime(2026, 5, 17),
      reason: 'Family vacation',
      remarks: '',
    ),
    _LeaveRecord(
      id: 'LV003', employee: 'Gog Rinwit', department: 'Sales',
      type: 'Emergency Leave', status: 'Rejected',
      requestDate: DateTime(2026, 5, 3),
      startDate: DateTime(2026, 5, 5), endDate: DateTime(2026, 5, 7),
      reason: 'Personal emergency',
      remarks: 'Rejected due to critical project deadline.',
    ),
    _LeaveRecord(
      id: 'LV004', employee: 'Sara Kim', department: 'Marketing',
      type: 'Maternity Leave', status: 'Approved',
      requestDate: DateTime(2026, 5, 20),
      startDate: DateTime(2026, 6, 1), endDate: DateTime(2026, 8, 31),
      reason: 'Maternity leave',
      remarks: 'Approved as per company maternity policy.',
    ),
    _LeaveRecord(
      id: 'LV005', employee: 'James Lee', department: 'Finance',
      type: 'Study Leave', status: 'Pending',
      requestDate: DateTime(2026, 7, 1),
      startDate: DateTime(2026, 7, 10), endDate: DateTime(2026, 7, 24),
      reason: 'Certification exam',
      remarks: '',
    ),
  ];

  // ── FILTER LOGIC ─────────────────────────────────────────────────────────
  List<_LeaveRecord> get _allFilteredRecords {
    return _leaveRecords.where((r) {
      final matchEmp  = selectedEmployee   == 'All' || r.employee   == selectedEmployee;
      final matchDept = selectedDepartment == 'All' || r.department == selectedDepartment;
      final matchStat = selectedStatus     == 'All' || r.status     == selectedStatus;
      final matchMon  = selectedMonth      == 'All' || _monthAbbr(r.startDate.month) == selectedMonth;
      final matchYear = selectedYear == 'All' || r.startDate.year.toString() == selectedYear;

      bool matchRange = true;
      if (startDate != null && endDate != null) {
        matchRange = r.startDate.isAfter(startDate!.subtract(const Duration(days: 1))) &&
            r.startDate.isBefore(endDate!.add(const Duration(days: 1)));
      }

      final q = searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          r.employee.toLowerCase().contains(q)   ||
          r.department.toLowerCase().contains(q) ||
          r.reason.toLowerCase().contains(q);

      return matchEmp && matchDept && matchStat && matchMon && matchYear && matchSearch && matchRange;
    }).toList();
  }

  List<_LeaveRecord> get _currentPageRecords {
    final all = _allFilteredRecords;
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    if (startIndex >= all.length) return [];
    final endIndex = startIndex + _itemsPerPage;
    return all.sublist(startIndex, endIndex > all.length ? all.length : endIndex);
  }

  // ── BUILD ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text('LEAVE STATUS REPORT',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home, color: Colors.white, size: 20),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomePage())),
        ),
      ],
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFiltersSection(),
                  const SizedBox(height: 20),
                  _buildSearchBar(),
                  const SizedBox(height: 20),
                  _buildSectionHeader(),
                  const SizedBox(height: 14),
                  _buildLeaveRecordsList(),
                ],
              ),
            ),
          ),
          _buildPaginationSection(),
        ],
      ),
    );
  }

  // ── PAGINATION ────────────────────────────────────────────────────────────
  Widget _buildPaginationSection() {
    final totalPages = (_allFilteredRecords.length / _itemsPerPage).ceil();
    if (totalPages <= 1) return const SizedBox.shrink();
    return PaginationWidget(
      currentPage: _currentPage,
      totalPages: totalPages,
      onPrev: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
      onNext: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
      onPageTap: (page) => setState(() => _currentPage = page),
    );
  }

  // ── FILTERS ───────────────────────────────────────────────────────────────
  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: _tealLight, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.tune_rounded, size: 16, color: _teal)),
          const SizedBox(width: 10),
          const Text('Filter Records', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _text1)),
          const Spacer(),
          _buildResetButton(),
        ]),
        const SizedBox(height: 16),
        const Divider(color: _border, height: 1),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _buildDropdown(label: 'Employee', icon: Icons.person_outline, value: selectedEmployee,
              items: ['All', 'Bo Polin', 'Peper Emphrant', 'Gog Rinwit', 'Sara Kim', 'James Lee'],
              onChanged: (v) => setState(() { selectedEmployee = v!; _currentPage = 1; }))),
          const SizedBox(width: 12),
          Expanded(child: _buildDropdown(label: 'Department', icon: Icons.business, value: selectedDepartment,
              items: ['All', 'IT', 'HR', 'Sales', 'Marketing', 'Finance'],
              onChanged: (v) => setState(() { selectedDepartment = v!; _currentPage = 1; }))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _buildStatusDropdown()),
          const SizedBox(width: 12),
          Expanded(child: _buildDropdown(label: 'Month', icon: Icons.calendar_today, value: selectedMonth,
              items: ['All', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
              onChanged: (v) => setState(() { selectedMonth = v!; _currentPage = 1; }))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _buildDropdown(label: 'Year', icon: Icons.history, value: selectedYear,
              items: ['All', '2024', '2025', '2026'],
              onChanged: (v) => setState(() { selectedYear = v!; _currentPage = 1; }))),
          const SizedBox(width: 12),
          Expanded(child: _buildDateRangePicker()),
        ]),
      ]),
    );
  }

  Widget _buildDropdown({required String label, required IconData icon, required String value, required List<String> items, required ValueChanged<String?> onChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Label(label),
      const SizedBox(height: 5),
      _DropBox(child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value, isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: _text3, size: 18),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: onChanged,
        ),
      )),
    ]);
  }

  Widget _buildStatusDropdown() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _Label('Status'),
      const SizedBox(height: 5),
      _DropBox(child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedStatus, isExpanded: true,
          items: ['All', 'Pending', 'Approved', 'Rejected'].map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: (v) => setState(() { selectedStatus = v!; _currentPage = 1; }),
        ),
      )),
    ]);
  }

  Widget _buildDateRangePicker() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _Label('Date Range'),
      const SizedBox(height: 5),
      GestureDetector(
        onTap: () async {
          final picked = await showDateRangePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2030));
          if (picked != null) setState(() { startDate = picked.start; endDate = picked.end; _currentPage = 1; });
        },
        child: _DropBox(child: Row(children: [
          const Icon(Icons.date_range, size: 14, color: _text3),
          const SizedBox(width: 8),
          Expanded(child: Text(startDate != null ? '${_fmtShort(startDate!)} - ${_fmtShort(endDate!)}' : 'Pick Range',
              style: TextStyle(fontSize: 12, color: startDate != null ? _text1 : _text3), overflow: TextOverflow.ellipsis)),
        ])),
      ),
    ]);
  }

  Widget _buildResetButton() {
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: _red, backgroundColor: _redBg, padding: const EdgeInsets.symmetric(horizontal: 10)),
      onPressed: () => setState(() {
        _currentPage = 1; selectedEmployee = 'All'; selectedDepartment = 'All';
        selectedStatus = 'All'; selectedMonth = 'All'; startDate = null; endDate = null; searchQuery = '';
      }),
      icon: const Icon(Icons.refresh, size: 14),
      label: const Text('Reset', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSearchBar() {
    return CupertinoSearchTextField(
      placeholder: 'Search name or department...',
      onChanged: (v) => setState(() { searchQuery = v; _currentPage = 1; }),
    );
  }

  Widget _buildSectionHeader() {
    return Text('Leave Records (${_allFilteredRecords.length})',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _text1));
  }

  // ── RECORDS LIST ──────────────────────────────────────────────────────────
  Widget _buildLeaveRecordsList() {
    final records = _currentPageRecords;
    if (records.isEmpty) return const Center(child: Padding(padding: EdgeInsets.only(top: 40), child: Text("No records found.")));
    return ListView.separated(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      itemCount: records.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final globalIndex = (_currentPage - 1) * _itemsPerPage + i + 1;
        return _buildLeaveCard(records[i], globalIndex);
      },
    );
  }

  Widget _buildLeaveCard(_LeaveRecord record, int rowNumber) {
    final style = _statusStyle(record.status);
    return GestureDetector(
      onTap: () => _showDetailSheet(record),
      child: Container(
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: IntrinsicHeight(
          child: Row(children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: style.accent,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Row 1: # + ID, Status badge
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Row(children: [
                      Text('#$rowNumber', style: const TextStyle(fontSize: 11, color: _text3, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: const Color(0xFFEEF6FF), borderRadius: BorderRadius.circular(6)),
                        child: Text(record.id, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF29ABE2))),
                      ),
                    ]),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: style.bg, borderRadius: BorderRadius.circular(8)),
                      child: Text(record.status, style: TextStyle(color: style.accent, fontWeight: FontWeight.bold, fontSize: 10)),
                    ),
                  ]),

                  const SizedBox(height: 8),

                  // Row 2: Requester + Department
                  Row(children: [
                    const Icon(Icons.person_outline, size: 13, color: _text3),
                    const SizedBox(width: 5),
                    Text(record.employee, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _text1)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: _tealLight, borderRadius: BorderRadius.circular(5)),
                      child: Text(record.department, style: const TextStyle(fontSize: 10, color: _teal, fontWeight: FontWeight.w600)),
                    ),
                  ]),

                  const SizedBox(height: 6),

                  // Row 3: Request Date
                  _cardInfoRow(Icons.calendar_today_outlined, 'Request Date', _fmtFull(record.requestDate)),

                  const SizedBox(height: 4),

                  // Row 4: Leave Period
                  _cardInfoRow(Icons.date_range_outlined, 'Leave Period', '${_fmtFull(record.startDate)} – ${_fmtFull(record.endDate)}'),

                  const SizedBox(height: 4),

                  // Row 5: Leave Type + Reason
                  Row(children: [
                    Expanded(child: _cardInfoRow(Icons.category_outlined, 'Leave Type', record.type)),
                  ]),

                  const SizedBox(height: 4),

                  // Row 6: Reason
                  _cardInfoRow(Icons.notes_outlined, 'Reason', record.reason),

                  // Row 7: Remarks (if any)
                  if (record.remarks.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _cardInfoRow(Icons.comment_outlined, 'Remarks', record.remarks),
                  ],

                  const SizedBox(height: 10),

                  // Action button
                  SizedBox(
                    width: double.infinity,
                    height: 32,
                    child: ElevatedButton(
                      onPressed: () => _showDetailSheet(record),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF29ABE2),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Detail', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _cardInfoRow(IconData icon, String label, String value) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 13, color: _text3),
      const SizedBox(width: 5),
      Text('$label: ', style: const TextStyle(fontSize: 11, color: _text3)),
      Expanded(
        child: Text(value,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _text2),
            overflow: TextOverflow.ellipsis),
      ),
    ]);
  }

  // ── DETAIL BOTTOM SHEET ───────────────────────────────────────────────────
  void _showDetailSheet(_LeaveRecord record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          final style = _statusStyle(record.status);
          final isPending = record.status == 'Pending';

          void changeStatus(String newStatus) {
            final isApprove = newStatus == 'Approved';
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Row(children: [
                  Icon(isApprove ? Icons.check_circle_outline : Icons.cancel_outlined,
                      color: isApprove ? _green : _red, size: 22),
                  const SizedBox(width: 8),
                  Text('${isApprove ? "Approve" : "Reject"} Request',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ]),
                content: Text(
                  'Are you sure you want to ${isApprove ? "approve" : "reject"} leave request ${record.id} for ${record.employee}?',
                  style: const TextStyle(fontSize: 13, color: _text3),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel', style: TextStyle(color: _text3)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => record.status = newStatus);
                      setSheetState(() {});
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isApprove ? _green : _red,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(isApprove ? 'Approve' : 'Reject',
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
                  width: 40, height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(color: _border, borderRadius: BorderRadius.circular(2)),
                ),

                // Header
                Row(children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(color: _tealLight, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.event_note_outlined, color: _teal, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(record.employee,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _text1)),
                      const SizedBox(height: 2),
                      Row(children: [
                        Text(record.id, style: const TextStyle(fontSize: 12, color: Color(0xFF29ABE2), fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(color: _tealLight, borderRadius: BorderRadius.circular(5)),
                          child: Text(record.department, style: const TextStyle(fontSize: 10, color: _teal, fontWeight: FontWeight.w600)),
                        ),
                      ]),
                    ]),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: style.bg, borderRadius: BorderRadius.circular(8)),
                    child: Text(record.status, style: TextStyle(color: style.accent, fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
                ]),

                const SizedBox(height: 20),

                // Info grid
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFD),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border),
                  ),
                  child: Column(children: [
                    Row(children: [
                      Expanded(child: _detailCell(Icons.calendar_today_outlined, 'Request Date', _fmtFull(record.requestDate))),
                      const SizedBox(width: 12),
                      Expanded(child: _detailCell(Icons.category_outlined, 'Leave Type', record.type)),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _detailCell(Icons.play_arrow_outlined, 'Start Date', _fmtFull(record.startDate))),
                      const SizedBox(width: 12),
                      Expanded(child: _detailCell(Icons.stop_outlined, 'End Date', _fmtFull(record.endDate))),
                    ]),
                  ]),
                ),

                const SizedBox(height: 12),

                // Reason
                _detailFullCard(Icons.notes_outlined, 'Reason', record.reason),

                const SizedBox(height: 12),

                // Remarks
                _detailFullCard(
                  Icons.comment_outlined,
                  'Remarks',
                  record.remarks.isNotEmpty ? record.remarks : 'No remarks yet.',
                ),

                const SizedBox(height: 20),

                // Admin action buttons — Pending only
                if (isPending)
                  Row(children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () => changeStatus('Rejected'),
                          icon: const Icon(Icons.close, size: 16, color: Colors.white),
                          label: const Text('Reject', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _red, elevation: 0,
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
                          onPressed: () => changeStatus('Approved'),
                          icon: const Icon(Icons.check, size: 16, color: Colors.white),
                          label: const Text('Approve', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _green, elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ),
                  ]),

                if (isPending) const SizedBox(height: 10),

                // Close button
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPending ? Colors.white : const Color(0xFF29ABE2),
                      elevation: 0,
                      side: isPending ? const BorderSide(color: Color(0xFFE5E9EF)) : BorderSide.none,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Close',
                        style: TextStyle(
                          color: isPending ? _text3 : Colors.white,
                          fontSize: 14, fontWeight: FontWeight.bold,
                        )),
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
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, size: 13, color: _text3),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, color: _text3, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _text1), overflow: TextOverflow.ellipsis),
    ]);
  }

  Widget _detailFullCard(IconData icon, String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 13, color: _text3),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 11, color: _text3, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _text1)),
      ]),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────
  _StatusStyle _statusStyle(String s) {
    if (s == 'Approved') return _StatusStyle(_green, _greenBg);
    if (s == 'Rejected') return _StatusStyle(_red, _redBg);
    return _StatusStyle(_orange, _orangeBg);
  }

  String _fmtFull(DateTime d)  => '${d.day} ${_monthAbbr(d.month)} ${d.year}';
  String _fmtShort(DateTime d) => '${d.day} ${_monthAbbr(d.month)}';
  String _monthAbbr(int m) => ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m - 1];
}

// ── SHARED WIDGETS ────────────────────────────────────────────────────────────
class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF9EADB7)));
}

class _DropBox extends StatelessWidget {
  const _DropBox({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
          color: const Color(0xFFF4F6F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E9EF))),
      child: child);
}

// ── MODELS ────────────────────────────────────────────────────────────────────
class _LeaveRecord {
  _LeaveRecord({
    required this.id,
    required this.employee,
    required this.department,
    required this.type,
    required this.status,
    required this.requestDate,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.remarks = '',
  });
  final String id, employee, department, type, reason;
  final String remarks;
  String status; // mutable for admin approve/reject
  final DateTime requestDate, startDate, endDate;
}

class _StatusStyle {
  const _StatusStyle(this.accent, this.bg);
  final Color accent, bg;
}