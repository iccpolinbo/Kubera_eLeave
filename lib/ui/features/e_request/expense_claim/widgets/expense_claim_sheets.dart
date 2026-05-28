import 'package:flutter/material.dart';

class ExpenseTypeSheet extends StatefulWidget {
  final String? selected;
  final Color primary;
  final ValueChanged<String> onChanged;

  const ExpenseTypeSheet({
    super.key,
    required this.selected,
    required this.primary,
    required this.onChanged,
  });

  @override
  State<ExpenseTypeSheet> createState() => _ExpenseTypeSheetState();
}

class _ExpenseTypeSheetState extends State<ExpenseTypeSheet> {
  static const List<Map<String, dynamic>> _types = [
    {'label': 'Travel / Transportation',          'icon': Icons.flight_outlined,           'color': Color(0xFF1A73E8)},
    {'label': 'Meal / Food',                      'icon': Icons.restaurant_outlined,        'color': Color(0xFFE53935)},
    {'label': 'Accommodation / Hotel',            'icon': Icons.hotel_outlined,             'color': Color(0xFF00897B)},
    {'label': 'Fuel / Petrol',                    'icon': Icons.local_gas_station_outlined, 'color': Color(0xFFF59E0B)},
    {'label': 'Parking / Toll',                   'icon': Icons.local_parking_outlined,     'color': Color(0xFF8E24AA)},
    {'label': 'Allowance / Per Diem',             'icon': Icons.wallet_outlined,            'color': Color(0xFF0097A7)},
    {'label': 'Communication (Phone / Internet)', 'icon': Icons.phone_outlined,             'color': Color(0xFF43A047)},
    {'label': 'Office Supplies',                  'icon': Icons.inventory_2_outlined,       'color': Color(0xFFD81B60)},
    {'label': 'Others',                           'icon': Icons.more_horiz_outlined,        'color': Color(0xFF78909C)},
  ];

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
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

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: widget.primary.withAlpha(26),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.category_outlined, color: widget.primary, size: 17),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Select Expense Type',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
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
                    child: Icon(Icons.close_rounded, size: 16, color: Colors.grey.shade600),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          Divider(height: 1, color: Colors.grey.shade100),

          // List
          Flexible(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: _types.length,
              itemBuilder: (context, index) {
                final t = _types[index];
                final label = t['label'] as String;
                final icon = t['icon'] as IconData;
                final color = t['color'] as Color;
                final isSelected = widget.selected == label;

                return InkWell(
                  onTap: () {
                    widget.onChanged(label);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                    color: isSelected ? widget.primary.withAlpha(13) : Colors.transparent,
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color.withAlpha(isSelected ? 38 : 20),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(icon, size: 18,
                              color: isSelected ? color : Colors.grey.shade500),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              color: isSelected ? widget.primary : const Color(0xFF2D2D2D),
                            ),
                          ),
                        ),
                        if (isSelected)
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: widget.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check_rounded, size: 13, color: Colors.white),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: safeBottom + 12),
        ],
      ),
    );
  }
}