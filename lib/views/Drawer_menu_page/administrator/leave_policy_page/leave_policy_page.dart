import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';

class LeavePolicyPage extends StatelessWidget {
  const LeavePolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE POLICY',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_)
        =>HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home, color: Colors.white),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_)
          =>HomePage())),
        ),
      ],

      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// HEADER CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: Colors.green.shade200,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.green.shade800, // darker green border
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF43A047).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.policy_outlined,
                      color: Colors.white, size: 36),
                  const SizedBox(height: 8),
                  const Text(
                    "Regulation",
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Date: 01-Jan-2025 (Version 1)",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// POLICY SECTION
            _sectionCard(
              title: "General Rules",
              icon: Icons.rule_outlined,
              color: const Color(0xFF1A73E8),
              children: [
                _policy("1", "All staff need to wear uniform together with staff's card properly and suitable with your pants or skirt together and shoes."),
                _policy("2", "From Monday to Friday if you don't wear uniform or staff's card penalty 5\$ put in penalty box. Apply both at office or at customer side. (When put money must have someone witness it)"),
                _policy("3", "One year we have 18days annual leave or 1.5days per month and can request to work from home 16days per year. Every time of request beside eLeave, requester must inform to authorizer to approve manually too."),
              ],
            ),

            const SizedBox(height: 12),

            /// LEAVE RULES SECTION
            _sectionCard(
              title: "Leave Rules",
              icon: Icons.event_note_outlined,
              color: const Color(0xFF00897B),
              children: [
                _policyHighlight("4",
                    "For AL request to process 3days in advance except urgent case. If ask AL less than 3 days in advance ICC can reject or if approve ",
                    "cut AL*3"),
                _policyHighlight("5",
                    "For work from home need to summary the result of work from home to attach update in leave request, ",
                    "no update later than one day = cut AL."),
                _policy("6", "Off without permission half day penalty 5\$ and full day penalty 10\$ for first and second time, in third time will get the last warning or fire."),
                _policy("7", "Late without permission 1.5hours up suppose like off without permission. Late with permission 1.5hours up cut half day annual leave."),
              ],
            ),

            const SizedBox(height: 12),

            /// PENALTY SECTION
            _sectionCard(
              title: "Penalty",
              icon: Icons.gavel_outlined,
              color: const Color(0xFFE53935),
              children: [
                _policy("8", "The penalty amount will use for team activities and every time put in penalty box, need to put with someone as a witness."),
                _policy("9", "When out of annual leave and still ask permission or late will need to put money in penalty box."),
              ],
            ),

            const SizedBox(height: 12),

            /// APPROVAL FLOW SECTION
            _sectionCard(
              title: "AL Approval Flow",
              icon: Icons.account_tree_outlined,
              color: const Color(0xFF8E24AA),
              children: [
                _approvalRow(
                    Icons.arrow_forward, "Less than 1 day", "Requester → Senior → Head"),
                _approvalRow(
                    Icons.arrow_forward, "More than 1 day", "Requester → Senior → Head → GM"),
              ],
            ),

            const SizedBox(height: 12),

            /// FOOTER NOTE
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      color: Colors.amber.shade700, size: 18),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      "This policy will be visible to all employees.",
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// SECTION CARD
  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Section Header
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),

          /// Section Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  /// POLICY ROW
  Widget _policy(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF1A73E8).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A73E8),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 13.5, height: 1.5, color: Color(0xFF1A1A2E)),
            ),
          ),
        ],
      ),
    );
  }

  /// POLICY HIGHLIGHT ROW
  Widget _policyHighlight(String number, String text, String redText) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF1A73E8).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A73E8),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF1A1A2E),
                    height: 1.5),
                children: [
                  TextSpan(text: text),
                  TextSpan(
                    text: redText,
                    style: const TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// APPROVAL ROW
  Widget _approvalRow(IconData icon, String label, String flow) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF8E24AA)),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF1A1A2E),
                    height: 1.5),
                children: [
                  TextSpan(
                    text: "$label:  ",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: flow),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}