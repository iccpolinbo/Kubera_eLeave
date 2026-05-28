import 'package:flutter/material.dart';

class EmployeeCard extends StatelessWidget {
  final String name;
  final String position;
  final String anlLimited;
  final String anlTaken;
  final String anlPlan;
  final String anlAvailable;
  final String wfhLimited;
  final String wfhTaken;
  final String wfhPlan;
  final String wfhAvailable;

  const EmployeeCard({
    super.key,
    required this.name,
    required this.position,
    required this.anlLimited,
    required this.anlTaken,
    required this.anlPlan,
    required this.anlAvailable,
    required this.wfhLimited,
    required this.wfhTaken,
    required this.wfhPlan,
    required this.wfhAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF0EA5E9).withAlpha(26),
                  child: Text(
                    name.isNotEmpty ? name[0] : '?',
                    style: const TextStyle(
                      color: Color(0xFF0EA5E9),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800)),
                      Text(position,
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildTableHeader(),
          _buildRow("Limited",   anlLimited,   wfhLimited,   false),
          _buildRow("Taken",     anlTaken,     wfhTaken,     false),
          _buildRow("Plan",      anlPlan,      wfhPlan,      false),
          const Divider(height: 1, thickness: 0.5, indent: 20, endIndent: 20),
          _buildRow("Available", anlAvailable, wfhAvailable, true),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 2,
            child: Text("DETAILS",
                style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: Colors.blueGrey)),
          ),
          Expanded(
            child: Center(
              child: Text("ANL",
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0EA5E9))),
            ),
          ),
          Expanded(
            child: Center(
              child: Text("WFH",
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0EA5E9))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String anl, String wfh, bool isTotal) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isTotal ? FontWeight.w900 : FontWeight.w600,
                  color: isTotal ? const Color(0xFF0EA5E9) : Colors.black87,
                )),
          ),
          Expanded(
            child: Center(
              child: Text(anl,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500,
                    color: isTotal ? Colors.black : Colors.black54,
                  )),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(wfh,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500,
                    color: isTotal ? Colors.black : Colors.black54,
                  )),
            ),
          ),
        ],
      ),
    );
  }
}