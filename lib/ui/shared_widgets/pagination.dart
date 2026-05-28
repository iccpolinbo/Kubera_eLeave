import 'package:flutter/material.dart';

class PaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final ValueChanged<int>? onPageTap;

  const PaginationWidget({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPrev,
    required this.onNext,
    this.onPageTap,
  });

  static const Color _border   = Color(0xFFE2E8F0);
  static const Color _surface  = Color(0xFFF1F5F9);
  static const Color _textDark = Color(0xFF334155);
  static const Color _textGrey = Color(0xFFADB5BD);

  List<int?> _visiblePages() {
    if (totalPages <= 5) return List.generate(totalPages, (i) => i + 1);
    if (currentPage <= 3) return [1, 2, 3, null, totalPages];
    if (currentPage >= totalPages - 2) {
      return [1, null, totalPages - 2, totalPages - 1, totalPages];
    }
    return [1, null, currentPage - 1, currentPage, currentPage + 1, null, totalPages];
  }

  @override
  Widget build(BuildContext context) {
    final pages = _visiblePages();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        children: [
          // Prev
          _ArrowBtn(
            icon: Icons.chevron_left_rounded,
            enabled: onPrev != null,
            onTap: onPrev,
          ),

          const SizedBox(width: 4),

          // Page circles
          ...pages.map((p) {
            if (p == null) {
              return const SizedBox(
                width: 32,
                height: 32,
                child: Center(
                  child: Text(
                    '···',
                    style: TextStyle(fontSize: 12, color: _textGrey),
                  ),
                ),
              );
            }
            return _PageCircle(
              page: p,
              isActive: p == currentPage,
              onTap: onPageTap != null ? () => onPageTap!(p) : null,
            );
          }),

          const SizedBox(width: 4),

          // Next
          _ArrowBtn(
            icon: Icons.chevron_right_rounded,
            enabled: onNext != null,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

// ── Arrow Button ──────────────────────────────────────────────────────────
class _ArrowBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback? onTap;

  const _ArrowBtn({
    required this.icon,
    required this.enabled,
    this.onTap,
  });

  static const Color _border  = Color(0xFFE2E8F0);
  static const Color _surface = Color(0xFFF1F5F9);
  static const Color _primary = Color(0xFF0EA5E9);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _border),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? _primary : const Color(0xFFCBD5E1),
        ),
      ),
    );
  }
}

// ── Page Circle ───────────────────────────────────────────────────────────
class _PageCircle extends StatelessWidget {
  final int page;
  final bool isActive;
  final VoidCallback? onTap;

  const _PageCircle({
    required this.page,
    required this.isActive,
    this.onTap,
  });

  static const Color _border   = Color(0xFFCBD5E1);
  static const Color _textDark = Color(0xFF334155);
  static const Color _textGrey = Color(0xFFADB5BD);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? Colors.white : Colors.transparent,
          border: isActive ? Border.all(color: _border, width: 1.5) : null,
        ),
        child: Center(
          child: Text(
            '$page',
            style: TextStyle(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? _textDark : _textGrey,
            ),
          ),
        ),
      ),
    );
  }
}