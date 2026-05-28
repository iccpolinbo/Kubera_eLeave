import 'package:flutter/material.dart';
class EmployeePickerSheet extends StatefulWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  const EmployeePickerSheet({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<EmployeePickerSheet> createState() => _EmployeePickerSheetState();
}

class _EmployeePickerSheetState extends State<EmployeePickerSheet> {
  static const Color _primary = Color(0xFF29ABE2);
  static const Color _surface = Color(0xFFF8FAFD);
  static const Color _border = Color(0xFFE4EAF2);
  static const Color _textDark = Color(0xFF1E2A3B);
  static const Color _textMuted = Color(0xFF8C97A8);

  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> get _filtered {
    if (_query.isEmpty) return widget.options;
    final q = _query.toLowerCase();
    return widget.options.where((e) => e.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 16),
            decoration: BoxDecoration(
              color: _border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.person_search_outlined,
                    size: 18,
                    color: _primary,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Employee',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Search by name',
                        style: TextStyle(fontSize: 11, color: _textMuted),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _border),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: _textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              style: const TextStyle(fontSize: 13, color: _textDark),
              decoration: InputDecoration(
                hintText: 'Search employee name...',
                hintStyle: const TextStyle(fontSize: 13, color: _textMuted),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: _textMuted,
                ),
                suffixIcon: _query.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                        child: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: _textMuted,
                        ),
                      )
                    : null,
                filled: true,
                fillColor: _surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _primary, width: 1.5),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                Text(
                  '${filtered.length} employee${filtered.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: _textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _border),
          Flexible(
            child: filtered.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 36,
                          color: Color(0xFFCDD5E0),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'No employees found',
                          style: TextStyle(fontSize: 13, color: _textMuted),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final name = filtered[i];
                      final isSelected = name == widget.selected;
                      final isAll = name == 'All';
                      return InkWell(
                        onTap: () {
                          widget.onSelect(name);
                          Navigator.pop(context);
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 2,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _primary.withOpacity(0.08)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: isSelected
                                ? Border.all(color: _primary.withOpacity(0.25))
                                : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? _primary.withOpacity(0.15)
                                      : _surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? _primary.withOpacity(0.3)
                                        : _border,
                                  ),
                                ),
                                child: Center(
                                  child: isAll
                                      ? Icon(
                                          Icons.people_alt_outlined,
                                          size: 16,
                                          color: isSelected
                                              ? _primary
                                              : _textMuted,
                                        )
                                      : Text(
                                          name.isNotEmpty
                                              ? name[0].toUpperCase()
                                              : '?',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected
                                                ? _primary
                                                : _textMuted,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w400,
                                    color: isSelected ? _primary : _textDark,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isSelected)
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    color: _primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Generic Simple Picker (Year / Month / Status)
// ═══════════════════════════════════════════════════════════════
class SimplePickerSheet extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  static const Color _primary = Color(0xFF29ABE2);
  static const Color _surface = Color(0xFFF8FAFD);
  static const Color _border = Color(0xFFE4EAF2);
  static const Color _textDark = Color(0xFF1E2A3B);
  static const Color _textMuted = Color(0xFF8C97A8);

  const SimplePickerSheet({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 16),
            decoration: BoxDecoration(
              color: _border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: _primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 11, color: _textMuted),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _border),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: _textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _border),
          Flexible(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: options.length,
              itemBuilder: (_, i) {
                final option = options[i];
                final isSelected = option == selected;
                return InkWell(
                  onTap: () {
                    onSelect(option);
                    Navigator.pop(context);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 2,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _primary.withOpacity(0.08)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: isSelected
                          ? Border.all(color: _primary.withOpacity(0.25))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _primary.withOpacity(0.15)
                                : _surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? _primary.withOpacity(0.3)
                                  : _border,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              option == 'All' ? Icons.select_all_rounded : icon,
                              size: 15,
                              color: isSelected ? _primary : _textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w400,
                              color: isSelected ? _primary : _textDark,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: _primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Model
// ═══════════════════════════════════════════════════════════════
class OnsideSupportRecord {
  final String id,
      requestDate,
      employeeName,
      period,
      time,
      clientCompany,
      supportType,
      purpose;
  String status;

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

  factory OnsideSupportRecord.fromJson(Map<String, dynamic> json) {
    String get(List<String> keys, [String fallback = '']) {
      for (final k in keys) {
        if (json[k] != null && json[k].toString().isNotEmpty)
          return json[k].toString();
      }
      return fallback;
    }

    final startTime = get(['startTime', 'start_time', 'timeStart']);
    final endTime = get(['endTime', 'end_time', 'timeEnd']);
    final timeDisplay = startTime.isNotEmpty && endTime.isNotEmpty
        ? '$startTime - $endTime'
        : get(['time', 'supportTime'], '-');
    String rawDate = get([
      'requestDate',
      'request_date',
      'createdDate',
      'created_date',
      'date',
      'supportDate',
    ]);
    if (rawDate.contains('T')) rawDate = rawDate.split('T').first;
    return OnsideSupportRecord(
      id: get(['id', 'onsideId', 'onside_id', 'supportId', 'no'], '-'),
      requestDate: rawDate.isEmpty ? '-' : rawDate,
      employeeName: get([
        'empName',
        'emp_name',
        'employeeName',
        'employee_name',
        'userName',
        'user_name',
        'name',
      ]).trim(),
      // ✅ trim here
      period: get(['period', 'supportPeriod', 'leaveType'], '-'),
      time: timeDisplay,
      clientCompany: get([
        'comName',
        'com_name',
        'clientCompany',
        'client_company',
        'companyName',
        'company_name',
        'company',
      ]),
      supportType: get(['supportType', 'support_type', 'type', 'leaveType']),
      purpose: get(['purpose', 'reason', 'description', 'remark'], '-'),
      status: get(['status', 'approvalStatus', 'approval_status'], 'Pending'),
    );
  }
}
