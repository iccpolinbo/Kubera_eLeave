import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../../data/services/auth_service.dart';
import '../../../shared_widgets/pagination.dart';
import '../../body/views/body_screen.dart';


// ─── Data Models ─────────────────────────────────────────────────────────────

enum LeaveType { onLeave, wfh, onsite, holidays }

class LeaveEntry {
  final String employeeName;
  final LeaveType type;
  final int year;
  final int month;
  final int startDay;
  final int? endDay;
  final bool isItalic;

  const LeaveEntry({
    required this.employeeName,
    required this.type,
    required this.year,
    required this.month,
    required this.startDay,
    this.endDay,
    this.isItalic = false,
  });

  String get typeLabel {
    switch (type) {
      case LeaveType.onLeave:  return 'On-Leave';
      case LeaveType.wfh:      return 'Work From Home';
      case LeaveType.onsite:   return 'Onsite Support';
      case LeaveType.holidays: return 'Holidays';
    }
  }

  String dateLabel(String monthShort) {
    if (endDay != null) {
      return '$monthShort ${startDay.toString().padLeft(2, '0')}-${endDay.toString().padLeft(2, '0')}';
    }
    return '$monthShort ${startDay.toString().padLeft(2, '0')}';
  }

  Color get typeColor {
    switch (type) {
      case LeaveType.onLeave:  return const Color(0xFFE53935);
      case LeaveType.wfh:      return const Color(0xFF43A047);
      case LeaveType.onsite:   return const Color(0xFF1E88E5);
      case LeaveType.holidays: return const Color(0xFF757575);
    }
  }
}

class CalendarDayEntry {
  final int day;
  final LeaveType leaveType;
  final String employeeName;
  final String shortLabel;

  const CalendarDayEntry({
    required this.day,
    required this.leaveType,
    required this.employeeName,
    required this.shortLabel,
  });
}

// ─── API Service ──────────────────────────────────────────────────────────────

class CalendarApiService {
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';
  static const String _userName = 'BoPolin';

