import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/pixhub_theme.dart';
import 'admin_screen.dart';
import 'event_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  final PiXAppState appState;
  const NotificationsScreen({super.key, required this.appState});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;
    final isExec = s.profile?.isAdmin == true || s.profile?.isOwner == true;
    final chips = ['All', 'Unread', 'Events', 'Club', 'Account', if (isExec) 'Exec'];

    return ListenableBuilder(
      listenable: s,
      builder: (_, _) {
        final items = s.notifications.where((n) {
          if (_filter == 'All') return true;
          if (_filter == 'Unread') return n.unread;
          if (_filter == 'Exec') return n.category == 'Exec';
          return n.category == _filter;
        }).toList();

        return Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(
            backgroundColor: cs.surface,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notifications', style: PiXType.titleLg(cs.onSurface)),
                Text('Activity & club updates', style: PiXType.bodySm(cs.onSurfaceVariant)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: s.markAllRead,
                child: const Text('Mark read'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: chips.map((f) {
                  final sel = _filter == f;
                  return ChoiceChip(
                    label: Text(f),
                    selected: sel,
                    showCheckmark: false,
                    selectedColor: cs.primary,
                    labelStyle: PiXType.labelMd(sel ? cs.onPrimary : cs.onSurfaceVariant),
                    shape: const StadiumBorder(),
                    onSelected: (_) => setState(() => _filter = f),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              if (isExec && (_filter == 'All' || _filter == 'Exec')) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cs.primary.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Exec Approval', style: PiXType.monoSm(cs.onSurfaceVariant).copyWith(fontSize: 11)),
                      const SizedBox(height: 4),
                      Text(
                        '${s.inquiries.where((i) => i.status == 'open').length} Open Requests & Inquiries',
                        style: PiXType.titleMd(cs.onSurface),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Review creator verification requests and member inquiries in Admin Console.',
                        style: PiXType.bodySm(cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary, shape: const StadiumBorder()),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminScreen(appState: s))),
                        icon: const Icon(Icons.arrow_forward, size: 16),
                        label: const Text('Open Console'),
                      ),
                    ],
                  ),
                ),
              ],

              if (items.isEmpty)
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                  child: Column(
                    children: [
                      Icon(Icons.notifications_off_outlined, size: 36, color: cs.onSurfaceVariant),
                      const SizedBox(height: 8),
                      Text('All caught up', style: PiXType.titleMd(cs.onSurface)),
                      const SizedBox(height: 4),
                      Text('No unread notifications in this category.', style: PiXType.bodySm(cs.onSurfaceVariant)),
                    ],
                  ),
                )
              else
                for (final n in items) ...[
                  GestureDetector(
                    onTap: () => s.markNotifRead(n.id),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: n.unread ? cs.surfaceContainerLowest : cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: n.unread ? cs.primary : cs.outlineVariant.withValues(alpha: 0.35),
                          width: n.unread ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  if (n.unread) ...[
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Text(n.tag, style: PiXType.monoSm(cs.onSurfaceVariant).copyWith(fontSize: 11)),
                                ],
                              ),
                              Text(n.timeAgo, style: PiXType.bodySm(cs.onSurfaceVariant)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(n.title, style: PiXType.titleMd(cs.onSurface)),
                          const SizedBox(height: 4),
                          Text(n.body, style: PiXType.bodySm(cs.onSurfaceVariant)),
                          if (n.actionEventId != null && n.openPass) ...[
                            const SizedBox(height: 10),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary, shape: const StadiumBorder()),
                              onPressed: () {
                                final ev = s.events.where((e) => e.id == n.actionEventId).firstOrNull;
                                if (ev != null) {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(appState: s, event: ev, openPassImmediately: true)));
                                }
                              },
                              icon: const Icon(Icons.qr_code_2, size: 16),
                              label: const Text('View Pass'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }
}
