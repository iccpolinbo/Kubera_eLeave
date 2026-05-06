import 'package:flutter/material.dart';
import '../body_page/body_page.dart';
import '../widgets/pagination/pagination.dart';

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
      case LeaveType.onLeave: return 'On-Leave';
      case LeaveType.wfh: return 'Work From Home';
      case LeaveType.onsite: return 'Onsite Support';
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
      case LeaveType.onLeave: return const Color(0xFFE53935);
      case LeaveType.wfh: return const Color(0xFF43A047);
      case LeaveType.onsite: return const Color(0xFF1E88E5);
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

// ─── All Leave Data ───────────────────────────────────────────────────────────

const List<LeaveEntry> _allLeaveData = [
  LeaveEntry(employeeName: 'John Smith', type: LeaveType.onLeave, year: 2026, month: 3, startDay: 5),
  LeaveEntry(employeeName: 'Sara Lee', type: LeaveType.wfh, year: 2026, month: 3, startDay: 12),
  LeaveEntry(employeeName: 'Tom Brown', type: LeaveType.holidays, year: 2026, month: 3, startDay: 20, endDay: 22),
  LeaveEntry(employeeName: 'Anather Sanner', type: LeaveType.onLeave, year: 2026, month: 4, startDay: 7),
  LeaveEntry(employeeName: 'Name Wookan', type: LeaveType.wfh, year: 2026, month: 4, startDay: 15),
  LeaveEntry(employeeName: 'Damed Marrier', type: LeaveType.onsite, year: 2026, month: 4, startDay: 22),
  LeaveEntry(employeeName: 'Aahar Weoher', type: LeaveType.onsite, year: 2026, month: 4, startDay: 22, endDay: 23),
  LeaveEntry(employeeName: 'Dorlish Carlon', type: LeaveType.onLeave, year: 2026, month: 4, startDay: 28, endDay: 30),
  LeaveEntry(employeeName: 'Benji Carter', type: LeaveType.wfh, year: 2026, month: 4, startDay: 10, isItalic: true),
  LeaveEntry(employeeName: 'Cora Vance', type: LeaveType.onsite, year: 2026, month: 4, startDay: 17, isItalic: true),
  LeaveEntry(employeeName: 'Ethan Reed', type: LeaveType.onLeave, year: 2026, month: 4, startDay: 24, isItalic: true),
  LeaveEntry(employeeName: 'Fiona Cole', type: LeaveType.holidays, year: 2026, month: 4, startDay: 4, endDay: 5, isItalic: true),
  LeaveEntry(employeeName: 'Alice Wong', type: LeaveType.onLeave, year: 2026, month: 5, startDay: 3),
  LeaveEntry(employeeName: 'Bob Kim', type: LeaveType.onsite, year: 2026, month: 5, startDay: 10, endDay: 11),
  LeaveEntry(employeeName: 'Clara Fox', type: LeaveType.wfh, year: 2026, month: 5, startDay: 18, isItalic: true),
];

// ─── Helpers ──────────────────────────────────────────────────────────────────

const List<String> _monthNames = ['', 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const List<String> _monthShort = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;
int _startOffset(int year, int month) => DateTime(year, month, 1).weekday - 1;
bool _isWeekend(int year, int month, int day) {
  final w = DateTime(year, month, day).weekday;
  return w == 6 || w == 7;
}

List<LeaveEntry> _entriesForMonth(int year, int month) =>
    _allLeaveData.where((e) => e.year == year && e.month == month).toList();

List<CalendarDayEntry> _entriesForDay(List<LeaveEntry> data, int day) {
  final result = <CalendarDayEntry>[];
  for (final e in data) {
    final inRange = e.endDay == null ? e.startDay == day : day >= e.startDay && day <= e.endDay!;
    if (inRange) {
      final parts = e.employeeName.split(' ');
      final short = parts.length >= 2 ? '${parts[0]} ${parts[1]}' : e.employeeName;
      result.add(CalendarDayEntry(day: day, leaveType: e.type, employeeName: short, shortLabel: e.typeLabel.split(' ').first));
    }
  }
  return result;
}

// ─── Main Page ────────────────────────────────────────────────────────────────

class LeaveCalendarPage extends StatefulWidget {
  const LeaveCalendarPage({super.key});

  @override
  State<LeaveCalendarPage> createState() => _LeaveCalendarPageState();
}

class _LeaveCalendarPageState extends State<LeaveCalendarPage> {
  int _year = 2026;
  int _month = 4;
  int _currentPage = 1;
  final int _itemsPerPage = 5;

  void _prevMonth() => setState(() {
    _currentPage = 1;
    if (_month == 1) { _month = 12; _year--; } else { _month--; }
  });

  void _nextMonth() => setState(() {
    _currentPage = 1;
    if (_month == 12) { _month = 1; _year++; } else { _month++; }
  });

  @override
  Widget build(BuildContext context) {
    final allMonthData = _entriesForMonth(_year, _month);
    final totalPages = (allMonthData.length / _itemsPerPage).ceil();
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final pagedData = allMonthData.skip(startIndex).take(_itemsPerPage).toList();

    return BodyPage(
      title: const Center(
        child: Text('LEAVE CALENDAR', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(icon: const Icon(Icons.home, color: Colors.white, size: 20), onPressed: () => Navigator.pop(context)),
      ],
      // Use a Column to separate the scrollable body from the fixed pagination footer
      child: Column(
        children: [
          // 1. Scrollable Content Area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Column(
                children: [
                  _CalendarCard(
                    year: _year,
                    month: _month,
                    monthData: allMonthData,
                    onPrev: _prevMonth,
                    onNext: _nextMonth,
                  ),
                  const SizedBox(height: 16),
                  _LeaveTable(
                    leaveData: pagedData,
                    monthShort: _monthShort[_month],
                  ),
                ],
              ),
            ),
          ),

          // 2. Fixed Pagination Bar (Stays at the bottom like a Nav Bar)
          if (totalPages > 1)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4)),
                ],
              ),
              child: SafeArea(
                top: false,
                child: PaginationWidget(
                  currentPage: _currentPage,
                  totalPages: totalPages,
                  onPrev: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                  onNext: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                  onPageTap: (page) => setState(() => _currentPage = page),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Calendar Card ────────────────────────────────────────────────────────────

class _CalendarCard extends StatelessWidget {
  final int year;
  final int month;
  final List<LeaveEntry> monthData;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _CalendarCard({required this.year, required this.month, required this.monthData, required this.onPrev, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavArrow(icon: Icons.chevron_left, onTap: onPrev),
              Column(
                children: [
                  Text(_monthNames[month], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1A2340))),
                  Text('$year', style: const TextStyle(fontSize: 13, color: Color(0xFF9098B1))),
                ],
              ),
              _NavArrow(icon: Icons.chevron_right, onTap: onNext),
            ],
          ),
          const SizedBox(height: 14),
          const _Legend(),
          const SizedBox(height: 14),
          const _WeekdayHeaders(),
          const SizedBox(height: 6),
          _CalendarGrid(year: year, month: month, monthData: monthData),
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
        decoration: BoxDecoration(color: const Color(0xFFF0F4FA), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFDDE3EE))),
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
        _LegendItem(color: Color(0xFFE53935), label: 'On-Leave', isCircle: true),
        SizedBox(width: 10),
        _LegendItem(color: Color(0xFF43A047), label: 'WFH', isCircle: true),
        SizedBox(width: 10),
        _LegendItem(color: Color(0xFF1E88E5), label: 'Onsite', isCircle: true),
        SizedBox(width: 10),
        _LegendItem(color: Color(0xFF9098B1), label: 'Holidays', isCircle: false),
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
    return Row(
      children: [
        isCircle ? Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)) : Icon(Icons.calendar_today, size: 10, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF4A5568))),
      ],
    );
  }
}

