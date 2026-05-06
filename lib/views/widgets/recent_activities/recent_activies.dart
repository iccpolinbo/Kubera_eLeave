import 'package:flutter/material.dart';

class RecentActivitiesCard extends StatelessWidget {
  final Color? blueColor;
  final Color? pinkColor;
  final VoidCallback? onViewAllTap;
  final List<RecentActivityItem>? items;



  const RecentActivitiesCard({
    super.key,
    this.blueColor = const Color(0xFF29ABE2),
    this.pinkColor = const Color(0xFFFFCDD2),
    this.onViewAllTap,
    this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Activities',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              GestureDetector(
                onTap: onViewAllTap,
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: blueColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                    decorationColor: Color(0xFF29ABE2)
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._buildActivityItems(),
        ],
      ),
    );
  }

  List<Widget> _buildActivityItems() {
    final items = this.items ?? [
      RecentActivityItem(
        name: 'Bo Polin',
        date: '17-18 Apr 2026',
        type: 'Annual Leave',
        duration: '3d',
      ),
    ];

    return items.map((item) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.red,
            width: 0.3,
          ),

          color: const Color(0xFFFFE4E1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.access_time, color: blueColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.date,
                    style: TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    item.type,
                    style: TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                item.duration,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    )).toList();
  }

  static BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.2),
        blurRadius: 8,
        spreadRadius: 0,
        offset: const Offset(0, 1),
      ),
    ],
  );
}


// Data Model
class RecentActivityItem {
  final String name;
  final String date;
  final String type;
  final String duration;

  const RecentActivityItem({
    required this.name,
    required this.date,
    required this.type,
    required this.duration,
  });
}