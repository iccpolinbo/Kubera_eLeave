import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:kubera_eleave/ui/features/e_request/expense_claim_report/review_expense_claim/views/review_expense_claim.dart';

import '../../../../../data/services/auth_service.dart';
import '../../../../shared_widgets/pagination.dart';
import '../../../body/views/body_screen.dart';
import '../../../home/views/home_screen.dart';

class ExpenseClaimReportPage extends StatefulWidget {
  const ExpenseClaimReportPage({super.key});

  @override
  State<ExpenseClaimReportPage> createState() => _ExpenseClaimReportPageState();
}

class _ExpenseClaimReportPageState extends State<ExpenseClaimReportPage> {
  static const Color _primary   = Color(0xFF29ABE2);
  static const Color _surface   = Color(0xFFF8FAFC);
  static const Color _border    = Color(0xFFE2E8F0);
  static const Color _textDark  = Color(0xFF1E2A3B);
  static const Color _textMuted = Color(0xFF8C97A8);
  static const String _baseUrl  = 'https://www.icckh.com/app/dev/icc/eleave';

  int _currentPage = 1;
  static const int _itemsPerPage = 5;

  String? _selUsername   = 'All';
  String? _selDepartment = 'All';
  String? _selYear       = 'All';
  String? _selMonth      = 'All';
  String? _selStatus     = 'All';
  String? _selPayment    = 'All';
  String  _searchQuery   = '';

  bool _loadingClaims = false;
  bool _loadingUsers  = false;
  bool _loadingDepts  = false;
  String? _error;

  List<ExpenseClaim> _allClaims   = [];
  List<String>       _userNames   = ['All'];
  List<String>       _departments = ['All'];
  Map<String, String> _empDeptMap = {};

  @override
  void initState() {
    super.initState();
    _fetchUsers();
    _fetchDepartments();
    _fetchClaims();
  }

