import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/pixhub_theme.dart';
import '../widgets/shared_widgets.dart';
import 'event_detail_screen.dart';
import 'notifications_screen.dart';

class EventsScreen extends StatefulWidget {
  final PiXAppState appState;
  const EventsScreen({super.key, required this.appState});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final _searchCtrl = TextEditingController();
  bool _lumaTab = false;
  String _statusTab = 'All';
  String _modeFilter = 'All Modes';
  String _catFilter = 'All Types';

  static const _modes = ['All Modes', 'Offline', 'Online', 'Hybrid'];
  static const _cats = ['All Types', 'Photowalk', 'Workshop', 'Seminar', 'Exhibition', 'Webinar', 'Competition', 'Meetup'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openFilters() {
    final cs = Theme.of(context).colorScheme;
    var dMode = _modeFilter;
    var dCat = _catFilter;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cs.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Filters', style: PiXType.headlineMd(cs.onSurface)),
              const SizedBox(height: 12),
              Text('Mode', style: PiXType.labelLg(cs.onSurface)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _modes.map((m) => ChoiceChip(
                  label: Text(m, style: TextStyle(color: dMode == m ? PiXColors.onAccentOf(context) : cs.onSurface)),
                  selected: dMode == m,
                  selectedColor: PiXColors.accentOf(context),
                  checkmarkColor: PiXColors.onAccentOf(context),
                  onSelected: (_) => setSheet(() => dMode = m),
                )).toList(),
              ),
              const SizedBox(height: 14),
              Text('Category', style: PiXType.labelLg(cs.onSurface)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _cats.map((c) => ChoiceChip(
                  label: Text(c, style: TextStyle(color: dCat == c ? PiXColors.onAccentOf(context) : cs.onSurface)),
                  selected: dCat == c,
                  selectedColor: PiXColors.accentOf(context),
                  checkmarkColor: PiXColors.onAccentOf(context),
                  onSelected: (_) => setSheet(() => dCat = c),
                )).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                      onPressed: () => setSheet(() {
                        dMode = 'All Modes';
                        dCat = 'All Types';
                      }),
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () {
                        setState(() {
                          _modeFilter = dMode;
                          _catFilter = dCat;
                        });
                        Navigator.pop(ctx);
                      },
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLuma(ClubEvent ev) {
    final cs = Theme.of(context).colorScheme;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surfaceContainerLowest,
        title: Text('Opening Luma', style: PiXType.titleLg(cs.onSurface)),
        content: Text(
          'This event is hosted on Luma. Continue to open the registration page in your browser?',
          style: PiXType.bodyMd(cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Stay')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary),
            onPressed: () {
              Navigator.pop(ctx);
              launchUrl(Uri.parse(ev.lumaUrl ?? 'https://lu.ma/pixelance'), mode: LaunchMode.externalApplication);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;
    final q = _searchCtrl.text.trim().toLowerCase();

    final list = s.events.where((e) {
      if (_lumaTab != e.isLuma) return false;
      if (_statusTab == 'Upcoming' && e.status != 'upcoming') return false;
      if (_statusTab == 'Ongoing' && e.status != 'ongoing') return false;
      if (_statusTab == 'Past' && e.status != 'past') return false;
      if (_modeFilter != 'All Modes' && !e.mode.toLowerCase().contains(_modeFilter.toLowerCase())) return false;
      if (_catFilter != 'All Types' && !e.category.toLowerCase().contains(_catFilter.toLowerCase())) return false;
      if (q.isNotEmpty && !e.title.toLowerCase().contains(q) && !e.venue.toLowerCase().contains(q)) return false;
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: s.refreshPublicData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(PiXSpacing.pageMargin, 20, PiXSpacing.pageMargin, PiXSpacing.bottomNavClearance),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Club Events', style: PiXType.headlineLgMobile(cs.onSurface)),
                      Text(
                        s.isGuest ? 'Public club calendar' : '${s.passes.length} active passes on your calendar',
                        style: PiXType.bodySm(cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (!s.isGuest)
                  PiXBellButton(
                    unreadCount: s.unreadCount,
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationsScreen(appState: s))),
                  ),
              ],
            ),
            const SizedBox(height: 18),

            // M3 Segmented Source Switcher (Website Hosted | Luma Events)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(999)),
              child: Row(
                children: [
                  Expanded(
                    child: _SourceTab(
                      label: 'Website Hosted',
                      icon: Icons.language,
                      active: !_lumaTab,
                      onTap: () => setState(() => _lumaTab = false),
                    ),
                  ),
                  Expanded(
                    child: _SourceTab(
                      label: 'Luma Events',
                      icon: Icons.open_in_new,
                      active: _lumaTab,
                      onTap: () => setState(() => _lumaTab = true),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            PiXSearchBar(
              controller: _searchCtrl,
              hint: 'Search events or venues...',
              actionLabel: 'Filters',
              onChanged: (_) => setState(() {}),
              onActionTap: _openFilters,
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['All', 'Upcoming', 'Ongoing', 'Past'].map((t) {
                final sel = _statusTab == t;
                return ChoiceChip(
                  label: Text(t),
                  selected: sel,
                  showCheckmark: false,
                  selectedColor: cs.primary,
                  backgroundColor: cs.surfaceContainerLowest,
                  labelStyle: PiXType.labelMd(sel ? cs.onPrimary : cs.onSurfaceVariant),
                  shape: const StadiumBorder(),
                  onSelected: (_) => setState(() => _statusTab = t),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            if (list.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  children: [
                    Icon(Icons.event_busy_outlined, size: 36, color: cs.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('No events published yet', style: PiXType.titleMd(cs.onSurface)),
                    const SizedBox(height: 4),
                    Text(
                      'New photowalks, studio labs, and Luma seminars from pixelancesharda.in will appear here automatically.',
                      textAlign: TextAlign.center,
                      style: PiXType.bodySm(cs.onSurfaceVariant),
                    ),
                  ],
                ),
              )
            else
              for (final ev in list) ...[
                _EventCard(
                  ev: ev,
                  pass: s.passForEvent(ev.id),
                  onOpen: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(appState: s, event: ev))),
                  onPass: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(appState: s, event: ev, openPassImmediately: true))),
                  onLuma: () => _confirmLuma(ev),
                ),
                const SizedBox(height: 16),
              ],
          ],
        ),
      ),
    );
  }
}

class _SourceTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _SourceTab({required this.label, required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: active ? cs.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: active ? cs.onPrimary : cs.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(label, style: PiXType.labelMd(active ? cs.onPrimary : cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final ClubEvent ev;
  final EventPass? pass;
  final VoidCallback onOpen;
  final VoidCallback onPass;
  final VoidCallback onLuma;

  const _EventCard({required this.ev, this.pass, required this.onOpen, required this.onPass, required this.onLuma});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final confirmed = pass?.state == 'confirmed' || pass?.state == 'checkedin';
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(24), border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35))),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 170,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PiXImage(url: ev.imageUrl, fallbackAsset: 'assets/images/event_studio_lab.jpg'),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(999)),
                          child: Text(ev.shortDate, style: PiXType.monoSm(Colors.white).copyWith(fontSize: 11)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: confirmed ? PiXColors.accentOf(context) : cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(999)),
                          child: Text(
                            confirmed ? 'Registered' : (ev.isLuma ? 'Luma' : ev.category),
                            style: PiXType.labelSm(confirmed ? PiXColors.onAccentOf(context) : cs.onSurface),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ev.title, style: PiXType.titleLg(cs.onSurface)),
                  const SizedBox(height: 4),
                  Text('${ev.shortVenue} · ${ev.goingCount}/${ev.capacity} Going', style: PiXType.bodySm(cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  Text(ev.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: PiXType.bodyMd(cs.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  if (confirmed)
                    Row(
                      children: [
                        Expanded(child: PiXLimePillCta(label: 'Show pass', icon: Icons.qr_code_2, onPressed: onPass)),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), shape: const StadiumBorder()),
                          onPressed: onOpen,
                          child: const Text('Details'),
                        ),
                      ],
                    )
                  else if (ev.isLuma)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                      onPressed: onLuma,
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Register on Luma'),
                    )
                  else
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                      onPressed: onOpen,
                      icon: const Icon(Icons.event_available, size: 18),
                      label: const Text('RSVP for Event'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
