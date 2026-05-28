import 'package:flutter/material.dart';

// ── Handover Picker Sheet ─────────────────────────────────────────────────────
class EditHandoverPickerSheet extends StatefulWidget {
  final List<Map<String, dynamic>> employees;
  final Map<String, dynamic>? selected;
  final Color primary;
  final String Function(Map<String, dynamic>) labelExtractor;
  final ValueChanged<Map<String, dynamic>?> onChanged;

  const EditHandoverPickerSheet({
    super.key,
    required this.employees,
    required this.selected,
    required this.primary,
    required this.labelExtractor,
    required this.onChanged,
  });

  @override
  State<EditHandoverPickerSheet> createState() => _HandoverPickerSheetState();
}

class _HandoverPickerSheetState extends State<EditHandoverPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filtered {
    if (_query.isEmpty) return widget.employees;
    final q = _query.toLowerCase();
    return widget.employees
        .where((e) => widget.labelExtractor(e).toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final selectedLabel =
    widget.selected != null ? widget.labelExtractor(widget.selected!) : null;

    return Container(
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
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
                    color: widget.primary.withAlpha(26),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.person_search_outlined,
                      size: 18, color: widget.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Select Handover Person',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E2A3B),
                          )),
                      const SizedBox(height: 2),
                      Text('${widget.employees.length} employees available',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Icon(Icons.close_rounded,
                        size: 16, color: Colors.grey.shade600),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: TextField(
                controller: _searchCtrl,
                autofocus: false,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(fontSize: 13, color: Color(0xFF1E2A3B)),
                decoration: InputDecoration(
                  hintText: 'Search by name...',
                  hintStyle:
                  TextStyle(fontSize: 13, color: Colors.grey.shade400),
                  prefixIcon: Icon(Icons.search_rounded,
                      size: 18, color: Colors.grey.shade400),
                  suffixIcon: _query.isNotEmpty
                      ? GestureDetector(
                    onTap: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                    child: Icon(Icons.close_rounded,
                        size: 16, color: Colors.grey.shade400),
                  )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                Text(
                  '${filtered.length} result${filtered.length == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (widget.selected != null) ...[
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      widget.onChanged(null);
                      Navigator.pop(context);
                    },
                    child: Text('Clear selection',
                        style: TextStyle(
                          fontSize: 11,
                          color: widget.primary,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                          decorationColor: widget.primary,
                        )),
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade100),
          Flexible(
            child: filtered.isEmpty
                ? Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off_rounded,
                      size: 40, color: Colors.grey.shade300),
                  const SizedBox(height: 8),
                  Text('No employees found',
                      style: TextStyle(
                          fontSize: 13, color: Colors.grey.shade400)),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final emp = filtered[i];
                final label = widget.labelExtractor(emp);
                final isSelected = selectedLabel == label;
                final initial =
                label.isNotEmpty ? label[0].toUpperCase() : '?';

                return InkWell(
                  onTap: () {
                    widget.onChanged(emp);
                    Navigator.pop(context);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 3),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? widget.primary.withAlpha(15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: isSelected
                          ? Border.all(
                          color: widget.primary.withAlpha(64))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? widget.primary.withAlpha(38)
                                : Colors.grey.shade100,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? widget.primary.withAlpha(77)
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Center(
                            child: Text(initial,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? widget.primary
                                      : Colors.grey.shade500,
                                )),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(label,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? widget.primary
                                    : const Color(0xFF2D2D2D),
                              ),
                              overflow: TextOverflow.ellipsis),
                        ),
                        if (isSelected)
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: widget.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check_rounded,
                                size: 13, color: Colors.white),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
        ],
      ),
    );
  }
}

// ── Leave Type Sheet ──────────────────────────────────────────────────────────
class EditLeaveTypeSheet extends StatelessWidget {
  final List<Map<String, dynamic>> types;
  final Map<String, dynamic>? selected;
  final Color primary;
  final String Function(Map<String, dynamic>) labelExtractor;
  final ValueChanged<Map<String, dynamic>> onChanged;

  const EditLeaveTypeSheet({
    super.key,
    required this.types,
    required this.selected,
    required this.primary,
    required this.labelExtractor,
    required this.onChanged,
  });

  static const List<Color> _palette = [
    Color(0xFF1A73E8), Color(0xFF00897B), Color(0xFFE53935),
    Color(0xFFF59E0B), Color(0xFF8E24AA), Color(0xFF0097A7),
    Color(0xFF43A047), Color(0xFFD81B60), Color(0xFF78909C),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: primary.withAlpha(26),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.category_outlined, color: primary, size: 17),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Select Leave Type',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                      )),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 30,
                    height: 30,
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
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: Colors.grey.shade100),
          Flexible(
            child: types.isEmpty
                ? Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 40, color: Colors.grey.shade300),
                  const SizedBox(height: 8),
                  Text('No leave types available',
                      style: TextStyle(
                          fontSize: 13, color: Colors.grey.shade400)),
                ],
              ),
            )
                : ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: types.length,
              itemBuilder: (context, i) {
                final t = types[i];
                final label = labelExtractor(t);
                final color = _palette[i % _palette.length];
                final isSelected =
                    selected != null && labelExtractor(selected!) == label;
                return InkWell(
                  onTap: () {
                    onChanged(t);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 13),
                    color: isSelected
                        ? primary.withAlpha(13)
                        : Colors.transparent,
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color.withAlpha(isSelected ? 38 : 20),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(Icons.event_note_outlined,
                              size: 18,
                              color: isSelected
                                  ? color
                                  : Colors.grey.shade500),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(label,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? primary
                                    : const Color(0xFF2D2D2D),
                              )),
                        ),
                        if (isSelected)
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check_rounded,
                                size: 13, color: Colors.white),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
        ],
      ),
    );
  }
}