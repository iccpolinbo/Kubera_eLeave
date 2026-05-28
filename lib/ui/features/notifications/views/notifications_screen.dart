import 'package:flutter/material.dart';

import '../../body/views/body_screen.dart';


// ─── Data Model ──────────────────────────────────────────────────────────────

enum NotifType { leave, approval, rejection, reminder, system, info }

class NotificationItem {
  final String id;
  final NotifType type;
  final String title;
  final String message;
  final DateTime time;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
  });
}

// ─── Page ─────────────────────────────────────────────────────────────────────

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      type: NotifType.approval,
      title: 'Leave Approved',
      message: 'Your annual leave request for Apr 10–12 has been approved by HR.',
      time: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    NotificationItem(
      id: '2',
      type: NotifType.reminder,
      title: 'Upcoming Leave Tomorrow',
      message: 'Reminder: Your approved leave starts tomorrow, Apr 28.',
      time: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    NotificationItem(
      id: '3',
      type: NotifType.leave,
      title: 'New Leave Request',
      message: 'Anather Sanner submitted a leave request for May 3–5.',
      time: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    NotificationItem(
      id: '4',
      type: NotifType.rejection,
      title: 'Leave Rejected',
      message: 'Your leave request for Apr 20 was rejected. Please contact HR.',
      time: DateTime.now().subtract(const Duration(hours: 6)),
      isRead: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<NotificationItem> get _unread => _notifications.where((n) => !n.isRead).toList();
  List<NotificationItem> get _all => _notifications;
  int get _unreadCount => _unread.length;

  void _markAllRead() {
    setState(() {
      for (final n in _notifications) {
        n.isRead = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Keeping your BodyPage structure exactly as it was
    return BodyPage(
      title: const Center(
        child: Text(
          'NOTIFICATION',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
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
      child: Column(
        children: [
          // ── Header Row ──
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [

                    if (_unreadCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF29ABE2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$_unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (_unreadCount > 0)
                  GestureDetector(
                    onTap: _markAllRead,
                    child: const Text(
                      'Mark all read',
                      style: TextStyle(
                        color: Color(0xFF29ABE2),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ── Tab Bar ──
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF29ABE2),
            unselectedLabelColor: const Color(0xFF9098B1),
            indicatorColor: const Color(0xFF29ABE2),
            indicatorWeight: 3,
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 16),
            labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            tabs: [
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Unread'),
                    if (_unreadCount > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(color: Color(0xFFE53935), shape: BoxShape.circle),
                      ),
                    ],
                  ],
                ),
              ),
              const Tab(text: 'All Activity'),
            ],
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // ── Tab Content ──
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _NotifList(
                  items: _unread,
                  onMarkRead: (id) => setState(() => _notifications.firstWhere((n) => n.id == id).isRead = true),
                  onDelete: (id) => setState(() => _notifications.removeWhere((n) => n.id == id)),
                  emptyMessage: 'No unread notifications',
                  emptyIcon: Icons.notifications_none_rounded,
                ),
                _NotifList(
                  items: _all,
                  onMarkRead: (id) => setState(() => _notifications.firstWhere((n) => n.id == id).isRead = true),
                  onDelete: (id) => setState(() => _notifications.removeWhere((n) => n.id == id)),
                  emptyMessage: 'No notifications yet',
                  emptyIcon: Icons.notifications_off_outlined,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Notification List ────────────────────────────────────────────────────────

class _NotifList extends StatelessWidget {
  final List<NotificationItem> items;
  final void Function(String id) onMarkRead;
  final void Function(String id) onDelete;
  final String emptyMessage;
  final IconData emptyIcon;

  const _NotifList({
    required this.items,
    required this.onMarkRead,
    required this.onDelete,
    required this.emptyMessage,
    required this.emptyIcon,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(emptyIcon, size: 60, color: const Color(0xFFCDD3E0)),
            const SizedBox(height: 12),
            Text(
              emptyMessage,
              style: const TextStyle(fontSize: 14, color: Color(0xFF9098B1), fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    final grouped = <String, List<NotificationItem>>{};
    for (final item in items) {
      final key = _dateGroup(item.time);
      grouped.putIfAbsent(key, () => []).add(item);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: grouped.length,
      itemBuilder: (context, index) {
        final entry = grouped.entries.elementAt(index);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                entry.key.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF9098B1),
                  letterSpacing: 1.0,
                ),
              ),
            ),
            ...entry.value.map((item) => _NotifTile(
              item: item,
              onMarkRead: onMarkRead,
              onDelete: onDelete,
            )),
          ],
        );
      },
    );
  }

  String _dateGroup(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(t.year, t.month, t.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return 'Earlier';
  }
}

// ─── Notification Tile ────────────────────────────────────────────────────────

class _NotifTile extends StatelessWidget {
  final NotificationItem item;
  final void Function(String) onMarkRead;
  final void Function(String) onDelete;

  const _NotifTile({required this.item, required this.onMarkRead, required this.onDelete});

  IconData get _icon {
    switch (item.type) {
      case NotifType.approval: return Icons.check_circle_outline_rounded;
      case NotifType.rejection: return Icons.cancel_outlined;
      case NotifType.leave: return Icons.event_note_outlined;
      case NotifType.reminder: return Icons.alarm_outlined;
      case NotifType.system: return Icons.settings_outlined;
      case NotifType.info: return Icons.info_outline_rounded;
    }
  }

  Color get _color {
    switch (item.type) {
      case NotifType.approval: return const Color(0xFF43A047);
      case NotifType.rejection: return const Color(0xFFE53935);
      case NotifType.leave: return const Color(0xFF1E88E5);
      case NotifType.reminder: return const Color(0xFFFFB300);
      default: return const Color(0xFF29ABE2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: const Color(0xFFFFEBEE),
        child: const Icon(Icons.delete_outline, color: Color(0xFFE53935)),
      ),
      onDismissed: (_) => onDelete(item.id),
      child: InkWell(
        onTap: () => onMarkRead(item.id),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: item.isRead ? Colors.white : const Color(0xFFF8FCFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: item.isRead ? const Color(0xFFE8ECF2) : const Color(0xFFD1E9FF),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _color.withAlpha(26),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_icon, color: _color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: item.isRead ? FontWeight.w600 : FontWeight.w800,
                            color: const Color(0xFF1A2340),
                          ),
                        ),
                        const Text(
                          '2h ago',
                          style: TextStyle(fontSize: 10, color: Color(0xFF9098B1)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      style: TextStyle(
                        fontSize: 12,
                        color: item.isRead ? const Color(0xFF6B7280) : const Color(0xFF2D3748),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}