  static Future<List<LeaveEntry>> fetchCalendar(int year, int month) async {
    final token = await AuthService.getToken();
    final headers = {
      'Authorization': 'Bearer ${token ?? ''}',
      'Accept': 'application/json',
    };

    final uri = Uri.parse(
      '$_baseUrl/api/Master/User/GetDashboardCalendar'
          '?userName=$_userName&year=$year&month=$month',
    );

    final response = await http.get(uri, headers: headers)
        .timeout(const Duration(seconds: 30));

    debugPrint('Calendar status: ${response.statusCode}');
    debugPrint('Calendar body:   ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }

    final dynamic body = json.decode(response.body);

    List<dynamic> items;
    if (body is List) {
      items = body;
    } else if (body is Map) {
      items = (body['data'] ?? body['Data'] ??
          body['result'] ?? body['Result'] ?? []) as List<dynamic>;
    } else {
      items = [];
    }

    final Map<String, Map<String, dynamic>> grouped = {};
    for (final item in items) {
      final e = item as Map<String, dynamic>;
      final key = '${e['empID']}_${e['leaveCode']}_${e['startDate']}';

      if (!grouped.containsKey(key)) {
        final copy = Map<String, dynamic>.from(e);
        copy['_minDate'] = e['dateValue'];
        copy['_maxDate'] = e['dateValue'];
        grouped[key] = copy;
      } else {
        final existing    = grouped[key]!;
        final currentDate = DateTime.parse(e['dateValue'] as String);
        final minDate     = DateTime.parse(existing['_minDate'] as String);
        final maxDate     = DateTime.parse(existing['_maxDate'] as String);
        if (currentDate.isBefore(minDate)) existing['_minDate'] = e['dateValue'];
        if (currentDate.isAfter(maxDate))  existing['_maxDate'] = e['dateValue'];
      }
    }

    return grouped.values.map((e) {
      final startDate = DateTime.parse(e['_minDate'] as String);
      final endDate   = DateTime.parse(e['_maxDate'] as String);

      LeaveType type;
      final raw = (e['leaveType'] as String? ?? '').toLowerCase();
      if (raw.contains('wfh') || raw.contains('work from home')) {
        type = LeaveType.wfh;
      } else if (raw.contains('onsite') || raw.contains('onside')) {
        type = LeaveType.onsite;
      } else if (raw.contains('holiday')) {
        type = LeaveType.holidays;
      } else {
        type = LeaveType.onLeave;
      }

      return LeaveEntry(
        employeeName: e['empName'] as String? ?? '',
        type: type,
        year: startDate.year,
        month: startDate.month,
        startDay: startDate.day,
        endDay: endDate.day != startDate.day ? endDate.day : null,
        isItalic: false,
      );
    }).toList();
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

const List<String> _monthNames = ['', 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const List<String> _monthShort = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;
int _startOffset(int year, int month) => DateTime(year, month, 1).weekday - 1;
bool _isWeekend(int year, int month, int day) {
  final w = DateTime(year, month, day).weekday;
  return w == 6 || w == 7;
}

List<CalendarDayEntry> _entriesForDay(List<LeaveEntry> data, int day) {
  final result = <CalendarDayEntry>[];
  for (final e in data) {
    final inRange = e.endDay == null
        ? e.startDay == day
        : day >= e.startDay && day <= e.endDay!;
    if (inRange) {
      final parts = e.employeeName.split(' ');
      final short = parts.length >= 2 ? '${parts[0]} ${parts[1]}' : e.employeeName;
      result.add(CalendarDayEntry(
        day: day,
        leaveType: e.type,
        employeeName: short,
        shortLabel: e.typeLabel.split(' ').first,
      ));
    }
  }
  return result;
}

// ─── Main Page ────────────────────────────────────────────────────────────────

class LeaveCalendarPage extends StatefulWidget {
  final DateTime? initialDate;
  const LeaveCalendarPage({super.key, this.initialDate});

  @override
  State<LeaveCalendarPage> createState() => _LeaveCalendarPageState();
}

class _LeaveCalendarPageState extends State<LeaveCalendarPage> {
  late int _year;
  late int _month;
  int? _highlightDay;
  int _currentPage = 1;
  final int _itemsPerPage = 5;

  List<LeaveEntry> _allMonthData = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final date = widget.initialDate ?? DateTime.now();
    _year         = date.year;
    _month        = date.month;
    _highlightDay = widget.initialDate != null ? date.day : null;
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final data = await CalendarApiService.fetchCalendar(_year, _month);
      setState(() { _allMonthData = data; _isLoading = false; });
    } catch (e) {
      debugPrint('CALENDAR ERROR: $e');
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  void _prevMonth() {
    setState(() {
      _currentPage = 1;
      _highlightDay = null;
      if (_month == 1) { _month = 12; _year--; } else { _month--; }
    });
    _fetchData();
  }

  void _nextMonth() {
    setState(() {
      _currentPage = 1;
      _highlightDay = null;
      if (_month == 12) { _month = 1; _year++; } else { _month++; }
    });
    _fetchData();
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = (_allMonthData.length / _itemsPerPage).ceil().clamp(1, 9999);
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final pagedData  = _allMonthData.skip(startIndex).take(_itemsPerPage).toList();

    return BodyPage(
      title: const Center(
        child: Text('LEAVE CALENDAR', style: TextStyle(
            color: Colors.white, fontSize: 16,
            fontWeight: FontWeight.w600, letterSpacing: 0.5)),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ],
      // ── KEY FIX: ClipRRect + background container wrapping the full body ──
      child: SafeArea(
        top: false,
        bottom: false,
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft:  Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: Container(
            color: const Color(0xFFF5F7FB),
            child: Column(
              children: [
                // ── Scrollable content ──
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                      ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline,
                            color: Color(0xFFE53935), size: 40),
                        const SizedBox(height: 8),
                        Text(_error!,
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFFE53935))),
                        const SizedBox(height: 4),
                        TextButton.icon(
                          onPressed: _fetchData,
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                      : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    child: Column(
                      children: [
                        _CalendarCard(
                          year: _year,
                          month: _month,
                          monthData: _allMonthData,
                          highlightDay: _highlightDay,
                          onPrev: _prevMonth,
                          onNext: _nextMonth,
                        ),
                        const SizedBox(height: 16),
                        _LeaveTable(
                          leaveData: pagedData,
                          monthShort: _monthShort[_month],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),

                // ── Pagination pinned at bottom ──
                if (!_isLoading && _error == null && totalPages > 1)
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(13),
                          blurRadius: 10,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Calendar Card ────────────────────────────────────────────────────────────

class _CalendarCard extends StatelessWidget {
  final int year;
  final int month;
  final List<LeaveEntry> monthData;
  final int? highlightDay;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _CalendarCard({
    required this.year,
    required this.month,
    required this.monthData,
    required this.onPrev,
    required this.onNext,
    this.highlightDay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 12,
            offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavArrow(icon: Icons.chevron_left, onTap: onPrev),
              Column(children: [
                Text(_monthNames[month], style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1A2340))),
                Text('$year', style: const TextStyle(fontSize: 13, color: Color(0xFF9098B1))),
              ]),
              _NavArrow(icon: Icons.chevron_right, onTap: onNext),
            ],
          ),
          const SizedBox(height: 14),
          const _Legend(),
          const SizedBox(height: 14),
          const _WeekdayHeaders(),
          const SizedBox(height: 6),
          _CalendarGrid(
            year: year,
            month: month,
            monthData: monthData,
            highlightDay: highlightDay,
          ),
        ],
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavArrow({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
            color: const Color(0xFFF0F4FA),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFDDE3EE))),
        child: Icon(icon, size: 22, color: const Color(0xFF4A5568)),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();
  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendItem(color: Color(0xFFE53935), label: 'On-Leave',  isCircle: true),
        SizedBox(width: 10),
        _LegendItem(color: Color(0xFF43A047), label: 'WFH',       isCircle: true),
        SizedBox(width: 10),
        _LegendItem(color: Color(0xFF1E88E5), label: 'Onsite',    isCircle: true),
        SizedBox(width: 10),
        _LegendItem(color: Color(0xFF9098B1), label: 'Holidays',  isCircle: false),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isCircle;
  const _LegendItem({required this.color, required this.label, required this.isCircle});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      isCircle
          ? Container(width: 9, height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle))
          : Icon(Icons.calendar_today, size: 10, color: color),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF4A5568))),
    ]);
  }
}

