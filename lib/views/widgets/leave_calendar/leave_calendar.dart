import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/leave_calendar_page/leave_calendar_page.dart';

class LeaveCalendarCard extends StatelessWidget {
  final Color? primaryColor;
  final VoidCallback? onViewAllTap;
  final VoidCallback? onDateTap;
  final VoidCallback? onSearchTap;

  const LeaveCalendarCard({
    super.key,
    this.primaryColor = const Color(0xFF29ABE2),
    this.onViewAllTap,
    this.onDateTap,
    this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Leave Calendar',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaveCalendarPage()));
                },
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                    decorationColor: const Color(0xFF29ABE2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildLegend(primaryColor!),
          const SizedBox(height: 12),
          const Text(
            'Date',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _buildDateInput(context)),
              const SizedBox(width: 10),
              Expanded(child: _buildSearchInput(context)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(Color primaryColor) {
    return Row(
      children: [
        _buildLegendDot(Colors.red, 'On-Leave'),
        const SizedBox(width: 14),
        _buildLegendDot(Colors.green, 'Work From Home'),
        const SizedBox(width: 14),
        _buildLegendDot(primaryColor, 'Onside Support'),
      ],
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.black54),
        ),
      ],
    );
  }

  // Updated date input with date picker
  Widget _buildDateInput(BuildContext context) {
    String selectedDate = 'Select Date';

    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTap: () async {
            DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: ColorScheme.light(
                      primary: primaryColor!, // Header color
                      onPrimary: Colors.white, // Text color on header
                      onSurface: Colors.black, // Text color
                    ),
                    textButtonTheme: TextButtonThemeData(
                      style: TextButton.styleFrom(
                        foregroundColor: primaryColor, // Button text color
                      ),
                    ),
                  ),
                  child: child!,
                );
              },
            );

            if (pickedDate != null) {
              setState(() {
                selectedDate = "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
              });
            }
          },
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFDDDDDD)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedDate,
                    style: TextStyle(
                      fontSize: 12,
                      color: selectedDate == 'Select Date' ? Colors.grey : Colors.black,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_month_outlined,
                  size: 18,
                  color: Colors.grey[500],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchInput(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LeaveCalendarPage()),
        );
      },
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFDDDDDD)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Search',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
            Icon(Icons.search, size: 20, color: Colors.grey[500]),
          ],
        ),
      ),
    );
  }

  static final BoxDecoration _cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow:  [
      BoxShadow(
        color: Colors.black.withOpacity(0.2),
        blurRadius: 8,
        spreadRadius: 0,
        offset: Offset(0, 3),
      ),
    ],
  );
}