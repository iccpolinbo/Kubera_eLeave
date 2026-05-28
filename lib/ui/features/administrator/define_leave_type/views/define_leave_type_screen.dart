import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../../data/services/auth_service.dart';
import '../../../../shared_widgets/pagination.dart';
import '../../../body/views/body_screen.dart';

class DefineLeaveTypePage extends StatefulWidget {
  const DefineLeaveTypePage({super.key});

  @override
  State<DefineLeaveTypePage> createState() => _DefineLeaveTypePageState();
}

class _DefineLeaveTypePageState extends State<DefineLeaveTypePage> {
  static const Color _primary = Color(0xFF1A73E8);
  static const Color _green   = Color(0xFF43A047);
  static const Color _red     = Color(0xFFE53935);
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  int currentPage = 1;
  static const int _itemsPerPage = 5;

  final TextEditingController _searchController = TextEditingController();

  // ── API state ──────────────────────────────────────────────────────────────
  bool _isLoading = false;
  String? _error;
  List<Map<String, dynamic>> leaveTypes = [];

  // ── Form controllers ───────────────────────────────────────────────────────
  final codeCtrl      = TextEditingController();
  final leaveTypeCtrl = TextEditingController();
  final nameCtrl      = TextEditingController();
  final allowCtrl     = TextEditingController();
  String selectedStatus = 'Yes';

  // Track which item is being deleted
  String? _deletingId;

  @override
  void initState() {
    super.initState();
    _fetchLeaveTypes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    codeCtrl.dispose();
    leaveTypeCtrl.dispose();
    nameCtrl.dispose();
    allowCtrl.dispose();
    super.dispose();
  }