  Future<void> _fetchUsers() async {
    setState(() => _loadingUsers = true);
    try {
      final token = await AuthService.getToken();
      final headers = {'Authorization': 'Bearer ${token ?? ''}', 'Accept': 'application/json'};

      http.Response res = await http.get(
        Uri.parse('$_baseUrl/api/Master/User/GetAllEmployees?username=eadmin'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      if (res.statusCode != 200) {
        res = await http.get(
          Uri.parse('$_baseUrl/api/Master/User/GetAllUserInfo'),
          headers: headers,
        ).timeout(const Duration(seconds: 30));
      }

      if (res.statusCode == 200) {
        final dynamic d = jsonDecode(res.body);
        final List<dynamic> list = d is List ? d : (d['data'] ?? d['result'] ?? d['employees'] ?? d['users'] ?? []);
        final names = list
            .map((u) => (u['empName'] ?? u['userName'] ?? u['fullName'] ?? u['name'] ?? '').toString().trim())
            .where((n) => n.isNotEmpty)
            .toSet().toList()..sort();
        if (mounted) setState(() => _userNames = ['All', ...names]);
      }
    } catch (e) { debugPrint('fetchUsers: $e'); }
    finally { if (mounted) setState(() => _loadingUsers = false); }
  }

  Future<void> _fetchDepartments() async {
    setState(() => _loadingDepts = true);
    try {
      final token = await AuthService.getToken();
      final headers = {'Authorization': 'Bearer ${token ?? ''}', 'Accept': 'application/json'};

      http.Response res = await http.get(
        Uri.parse('$_baseUrl/api/Master/User/GetAllEmployees?username=eadmin'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      if (res.statusCode != 200) {
        res = await http.get(
          Uri.parse('$_baseUrl/api/Master/User/GetAllDepartments?username=eadmin'),
          headers: headers,
        ).timeout(const Duration(seconds: 30));
      }

      if (res.statusCode == 200) {
        final dynamic d = jsonDecode(res.body);
        final List<dynamic> list = d is List ? d : (d['data'] ?? d['result'] ?? d['departments'] ?? d['users'] ?? []);

        final depts = list
            .map((u) => (u['deptName'] ?? u['departmentName'] ?? u['department'] ?? u['name'] ?? u['dept'] ?? '').toString().trim())
            .where((n) => n.isNotEmpty)
            .toSet().toList()..sort();

        final Map<String, String> deptMap = {};
        for (final u in list) {
          final empName = (u['empName'] ?? u['userName'] ?? u['fullName'] ?? u['name'] ?? '').toString().trim();
          final dept    = (u['deptName'] ?? u['departmentName'] ?? u['department'] ?? u['dept'] ?? '').toString().trim();
          if (empName.isNotEmpty && dept.isNotEmpty) deptMap[empName] = dept;
        }

        if (mounted) setState(() {
          _departments = ['All', ...depts];
          _empDeptMap  = deptMap;
        });
      }
    } catch (e) { debugPrint('fetchDepts: $e'); }
    finally { if (mounted) setState(() => _loadingDepts = false); }
  }

  Future<void> _fetchClaims() async {
    setState(() { _loadingClaims = true; _error = null; });
    try {
      final token = await AuthService.getToken();
      final res = await http.get(
        Uri.parse('$_baseUrl/api/Module/Expense/GetExpenseClaimReport?expenseId=All&year=2026&empName=All&userName=All'),
        headers: {'Authorization': 'Bearer ${token ?? ''}', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      if (res.statusCode == 200) {
        final dynamic d = jsonDecode(res.body);
        final List<dynamic> list = d is List ? d : (d['data'] ?? d['result'] ?? d['items'] ?? []);
        if (mounted) {
          setState(() {
            _allClaims   = list.map((e) => ExpenseClaim.fromJson(e as Map<String, dynamic>)).toList();
            _currentPage = 1;
          });
        }
      } else {
        if (mounted) setState(() => _error = 'Failed to load (${res.statusCode})');
      }
    } catch (e) {
      debugPrint('fetchClaims: $e');
      if (mounted) setState(() => _error = 'Connection failed. Please check your network.');
    } finally {
      if (mounted) setState(() => _loadingClaims = false);
    }
  }

  List<ExpenseClaim> get _filtered {
    final q = _searchQuery.toLowerCase();
    return _allClaims.where((c) {
      final matchQ    = q.isEmpty || c.id.toLowerCase().contains(q) || c.employee.toLowerCase().contains(q) || c.department.toLowerCase().contains(q) || c.expenseType.toLowerCase().contains(q) || c.description.toLowerCase().contains(q);
      final matchUser = _selUsername   == 'All' || c.employee == _selUsername;
      final empDept   = _empDeptMap[c.employee] ?? c.department;
      final matchDept = _selDepartment == 'All' || empDept == _selDepartment;
      final matchYear = _selYear  == 'All' || c.expenseDate.contains(_selYear!);
      final matchMon  = _selMonth == 'All' || c.expenseDate.contains(_selMonth!);
      final matchStat = _selStatus  == 'All' || c.approvalStatus == _selStatus;
      final matchPay  = _selPayment == 'All' || c.paymentStatus  == _selPayment;
      return matchQ && matchUser && matchDept && matchYear && matchMon && matchStat && matchPay;
    }).toList();
  }

  List<ExpenseClaim> get _paged {
    final list  = _filtered;
    final start = (_currentPage - 1) * _itemsPerPage;
    final end   = start + _itemsPerPage;
    if (start >= list.length) return [];
    return list.sublist(start, end > list.length ? list.length : end);
  }

  int get _totalPages => (_filtered.length / _itemsPerPage).ceil().clamp(1, 9999);

  void _openSheet({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DropdownSheet(
        hint: hint, value: value, items: items, primary: _primary,
        onChanged: (v) { onChanged(v); Navigator.pop(context); },
      ),
    );
  }

  Widget _dropBox({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    bool loading = false,
  }) {
    final hasValue = value != null && value != 'All';
    if (loading) {
      return Container(
        height: 38,
        decoration: BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.circular(8), border: Border.all(color: _border)),
        child: const Center(child: SizedBox(width: 16, height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: _primary))),
      );
    }
    return GestureDetector(
      onTap: () => _openSheet(hint: hint, value: value, items: items, onChanged: onChanged),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: hasValue ? _primary.withAlpha(10) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: hasValue ? _primary.withAlpha(115) : _border,
            width: hasValue ? 1.5 : 1.0,
          ),
        ),
        child: Row(children: [
          Expanded(child: Text(
            value ?? hint,
            style: TextStyle(fontSize: 12,
                fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                color: hasValue ? _textDark : Colors.grey.shade400),
            overflow: TextOverflow.ellipsis,
          )),
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
                color: hasValue ? _primary.withAlpha(26) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(5)),
            child: Icon(Icons.keyboard_arrow_down_rounded, size: 15,
                color: hasValue ? _primary : Colors.grey.shade400),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return BodyPage(
      title: const Center(
        child: Text('EXPENSE CLAIM REPORT',
            style: TextStyle(color: Colors.white, fontSize: 15,
                fontWeight: FontWeight.w700, letterSpacing: 0.8)),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white, size: 22),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
        const SizedBox(width: 8),
      ],
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          children: [
            SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: _buildFilters(),
            ),
            Expanded(child: _buildList()),
            if (!_loadingClaims && _totalPages > 1) _buildPagination(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          height: 42,
          decoration: BoxDecoration(color: _surface,
              borderRadius: BorderRadius.circular(10), border: Border.all(color: _border)),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, size: 18, color: _primary),
              hintText: 'Search by ID, employee, type...',
              hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 11),
            ),
            onChanged: (v) => setState(() { _searchQuery = v; _currentPage = 1; }),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _filterCol('Username',
              _dropBox(hint: 'Username', value: _selUsername, items: _userNames,
                  loading: _loadingUsers,
                  onChanged: (v) => setState(() { _selUsername = v; _currentPage = 1; })))),
          const SizedBox(width: 10),
          Expanded(child: _filterCol('Department',
              _dropBox(hint: 'Department', value: _selDepartment, items: _departments,
                  loading: _loadingDepts,
                  onChanged: (v) => setState(() { _selDepartment = v; _currentPage = 1; })))),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _filterCol('Year',
              _dropBox(hint: 'Year', value: _selYear,
                  items: const ['All', '2024', '2025', '2026', '2027'],
                  onChanged: (v) => setState(() { _selYear = v; _currentPage = 1; })))),
          const SizedBox(width: 10),
          Expanded(child: _filterCol('Month',
              _dropBox(hint: 'Month', value: _selMonth,
                  items: const ['All', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
                  onChanged: (v) => setState(() { _selMonth = v; _currentPage = 1; })))),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _filterCol('Status',
              _dropBox(hint: 'Status', value: _selStatus,
                  items: const ['All', 'Waiting', 'Approved', 'Rejected'],
                  onChanged: (v) => setState(() { _selStatus = v; _currentPage = 1; })))),
          const SizedBox(width: 10),
          Expanded(child: _filterCol('Payment',
              _dropBox(hint: 'Payment', value: _selPayment,
                  items: const ['All', 'Paid', 'Pending', 'Unpaid'],
                  onChanged: (v) => setState(() { _selPayment = v; _currentPage = 1; })))),
        ]),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity, height: 38,
          child: ElevatedButton.icon(
            onPressed: () { _fetchUsers(); _fetchDepartments(); _fetchClaims(); },
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Refresh Data', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary, foregroundColor: Colors.white, elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _filterCol(String label, Widget child) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
          color: Colors.blueGrey.shade400)),
      const SizedBox(height: 5),
      child,
    ]);
  }

  Widget _buildList() {
    if (_loadingClaims) return const Center(child: CircularProgressIndicator(color: _primary));
    if (_error != null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.wifi_off_rounded, size: 40, color: Colors.grey.shade300),
        const SizedBox(height: 12),
        Text(_error!, style: const TextStyle(fontSize: 13, color: _textMuted), textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _fetchClaims,
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text('Retry'),
          style: ElevatedButton.styleFrom(backgroundColor: _primary, foregroundColor: Colors.white,
              elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        ),
      ]));
    }
    final paged = _paged;
    if (paged.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.inbox_outlined, size: 40, color: Colors.grey.shade300),
        const SizedBox(height: 8),
        const Text('No records found', style: TextStyle(color: _textMuted, fontSize: 13)),
      ]));
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: paged.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _buildCard(paged[i]),
    );
  }

  Widget _buildCard(ExpenseClaim c) {
    final sc = _statusColor(c.approvalStatus);
    final isPaid = c.paymentStatus.toLowerCase() == 'paid';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: InkWell(
        onTap: () => _showDetail(c),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            Container(
              height: 5,
              decoration: BoxDecoration(
                color: sc,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: _primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.receipt_long_rounded, size: 16, color: _primary),
                          ),
                          const SizedBox(width: 8),
                          Text(c.id,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 14,
                              color: _primary, letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: sc.withAlpha(20),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: sc.withAlpha(60)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(width: 6, height: 6,
                                decoration: BoxDecoration(color: sc, shape: BoxShape.circle)),
                            const SizedBox(width: 5),
                            Text(c.approvalStatus.toUpperCase(),
                              style: TextStyle(color: sc, fontWeight: FontWeight.w800,
                                  fontSize: 10, letterSpacing: 0.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),
                  Divider(height: 1, color: _border),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [_primary.withAlpha(40), _primary.withAlpha(20)],
                            begin: Alignment.topLeft, end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.person_rounded, size: 22, color: _primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.employee,
                              style: const TextStyle(fontWeight: FontWeight.w800,
                                  fontSize: 13.5, color: _textDark),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Icon(Icons.label_outline_rounded, size: 11, color: Colors.grey.shade400),
                                const SizedBox(width: 3),
                                Text(c.expenseType,
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${c.currency} ${c.totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w900,
                                fontSize: 15, color: _textDark),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: isPaid ? Colors.green.withAlpha(20) : Colors.orange.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(c.paymentStatus.toUpperCase(),
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800,
                                  color: isPaid ? Colors.green : Colors.orange, letterSpacing: 0.3),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _border),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 12, color: _textMuted),
                            const SizedBox(width: 5),
                            Text(c.expenseDate,
                              style: const TextStyle(fontSize: 11, color: _textMuted,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),

                      GestureDetector(
                        onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => ExpenseReviewPage(claim: c)),
                        ),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: _primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _primary.withAlpha(60), width: 1.2),
                          ),
                          child: const Icon(Icons.info, color: _primary, size: 18),
                        ),
                      ),

                      const SizedBox(width: 10),

                      GestureDetector(
                        onTap: () => showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            title: const Text('Delete Record',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            content: Text('Are you sure you want to delete ${c.id}?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() => _allClaims.remove(c));
                                  Navigator.pop(ctx);
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red, elevation: 0),
                                child: const Text('Delete',
                                    style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        ),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444).withAlpha(20),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFEF4444).withAlpha(60), width: 1.2),
                          ),
                          child: const Icon(Icons.delete_outline_rounded,
                              color: Color(0xFFEF4444), size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PaginationWidget(
        currentPage: _currentPage, totalPages: _totalPages,
        onPrev: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
        onNext: _currentPage < _totalPages ? () => setState(() => _currentPage++) : null,
        onPageTap: (p) => setState(() => _currentPage = p),
      ),
    );
  }

  void _showDetail(ExpenseClaim claim) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(builder: (ctx, setSheet) {
        final isPending = claim.approvalStatus == 'Waiting';
        final sc = _statusColor(claim.approvalStatus);

        void changeStatus(String s) {
          final color = s == 'Approved' ? Colors.green : Colors.red;
          showDialog(context: ctx, builder: (d) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(children: [
              Icon(s == 'Approved' ? Icons.check_circle_outline : Icons.cancel_outlined,
                  color: color, size: 22),
              const SizedBox(width: 8),
              Text('${s == 'Approved' ? 'Approve' : 'Reject'} Claim',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ]),
            content: Text(
                'Are you sure you want to ${s == 'Approved' ? 'approve' : 'reject'} ${claim.id}?',
                style: const TextStyle(fontSize: 13, color: _textMuted)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d),
                  child: const Text('Cancel', style: TextStyle(color: _textMuted))),
              ElevatedButton(
                onPressed: () {
                  setState(() => claim.approvalStatus = s);
                  setSheet(() {});
                  Navigator.pop(d);
                },
                style: ElevatedButton.styleFrom(backgroundColor: color, elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                child: Text(s == 'Approved' ? 'Approve' : 'Reject',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ));
        }

        return Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.88),
          decoration: const BoxDecoration(color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2))),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              decoration: BoxDecoration(color: _primary.withAlpha(15),
                  border: Border(bottom: BorderSide(color: _border))),
              child: Row(children: [
                Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: _primary.withAlpha(31),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.receipt_long_rounded, color: _primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(claim.id, style: const TextStyle(fontSize: 15,
                      fontWeight: FontWeight.bold, color: _textDark)),
                  Text(claim.employee, style: const TextStyle(fontSize: 12, color: _textMuted)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: sc.withAlpha(26),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(claim.approvalStatus.toUpperCase(),
                      style: TextStyle(color: sc, fontWeight: FontWeight.w900, fontSize: 10)),
                ),
              ]),
            ),
            Flexible(child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: _surface,
                      borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
                  child: Column(children: [
                    Row(children: [
                      Expanded(child: _cell(Icons.person_outline, 'Employee', claim.employee)),
                      const SizedBox(width: 12),
                      Expanded(child: _cell(Icons.event_outlined, 'Expense Date', claim.expenseDate)),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _cell(Icons.category_outlined, 'Type', claim.expenseType)),
                      const SizedBox(width: 12),
                      Expanded(child: _cell(Icons.attach_money, 'Currency', claim.currency)),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _cell(Icons.receipt_outlined, 'VAT', claim.vatStatus)),
                      const SizedBox(width: 12),
                      Expanded(child: _cell(Icons.payments_outlined, 'Payment', claim.paymentStatus)),
                    ]),
                    const SizedBox(height: 12),
                    _cell(Icons.monetization_on_outlined, 'Total Amount',
                        '${claim.currency} ${claim.totalAmount.toStringAsFixed(2)}'),
                  ]),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity, padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: _surface,
                      borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: const [
                      Icon(Icons.description_outlined, size: 14, color: _textMuted),
                      SizedBox(width: 6),
                      Text('Description', style: TextStyle(fontSize: 11,
                          color: _textMuted, fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 6),
                    Text(claim.description, style: const TextStyle(fontSize: 13,
                        fontWeight: FontWeight.w600, color: _textDark)),
                  ]),
                ),
              ]),
            )),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: isPending
                  ? Row(children: [
                Expanded(child: SizedBox(height: 44, child: ElevatedButton.icon(
                  onPressed: () => changeStatus('Rejected'),
                  icon: const Icon(Icons.close, size: 16, color: Colors.white),
                  label: const Text('Reject', style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444),
                      elevation: 0, shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                ))),
                const SizedBox(width: 12),
                Expanded(child: SizedBox(height: 44, child: ElevatedButton.icon(
                  onPressed: () => changeStatus('Approved'),
                  icon: const Icon(Icons.check, size: 16, color: Colors.white),
                  label: const Text('Approve', style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF22C55E),
                      elevation: 0, shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                ))),
              ])
                  : SizedBox(width: double.infinity, height: 44, child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(backgroundColor: _primary, elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Close',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              )),
            ),
          ]),
        );
      }),
    );
  }

  Widget _cell(IconData icon, String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, size: 13, color: _textMuted), const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, color: _textMuted,
            fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
          color: _textDark), overflow: TextOverflow.ellipsis),
    ]);
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'Approved': return const Color(0xFF22C55E);
      case 'Rejected': return const Color(0xFFEF4444);
      default:         return const Color(0xFFF59E0B);
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Dropdown Sheet
// ═══════════════════════════════════════════════════════════════════════════════
class _DropdownSheet extends StatefulWidget {
  final String hint;
  final String? value;
  final List<String> items;
  final Color primary;
  final ValueChanged<String> onChanged;