class _WeekdayHeaders extends StatelessWidget {
  const _WeekdayHeaders();
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  @override
  Widget build(BuildContext context) {
    return Row(
      children: _days.map((d) => Expanded(child: Center(child: Text(d, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: d == 'Sun' ? Colors.red : d == 'Sat' ? const Color(0xFFB0B8CC) : const Color(0xFF6B7280)))))).toList(),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  final int year;
  final int month;
  final List<LeaveEntry> monthData;
  const _CalendarGrid({required this.year, required this.month, required this.monthData});
  @override
  Widget build(BuildContext context) {
    final offset = _startOffset(year, month);
    final days = _daysInMonth(year, month);
    final rows = ((offset + days) / 7).ceil();
    return Column(
      children: List.generate(rows, (r) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(7, (c) {
            final idx = r * 7 + c;
            final day = idx - offset + 1;
            if (idx < offset || day > days) return const Expanded(child: SizedBox(height: 40));
            return Expanded(child: _DayCell(day: day, isWeekend: _isWeekend(year, month, day), isSunday: DateTime(year, month, day).weekday == 7, entries: _entriesForDay(monthData, day)));
          }),
        );
      }),
    );
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final bool isWeekend;
  final bool isSunday;
  final List<CalendarDayEntry> entries;
  const _DayCell({required this.isSunday, required this.day, required this.isWeekend, required this.entries});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(2),
      constraints: const BoxConstraints(minHeight: 42),
      decoration: BoxDecoration(color: isWeekend ? const Color(0xFFF3F4F8) : Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE8ECF2), width: 0.8)),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(left: 3), child: Text('$day', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isSunday ? const Color(0xFFE53935) : isWeekend ? const Color(0xFFB0B8CC) : const Color(0xFF2D3748)))),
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFE8ECF2)))),
            child: const Row(
              children: [
                Expanded(flex: 5, child: Text('EMPLOYEE NAME', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1A2340)))),
                Expanded(flex: 4, child: Center(child: Text('TYPE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1A2340))))),
                Expanded(flex: 3, child: Align(alignment: Alignment.centerRight, child: Text('DATES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1A2340))))),
              ],
            ),
          ),
          if (leaveData.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('No leave records this month.', style: TextStyle(fontSize: 13, color: Color(0xFF9098B1)))))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: leaveData.length,
              itemBuilder: (context, index) {
                return _TableRow(entry: leaveData[index], monthShort: monthShort, isEven: index % 2 == 0, isLast: index == leaveData.length - 1);
              },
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
  const _TableRow({required this.entry, required this.monthShort, required this.isEven, required this.isLast});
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
          Expanded(flex: 5, child: Text(entry.employeeName, style: TextStyle(fontSize: 12.5, color: const Color(0xFF2D3748), fontStyle: entry.isItalic ? FontStyle.italic : FontStyle.normal))),
          Expanded(flex: 4, child: Center(child: Text(entry.typeLabel, style: TextStyle(fontSize: 12, color: entry.typeColor, fontWeight: FontWeight.w500)))),
          Expanded(flex: 3, child: Align(alignment: Alignment.centerRight, child: Text(entry.dateLabel(monthShort), style: TextStyle(fontSize: 12, color: const Color(0xFF4A5568))))),
        ],
      ),
    );
  }
}