import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/leave/leave_request_page/leave_request_page.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/reports/leave_history_page/edit_leave_Page/edit_leave_page.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../../body_page/body_page.dart';

class LeaveReviewPage extends StatelessWidget {
  const LeaveReviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE REVIEW',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit, color: Colors.white, size: 20),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EditLeavePage()),
          ),
        ),
      ],

      // ✅ FIX: Put everything inside child
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // ============================
            // MAIN INFO CARD
            // ============================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [

                  _infoRow("Leave ID:", "665"),
                  _infoRow("Employee:", "Bo Polin  |  Developer"),
                  _infoRow("Request Date:", "31-Mar-2026   ●  4w"),
                  _infoRow(
                    "Leave Type:",
                    "Annual Leave",
                    chipColor: const Color(0xFFFF7043),
                    chipBg: const Color(0xFFFFEBE6),
                  ),
                  _infoRow("Days Taken:", "1.5 Days"),
                  _infoRow("Leave Date:", "17-Apr-2026 ➤ 18-Apr-2026"),
                  _infoRow("Reason:", "Visit Home"),

                  const SizedBox(height: 10),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Remarks:",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),

                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F7FF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Color(0xFFE1ECFF)),
                    ),
                    child: const Text(
                      '"Dear Boss/Head/Senior,\nPlease allow me to take a few days off.\nThank you for your kindness."',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFF5E9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.warning_amber_outlined,
                            size: 18, color: Colors.orange),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "Penalty:",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        "0 Day",
                        style: TextStyle(fontSize: 14, color: Colors.red),
                      ),
                      const Spacer(),
                      Switch(value: false, onChanged: (_) {}),
                      const Text("Apply"),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ============================
            // APPROVAL TIMELINE
            // ============================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Row(
                    children: [
                      Icon(Icons.check_circle_outline,
                          color: Color(0xFF0097D8), size: 20),
                      SizedBox(width: 8),
                      Text(
                        "Approval Step",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0097D8),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _approvalStep("Request: Developer", "By: Bo Polin", "Date: 31-Mar-2026"),
                  _approvalStep("Approval: Senior Developer", "By: Vong Dina", "Date: 31-Mar-2026"),
                  _approvalStep("Approval: Head of Developer", "By: Hour Vathana", "Date: 01-Apr-2026"),
                  _approvalStep("Approval: General Manager", "By: Heng Chamnann", "Date: 02-Apr-2026", last: true),
                ],
              ),
            ),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  // ============================
  // UI COMPONENTS
  // ============================

  Widget _infoRow(String label, String value,
      {Color? chipColor, Color? chipBg}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: chipColor != null
                ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: chipBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  color: chipColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
                : Text(
              value,
              style: const TextStyle(fontSize: 13, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _approvalStep(String title, String by, String date, {bool last = false}) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE6F7FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Color(0xFF0097D8), size: 16),
                ),
                if (!last)
                  Container(
                    width: 2,
                    height: 40,
                    color: Color(0xFFE0E0E0),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(by,
                      style: const TextStyle(
                          fontSize: 13, color: Colors.black54)),
                  Text(date,
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black45)),
                ],
              ),
            )
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}