  const _DropdownSheet({
    required this.hint, required this.value,
    required this.items, required this.primary, required this.onChanged,
  });

  @override
  State<_DropdownSheet> createState() => _DropdownSheetState();
}

class _DropdownSheetState extends State<_DropdownSheet> {
  final TextEditingController _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final keyboard   = MediaQuery.of(context).viewInsets.bottom;
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final maxH       = (MediaQuery.of(context).size.height - keyboard) * 0.65;

    final filtered = _query.isEmpty
        ? widget.items
        : widget.items.where((i) => i.toLowerCase().contains(_query.toLowerCase())).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Container(
        constraints: BoxConstraints(maxHeight: maxH),
        decoration: const BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2))),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(children: [
              Container(width: 32, height: 32,
                decoration: BoxDecoration(color: widget.primary.withAlpha(26),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.list_alt_rounded, color: widget.primary, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('Select ${widget.hint}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E)))),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(width: 30, height: 30,
                  decoration: BoxDecoration(color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.close_rounded, size: 16, color: Colors.grey.shade600),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          if (widget.items.length > 5)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 40, padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200)),
                child: Row(children: [
                  Icon(Icons.search_rounded, size: 16, color: Colors.grey.shade400),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(
                    controller: _ctrl,
                    onChanged: (q) => setState(() => _query = q),
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                      border: InputBorder.none, isDense: true,
                    ),
                  )),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () { _ctrl.clear(); setState(() => _query = ''); },
                      child: Icon(Icons.cancel, size: 15, color: Colors.grey.shade400),
                    ),
                ]),
              ),
            ),
          if (widget.items.length > 5) const SizedBox(height: 8),
          Divider(height: 1, color: Colors.grey.shade100),
          Flexible(
            child: filtered.isEmpty
                ? Padding(padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.search_off_rounded, size: 32, color: Colors.grey.shade300),
                  const SizedBox(height: 8),
                  Text('No results', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
                ]))
                : ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final item       = filtered[i];
                final isSelected = item == widget.value;
                return InkWell(
                  onTap: () => widget.onChanged(item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    color: isSelected ? widget.primary.withAlpha(13) : Colors.transparent,
                    child: Row(children: [
                      Container(
                        width: 26, height: 26,
                        decoration: BoxDecoration(
                            color: isSelected ? widget.primary : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(7)),
                        child: isSelected
                            ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                            : Center(child: Text('${i + 1}',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                                color: Colors.grey.shade500))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(item,
                          style: TextStyle(fontSize: 13.5,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              color: isSelected ? widget.primary : const Color(0xFF2D2D2D)))),
                      if (isSelected)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: widget.primary.withAlpha(26),
                              borderRadius: BorderRadius.circular(6)),
                          child: Text('Selected',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                                  color: widget.primary)),
                        ),
                    ]),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: safeBottom + 12),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Model
