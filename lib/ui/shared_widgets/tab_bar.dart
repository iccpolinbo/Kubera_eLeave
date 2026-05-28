// lib/views/widgets/status_tabs_widget.dart
import 'package:flutter/material.dart';

class StatusTabsWidget extends StatefulWidget {
  final int initialIndex;           // ✅ NEW — set active tab on load
  final Function(int)? onTabChanged;
  final Function(int)? onTabSelected; // alias for onTabChanged
  final VoidCallback? onLeaveBalanceTap;
  final VoidCallback? onPendingTap;
  final VoidCallback? onApprovedTap;
  final VoidCallback? onRejectedTap;
  final VoidCallback? onCanceledTap;

  const StatusTabsWidget({
    super.key,
    this.initialIndex = 0,          // ✅ default = Leave Balance
    this.onTabChanged,
    this.onTabSelected,
    this.onLeaveBalanceTap,
    this.onPendingTap,
    this.onApprovedTap,
    this.onRejectedTap,
    this.onCanceledTap,
  });

  @override
  State<StatusTabsWidget> createState() => _StatusTabsWidgetState();
}

class _StatusTabsWidgetState extends State<StatusTabsWidget> {
  static const Color _blue = Color(0xFF29ABE2);
  late int _selectedStatusIndex;

  @override
  void initState() {
    super.initState();
    _selectedStatusIndex = widget.initialIndex; // ✅ set active from parent
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [

            // ── Leave Balance (index 0) ──
            Expanded(
              child: GestureDetector(
                onTap: () {
                  _updateIndex(0);
                  widget.onLeaveBalanceTap?.call();
                },
                child: _buildStatusTab(
                  index: 0,
                  iconWidget: Icon(
                    Icons.account_balance_wallet,
                    color: _selectedStatusIndex == 0 ? Colors.white : _blue,
                    size: 18,
                  ),
                  bgColor: _selectedStatusIndex == 0
                      ? _blue
                      : const Color(0xFFE8F6FD),
                  label: 'Leave\nBalance',
                ),
              ),
            ),
            const VerticalDivider(color: Color(0xFFEEEEEE), thickness: 1, width: 1),

            // ── Pending (index 1) ──
            Expanded(
              child: GestureDetector(
                onTap: () {
                  _updateIndex(1);
                  widget.onPendingTap?.call();
                },
                child: _buildStatusTab(
                  index: 1,
                  iconWidget: Icon(
                    Icons.access_time,
                    color: _selectedStatusIndex == 1 ? Colors.white : Colors.orange,
                    size: 18,
                  ),
                  bgColor: _selectedStatusIndex == 1
                      ? Colors.orange
                      : const Color(0xFFFFF3E0),
                  label: 'Pending',
                ),
              ),
            ),
            const VerticalDivider(color: Color(0xFFEEEEEE), thickness: 1, width: 1),

            // ── Approved (index 2) ──
            Expanded(
              child: GestureDetector(
                onTap: () {
                  _updateIndex(2);
                  widget.onApprovedTap?.call();
                },
                child: _buildStatusTab(
                  index: 2,
                  iconWidget: Icon(
                    Icons.check_circle,
                    color: _selectedStatusIndex == 2 ? Colors.white : Colors.green,
                    size: 18,
                  ),
                  bgColor: _selectedStatusIndex == 2
                      ? Colors.green
                      : const Color(0xFFE8F5E9),
                  label: 'Approved',
                ),
              ),
            ),
            const VerticalDivider(color: Color(0xFFEEEEEE), thickness: 1, width: 1),

            // ── Rejected (index 3) ──
            Expanded(
              child: GestureDetector(
                onTap: () {
                  _updateIndex(3);
                  widget.onRejectedTap?.call();
                },
                child: _buildStatusTab(
                  index: 3,
                  iconWidget: Icon(
                    Icons.block_outlined,
                    color: _selectedStatusIndex == 3 ? Colors.white : Colors.red,
                    size: 18,
                  ),
                  bgColor: _selectedStatusIndex == 3
                      ? Colors.red
                      : const Color(0xFFFFEBEE),
                  label: 'Rejected',
                ),
              ),
            ),
            const VerticalDivider(color: Color(0xFFEEEEEE), thickness: 1, width: 1),

            // ── Canceled (index 4) ──
            Expanded(
              child: GestureDetector(
                onTap: () {
                  _updateIndex(4);
                  widget.onCanceledTap?.call();
                },
                child: _buildStatusTab(
                  index: 4,
                  iconWidget: Icon(
                    Icons.cancel_outlined,
                    color: _selectedStatusIndex == 4 ? Colors.white : Colors.grey,
                    size: 18,
                  ),
                  bgColor: _selectedStatusIndex == 4
                      ? Colors.grey
                      : const Color(0xFFF5F5F5),
                  label: 'Canceled',
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }

  void _updateIndex(int index) {
    setState(() {
      _selectedStatusIndex = index;
    });
    widget.onTabChanged?.call(index);
    widget.onTabSelected?.call(index);
  }

  Widget _buildStatusTab({
    required int index,
    required Widget iconWidget,
    required Color bgColor,
    required String label,
  }) {
    final bool isActive = _selectedStatusIndex == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? bgColor.withAlpha(26) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(child: iconWidget),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? Colors.black87 : Colors.black54,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withAlpha(51),
        blurRadius: 8,
        spreadRadius: 0,
        offset: const Offset(0, 1),
      ),
    ],
  );
}