  // ── GET ───────────────────────────────────────────────────────────────────
  Future<void> _fetchLeaveTypes() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final token = await AuthService.getToken();
      final res = await http.get(
        Uri.parse('$_baseUrl/api/Master/AttributeRule/GetAll'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (res.statusCode == 200) {
        final dynamic d = jsonDecode(res.body);
        final List<dynamic> list = d is List ? d : (d['data'] ?? d['result'] ?? d['items'] ?? []);
        if (mounted) {
          setState(() {
            leaveTypes = list.map((e) => _mapRecord(e as Map<String, dynamic>)).toList();
          });
        }
      } else {
        if (mounted) setState(() => _error = 'Failed to load (${res.statusCode})');
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Connection failed. Please check your network.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Map record ────────────────────────────────────────────────────────────
  Map<String, dynamic> _mapRecord(Map<String, dynamic> j) {
    String get(List<String> keys, [String fb = '']) {
      for (final k in keys) {
        if (j[k] != null && j[k].toString().isNotEmpty) return j[k].toString();
      }
      return fb;
    }

    String activeVal = 'Yes';
    final rawActive = j['active'] ?? j['isActive'];
    if (rawActive != null) {
      final s = rawActive.toString().toLowerCase();
      activeVal = (s == 'true' || s == 'yes' || s == '1' || s == 'active') ? 'Yes' : 'No';
    }

    String rawDate = get(['createDate', 'createdDate', 'created_date', 'createdAt']);
    if (rawDate.contains('T')) rawDate = rawDate.split('T').first;

    return {
      'id':         get(['id', 'attributeRuleId', 'ruleId', 'leaveTypeId']),
      'code':       get(['code']),
      'name':       get(['type', 'description', 'name', 'leaveName']),
      'leaveType':  get(['type', 'leaveName']),
      'allowance':  get(['allowedDays', 'allowance', 'days', 'maxDays']),
      'active':     activeVal,
      'createDate': rawDate.isEmpty ? '-' : rawDate,
      '_raw':       j,
    };
  }

  // ── Username helper ───────────────────────────────────────────────────────
  Future<String> _getUsername() async {
    try {
      final info = await AuthService.getUserInfo();
      return info['UserName'] ?? info['username'] ?? info['userName'] ??
          info['user_name'] ?? info['empName'] ?? info['name'] ??
          info['fullName'] ?? info['email'] ?? '';
    } catch (_) { return ''; }
  }

  // ── POST ──────────────────────────────────────────────────────────────────
  Future<void> _createLeaveType() async {
    setState(() => _isLoading = true);
    try {
      final token    = await AuthService.getToken();
      final username = await _getUsername();
      final body = {
        'type':        leaveTypeCtrl.text.trim(),
        'code':        codeCtrl.text.trim(),
        'description': nameCtrl.text.trim(),
        'allowedDays': int.tryParse(allowCtrl.text.trim()) ?? 0,
        'createBy':    username,
        'active':      selectedStatus,
      };
      final res = await http.post(
        Uri.parse('$_baseUrl/api/Master/AttributeRule'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) Navigator.pop(context);
        await _fetchLeaveTypes();
        _showSnack('Leave type created successfully', _green);
      } else {
        _showSnack('Failed to create (${res.statusCode})', _red);
      }
    } catch (_) {
      _showSnack('Connection failed', _red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── PUT ───────────────────────────────────────────────────────────────────
  Future<void> _updateLeaveType(Map<String, dynamic> item) async {
    setState(() => _isLoading = true);
    try {
      final token    = await AuthService.getToken();
      final username = await _getUsername();
      final id       = item['id'];
      final body = {
        'id':          id,
        'type':        leaveTypeCtrl.text.trim(),
        'code':        codeCtrl.text.trim(),
        'description': nameCtrl.text.trim(),
        'allowedDays': int.tryParse(allowCtrl.text.trim()) ?? 0,
        'createBy':    username,
        'active':      selectedStatus,
      };
      final res = await http.put(
        Uri.parse('$_baseUrl/api/Master/AttributeRule/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      if (res.statusCode == 200 || res.statusCode == 204) {
        if (mounted) Navigator.pop(context);
        await _fetchLeaveTypes();
        _showSnack('Leave type updated successfully', _green);
      } else {
        _showSnack('Failed to update (${res.statusCode})', _red);
      }
    } catch (_) {
      _showSnack('Connection failed', _red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── DELETE with API ────────────────────────────────────────────────────────
  Future<void> _deleteLeaveType(String id, String name) async {
    // Set which item is being deleted
    setState(() => _deletingId = id);

    try {
      final token = await AuthService.getToken();
      final res = await http.delete(
        Uri.parse('$_baseUrl/api/Master/AttributeRule/$id'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (mounted) {
        if (res.statusCode == 200 || res.statusCode == 204) {
          // Remove from UI after successful API deletion
          setState(() {
            leaveTypes.removeWhere((item) => item['id'] == id);
            // Adjust pagination
            final totalPages = (_filteredList.length / _itemsPerPage).ceil().clamp(1, 999);
            if (currentPage > totalPages) currentPage = totalPages;
          });
          _showSnack('Leave type "$name" deleted successfully', _green);
        } else {
          _showSnack('Failed to delete (${res.statusCode})', _red);
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Connection failed. Please try again.', _red);
      }
    } finally {
      if (mounted) setState(() => _deletingId = null);
    }
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Filtered list ─────────────────────────────────────────────────────────
  List<Map<String, dynamic>> get _filteredList {
    final q = _searchController.text.toLowerCase().trim();
    if (q.isEmpty) return leaveTypes;
    return leaveTypes.where((item) {
      return (item['name']?.toString().toLowerCase().contains(q) ?? false) ||
          (item['code']?.toString().toLowerCase().contains(q) ?? false) ||
          (item['allowance']?.toString().toLowerCase().contains(q) ?? false) ||
          (item['active']?.toString().toLowerCase().contains(q) ?? false);
    }).toList();
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final filtered   = _filteredList;
    final totalPages = (filtered.length / _itemsPerPage).ceil().clamp(1, 999);
    final startIndex = (currentPage - 1) * _itemsPerPage;
    final paginated  = filtered.skip(startIndex).take(_itemsPerPage).toList();

    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE TYPES',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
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
      ],
      child: SafeArea(
        top: false,
        bottom: false,
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                // ── Search + Add ─────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Row(
                    children: [
                      // Search
                      Expanded(
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(10),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => currentPage = 1),
                            decoration: InputDecoration(
                              hintText: 'Search leave types...',
                              hintStyle: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 13,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey.shade400,
                                size: 20,
                              ),
                              border: InputBorder.none,
                              contentPadding:
                              const EdgeInsets.symmetric(vertical: 13),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                icon: Icon(Icons.close,
                                    size: 16,
                                    color: Colors.grey.shade400),
                                onPressed: () => setState(() {
                                  _searchController.clear();
                                  currentPage = 1;
                                }),
                              )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Add button
                      GestureDetector(
                        onTap: _isLoading ? null : () => _showFormSheet(),
                        child: Container(
                          height: 46,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(
                            color: _primary,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: _primary.withAlpha(70),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.add_rounded,
                                  color: Colors.white, size: 20),
                              SizedBox(width: 6),
                              Text(
                                'New',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Summary row ──────────────────────────────────────────
                if (!_isLoading && _error == null && leaveTypes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        Icon(Icons.list_alt_outlined,
                            size: 14, color: Colors.grey.shade400),
                        const SizedBox(width: 6),
                        Text(
                          '${filtered.length} record${filtered.length == 1 ? '' : 's'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                // ── Body ────────────────────────────────────────────────
                Expanded(child: _buildBody(filtered, paginated)),

                // ── Pagination ───────────────────────────────────────────
                if (!_isLoading && filtered.isNotEmpty)
                  _buildPagination(totalPages),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────────
  Widget _buildBody(
      List<Map<String, dynamic>> filtered,
      List<Map<String, dynamic>> paginated,
      ) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _primary, strokeWidth: 2.5),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.wifi_off_rounded,
                    size: 30, color: Colors.grey.shade400),
              ),
              const SizedBox(height: 16),
              Text(
                _error!,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _fetchLeaveTypes,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: _primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text('Retry',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search_off_rounded,
                  size: 30, color: Colors.grey.shade400),
            ),
            const SizedBox(height: 12),
            Text(
              _searchController.text.isNotEmpty
                  ? 'No results for "${_searchController.text}"'
                  : 'No records found',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      itemCount: paginated.length,
      itemBuilder: (_, i) => _buildCard(paginated[i]),
    );
  }

  // ── Card ──────────────────────────────────────────────────────────────────
  Widget _buildCard(Map<String, dynamic> item) {
    final bool isActive = item['active'] == 'Yes';
    final bool isDeleting = _deletingId == item['id'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(51),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Icon circle ────────────────────────────────────────────
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _primary.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.event_note_outlined,
                  color: _primary,
                  size: 20,
                ),
              ),
            ),

            const SizedBox(width: 14),

            // ── Content ─────────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    item['name'].isEmpty ? '-' : item['name'],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Code + Allowance chips
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _metaChip(
                        Icons.code_outlined,
                        item['code'].isEmpty ? '-' : item['code'],
                        Colors.blueGrey,
                      ),
                      _metaChip(
                        Icons.calendar_today_outlined,
                        '${item['allowance'].isEmpty ? '0' : item['allowance']} days',
                        _primary,
                      ),
                      if (item['createDate'] != '-')
                        _metaChip(
                          Icons.access_time_outlined,
                          item['createDate'],
                          Colors.grey,
                        ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Active badge + action buttons
                  Row(
                    children: [
                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFFE8F5E9)
                              : const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isActive ? _green : _red,
                          ),
                        ),
                      ),

                      const Spacer(),

                      // Edit button
                      _actionBtn(
                        icon: Icons.edit_outlined,
                        color: _primary,
                        onTap: isDeleting ? null : () => _showFormSheet(item: item),
                      ),

                      const SizedBox(width: 8),

                      // Delete button with loading state
                      _actionBtn(
                        icon: isDeleting ? Icons.hourglass_empty : Icons.delete_outline,
                        color: _red,
                        onTap: isDeleting ? null : () => _confirmDelete(item['id'], item['name']),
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

  Widget _metaChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color.withAlpha(180)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color.withAlpha(200),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withAlpha(70)),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  // ── Form sheet ────────────────────────────────────────────────────────────
  void _showFormSheet({Map<String, dynamic>? item}) {
    final isEdit = item != null;
    if (isEdit) {
      leaveTypeCtrl.text = item['leaveType'] ?? '';
      codeCtrl.text      = item['code'] ?? '';
      nameCtrl.text      = item['name'] ?? '';
      allowCtrl.text     = item['allowance'] ?? '';
      selectedStatus     = item['active'] ?? 'Yes';
    } else {
      leaveTypeCtrl.clear();
      codeCtrl.clear();
      nameCtrl.clear();
      allowCtrl.clear();
      selectedStatus = 'Yes';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Sheet header
                Row(
                  children: [
                    Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: _primary.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.event_available_outlined,
                          color: _primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEdit ? 'Update Leave Type' : 'New Leave Type',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          Text(
                            isEdit
                                ? 'Edit the details below'
                                : 'Fill in the details below',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        width: 30, height: 30,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.close_rounded,
                            size: 16, color: Colors.grey.shade600),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                Divider(color: Colors.grey.shade100),
                const SizedBox(height: 16),

                // Fields
                _fieldLabel('Leave Type', Icons.category_outlined),
                const SizedBox(height: 6),
                _inputField(leaveTypeCtrl, 'e.g. Annual Leave'),

                const SizedBox(height: 14),
                _fieldLabel('Code', Icons.code_outlined),
                const SizedBox(height: 6),
                _inputField(codeCtrl, 'e.g. AL'),

                const SizedBox(height: 14),
                _fieldLabel('Description', Icons.description_outlined),
                const SizedBox(height: 6),
                _inputField(nameCtrl, 'Short description...'),

                const SizedBox(height: 14),
                _fieldLabel('Allowed Days', Icons.calendar_today_outlined),
                const SizedBox(height: 6),
                _inputField(allowCtrl, 'e.g. 12',
                    isNum: true),

                const SizedBox(height: 16),
                _fieldLabel('Status', Icons.toggle_on_outlined),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _statusOption(setSheet, 'Yes', 'Active',   _green),
                    const SizedBox(width: 12),
                    _statusOption(setSheet, 'No',  'Inactive', _red),
                  ],
                ),

                const SizedBox(height: 24),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isLoading
                        ? null
                        : () {
                      if (codeCtrl.text.trim().isEmpty) {
                        _showSnack('Please enter a code', _red);
                        return;
                      }
                      if (nameCtrl.text.trim().isEmpty) {
                        _showSnack('Please enter a description', _red);
                        return;
                      }
                      isEdit
                          ? _updateLeaveType(item!)
                          : _createLeaveType();
                    },
                    child: _isLoading
                        ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5),
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isEdit
                              ? Icons.save_outlined
                              : Icons.add_circle_outline,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isEdit ? 'Update' : 'Create',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Confirm delete dialog ─────────────────────────────────────────────────
  void _confirmDelete(String id, String name) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64, height: 64,
              decoration: const BoxDecoration(
                  color: Color(0xFFFFEBEE), shape: BoxShape.circle),
              child: const Icon(Icons.delete_outline, color: _red, size: 32),
            ),
            const SizedBox(height: 16),
            const Text(
              'Delete Leave Type',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Are you sure you want to delete "$name"?\nThis action cannot be undone.',
              style: const TextStyle(fontSize: 13, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel',
                style: TextStyle(color: Colors.grey.shade500)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _red,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(dialogContext); // Close dialog
              _deleteLeaveType(id, name); // Call API delete
            },
            child: const Text('Delete',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ── Pagination ────────────────────────────────────────────────────────────
  Widget _buildPagination(int totalPages) {
    return PaginationWidget(
      currentPage: currentPage,
      totalPages: totalPages,
      onPrev: currentPage > 1 ? () => setState(() => currentPage--) : null,
      onNext: currentPage < totalPages
          ? () => setState(() => currentPage++)
          : null,
      onPageTap: (p) => setState(() => currentPage = p),
    );
  }

  // ── Reusable form widgets ─────────────────────────────────────────────────
  Widget _fieldLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade500),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _inputField(
      TextEditingController ctrl,
      String hint, {
        bool isNum = false,
      }) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: isNum ? TextInputType.number : TextInputType.text,
        style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle:
          TextStyle(fontSize: 13, color: Colors.grey.shade400),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }

  Widget _statusOption(
      StateSetter setSheet,
      String value,
      String label,
      Color color,
      ) {
    final isSelected = selectedStatus == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setSheet(() => selectedStatus = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withAlpha(26) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade200,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 14,
                color: isSelected ? color : Colors.grey.shade400,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : Colors.grey.shade500,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}