class _WeekdayHeaders extends StatelessWidget {
  const _WeekdayHeaders();
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  @override
  Widget build(BuildContext context) {
    return Row(
      children: _days.map((d) => Expanded(
        child: Center(child: Text(d, style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w600,
            color: d == 'Sun' ? Colors.red
                : d == 'Sat' ? const Color(0xFFB0B8CC)
                : const Color(0xFF6B7280)))),
      )).toList(),
    );
  }
}

// ─── Calendar Grid ────────────────────────────────────────────────────────────

class _CalendarGrid extends StatelessWidget {
  final int year;
  final int month;
  final List<LeaveEntry> monthData;
  final int? highlightDay;

  const _CalendarGrid({
    required this.year,
    required this.month,
    required this.monthData,
    this.highlightDay,
  });

  @override
  Widget build(BuildContext context) {
    final offset = _startOffset(year, month);
    final days   = _daysInMonth(year, month);
    final rows   = ((offset + days) / 7).ceil();
    return Column(
      children: List.generate(rows, (r) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(7, (c) {
            final idx = r * 7 + c;
            final day = idx - offset + 1;
            if (idx < offset || day > days) {
              return const Expanded(child: SizedBox(height: 40));
            }
            return Expanded(
              child: _DayCell(
                day: day,
                isWeekend: _isWeekend(year, month, day),
                isSunday: DateTime(year, month, day).weekday == 7,
                entries: _entriesForDay(monthData, day),
                isHighlighted: day == highlightDay,
              ),
            );
          }),
        );
      }),
    );
  }
}

// ─── Day Cell ─────────────────────────────────────────────────────────────────

class _DayCell extends StatelessWidget {
  final int day;
  final bool isWeekend;
  final bool isSunday;
  final bool isHighlighted;
  final List<CalendarDayEntry> entries;

  const _DayCell({
    required this.day,
    required this.isWeekend,
    required this.isSunday,
    required this.entries,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(2),
      constraints: const BoxConstraints(minHeight: 42),
      decoration: BoxDecoration(
        color: isHighlighted
            ? const Color(0xFF29ABE2).withAlpha(38)
            : isWeekend
            ? const Color(0xFFF3F4F8)
            : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isHighlighted ? const Color(0xFF29ABE2) : const Color(0xFFE8ECF2),
          width: isHighlighted ? 1.5 : 0.8,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 3),
            child: Text('$day', style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isHighlighted
                  ? const Color(0xFF29ABE2)
                  : isSunday
                  ? const Color(0xFFE53935)
                  : isWeekend
                  ? const Color(0xFFB0B8CC)
                  : const Color(0xFF2D3748),
            )),
          ),
        ],
      ),
    );
  }
}

// ─── Leave Table ──────────────────────────────────────────────────────────────

class _LeaveTable extends StatelessWidget {
  final List<LeaveEntry> leaveData;
  final String monthShort;

  const _LeaveTable({required this.leaveData, required this.monthShort});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
            color: Colors.black.withAlpha(18),
            blurRadius: 10,
            offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFE8ECF2)))),
            child: const Row(
              children: [
                Expanded(flex: 5, child: Text('EMPLOYEE NAME',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1A2340)))),
                Expanded(flex: 4, child: Center(child: Text('TYPE',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1A2340))))),
                Expanded(flex: 3, child: Align(alignment: Alignment.centerRight, child: Text('DATES',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1A2340))))),
              ],
            ),
          ),
          if (leaveData.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('No leave records this month.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF9098B1)))),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: leaveData.length,
              itemBuilder: (context, index) => _TableRow(
                entry: leaveData[index],
                monthShort: monthShort,
                isEven: index % 2 == 0,
                isLast: index == leaveData.length - 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  final LeaveEntry entry;
  final String monthShort;
  final bool isEven;
  final bool isLast;

  const _TableRow({
    required this.entry,
    required this.monthShort,
    required this.isEven,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: isEven ? Colors.white : const Color(0xFFF9FAFB),
        borderRadius: isLast ? const BorderRadius.vertical(bottom: Radius.circular(16)) : null,
        border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF0F2F6), width: 0.8)),
      ),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text(entry.employeeName,
              style: TextStyle(fontSize: 12.5, color: const Color(0xFF2D3748),
                  fontStyle: entry.isItalic ? FontStyle.italic : FontStyle.normal))),
          Expanded(flex: 4, child: Center(child: Text(entry.typeLabel,
              style: TextStyle(fontSize: 12, color: entry.typeColor, fontWeight: FontWeight.w500)))),
          Expanded(flex: 3, child: Align(alignment: Alignment.centerRight,
              child: Text(entry.dateLabel(monthShort),
                  style: const TextStyle(fontSize: 12, color: Color(0xFF4A5568))))),
        ],
      ),
    );
  }
}