// ═══════════════════════════════════════════════════════════════════════════════
class ExpenseClaim {
  final String id, expenseDate, employee, department,
      expenseType, currency, vatStatus, paymentStatus, description;
  final double totalAmount;
  String approvalStatus;
  String attachment;
  String attachmentInfo; // base64 data from API

  ExpenseClaim({
    required this.id,
    required this.expenseDate,
    required this.employee,
    required this.department,
    required this.expenseType,
    required this.currency,
    required this.totalAmount,
    required this.vatStatus,
    required this.paymentStatus,
    required this.description,
    required this.approvalStatus,
    this.attachment = '',
    this.attachmentInfo = '',
  });

  factory ExpenseClaim.fromJson(Map<String, dynamic> j) {
    // API fields:
    // empId, empName, expenseDate, expenseType, currency,
    // totalAmount, vatStatus, paymentStatus, approvalStatus,
    // description, attachment, attachmentInfo, createdBy

    String getString(List<String> keys, [String fb = '']) {
      for (final k in keys) {
        if (j[k] != null && j[k].toString().isNotEmpty) return j[k].toString();
      }
      return fb;
    }

    String rawDate = getString(['expenseDate']);
    if (rawDate.contains('T')) rawDate = rawDate.split('T').first;

    return ExpenseClaim(
      id:             getString(['id', 'expenseId', 'expense_id', 'no'], '-'),
      expenseDate:    rawDate.isEmpty ? '-' : rawDate,
      employee:       getString(['empName']),
      department:     getString(['deptName', 'department', 'dept'], ''),
      expenseType:    getString(['expenseType'], '-'),
      currency:       getString(['currency'], 'USD'),
      totalAmount:    double.tryParse(j['totalAmount']?.toString() ?? '0') ?? 0,
      vatStatus:      getString(['vatStatus'], '-'),
      paymentStatus:  getString(['paymentStatus'], 'Pending'),
      description:    getString(['description'], ''),
      approvalStatus: getString(['approvalStatus'], 'Waiting'),
      attachment:     getString(['attachment'], ''),
      attachmentInfo: getString(['attachmentInfo'], ''),
    );
  }
}