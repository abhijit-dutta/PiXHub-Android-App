import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/pixhub_theme.dart';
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

    return ListenableBuilder(
      listenable: s,
      builder: (_, _) {
        final items = s.notifications.where((n) => _filter == 'All' || n.category == _filter).toList();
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
                children: ['All', 'Events', 'Club', 'Account'].map((f) {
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
              if (items.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
                  child: Text('You’re all caught up!', textAlign: TextAlign.center, style: PiXType.bodyMd(cs.onSurfaceVariant)),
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
                          color: n.unread ? PiXColors.accentLime : cs.outlineVariant.withValues(alpha: 0.35),
                          width: n.unread ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(n.tag, style: PiXType.monoSm(cs.onSurfaceVariant).copyWith(fontSize: 11)),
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
