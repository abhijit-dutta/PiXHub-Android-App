import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/pixhub_theme.dart';
import '../widgets/shared_widgets.dart';
import 'notifications_screen.dart';

class CreatorsScreen extends StatefulWidget {
  final PiXAppState appState;
  const CreatorsScreen({super.key, required this.appState});

  @override
  State<CreatorsScreen> createState() => _CreatorsScreenState();
}

class _CreatorsScreenState extends State<CreatorsScreen> {
  final _searchCtrl = TextEditingController();
  String _tab = 'Creators';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openContactModal(CreatorMember c) {
    final cs = Theme.of(context).colorScheme;
    final subCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Email Contact · ${c.name}', style: PiXType.titleLg(cs.onSurface)),
            const SizedBox(height: 4),
            Text('Address hidden for privacy', style: PiXType.bodySm(cs.onSurfaceVariant)),
            const SizedBox(height: 12),
            TextField(controller: subCtrl, decoration: const InputDecoration(labelText: 'Subject (3–120 chars)', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: msgCtrl, maxLines: 4, decoration: const InputDecoration(labelText: 'Message (10–2000 chars)', border: OutlineInputBorder())),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
              onPressed: () async {
                final res = await widget.appState.api.contactCreator(
                  handle: c.handle,
                  subject: subCtrl.text.trim(),
                  message: msgCtrl.text.trim(),
                );
                if (!ctx.mounted) return;
                final messenger = ScaffoldMessenger.of(ctx);
                Navigator.pop(ctx);
                messenger.showSnackBar(
                  SnackBar(content: Text(res.ok ? 'Message delivered!' : (res.error ?? 'Sign in to contact creators.'))),
                );
              },
              child: const Text('Send Message'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;
    final q = _searchCtrl.text.trim().toLowerCase();

    final mentors = s.team.where((t) => t.group == 'mentor').toList();
    final current = s.team.where((t) => t.group == 'current').toList();
    final former = s.team.where((t) => t.group == 'former').toList();

    final members = s.creators.where((c) {
      if (_tab == 'Creators' && !c.isCreator && s.creators.any((x) => x.isCreator)) return false;
      if (q.isNotEmpty && !c.name.toLowerCase().contains(q) && !c.handle.toLowerCase().contains(q)) return false;
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: s.refreshPublicData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(PiXSpacing.pageMargin, 20, PiXSpacing.pageMargin, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Club Directory', style: PiXType.headlineLgMobile(cs.onSurface)),
                      Text('Creators, members & PiXelance team', style: PiXType.bodySm(cs.onSurfaceVariant)),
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
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: ['Creators', 'Members', 'About Team'].map((t) {
                final sel = _tab == t;
                return ChoiceChip(
                  label: Text(t),
                  selected: sel,
                  showCheckmark: false,
                  selectedColor: cs.primary,
                  backgroundColor: cs.surfaceContainerLowest,
                  labelStyle: PiXType.labelMd(sel ? cs.onPrimary : cs.onSurfaceVariant),
                  shape: const StadiumBorder(),
                  onSelected: (_) => setState(() => _tab = t),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            if (_tab == 'About Team') ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('We Capture to Conquer', style: PiXType.headlineMd(cs.onSurface)),
                    const SizedBox(height: 6),
                    Text(
                      'PiXelance is a student-led photography collective hosting photowalks, studio labs, and curated exhibitions since 2022.',
                      style: PiXType.bodyMd(cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (mentors.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('Mentor & Founders', style: PiXType.headlineMd(cs.onSurface)),
                const SizedBox(height: 10),
                for (final m in mentors) _teamCard(cs, m),
              ],
              if (current.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('Current Team (${current.length})', style: PiXType.headlineMd(cs.onSurface)),
                const SizedBox(height: 10),
                for (final m in current) _teamCard(cs, m),
              ],
              if (former.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('Former Leadership (${former.length})', style: PiXType.headlineMd(cs.onSurface)),
                const SizedBox(height: 10),
                for (final m in former) _teamCard(cs, m),
              ],
              const SizedBox(height: 20),
              Text('Connect with PiXelance', style: PiXType.headlineMd(cs.onSurface)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ('Instagram', s.instagramUrl),
                  ('Website', 'https://www.pixelancesharda.in'),
                ].map((pair) => OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), shape: const StadiumBorder()),
                  onPressed: () => launchUrl(Uri.parse(pair.$2), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(pair.$1),
                )).toList(),
              ),
            ] else ...[
              PiXSearchBar(
                controller: _searchCtrl,
                hint: 'Search ${_tab.toLowerCase()}...',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              for (final c in members) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipOval(
                            child: PiXImage(
                              url: c.avatarUrl,
                              fallbackAsset: 'assets/images/avatar_aarav.jpg',
                              width: 52,
                              height: 52,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.name, style: PiXType.titleLg(cs.onSurface)),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(color: PiXColors.accentLime, borderRadius: BorderRadius.circular(999)),
                                      child: Text(c.role, style: PiXType.labelSm(PiXColors.onAccentLime).copyWith(fontSize: 11)),
                                    ),
                                    Text(c.handle, style: PiXType.monoSm(cs.onSurfaceVariant).copyWith(fontSize: 11)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(c.bio, maxLines: 2, overflow: TextOverflow.ellipsis, style: PiXType.bodyMd(cs.onSurfaceVariant)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(c.tags.join(' · '), style: PiXType.monoSm(cs.onSurfaceVariant).copyWith(fontSize: 11)),
                          TextButton.icon(
                            onPressed: () => _openContactModal(c),
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(Icons.arrow_forward, size: 16),
                            label: const Text('Contact'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _teamCard(ColorScheme cs, TeamMemberItem m) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              ClipOval(
                child: PiXImage(
                  url: m.imageUrl,
                  fallbackAsset: 'assets/images/avatar_elena.jpg',
                  width: 48,
                  height: 48,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.name, style: PiXType.titleMd(cs.onSurface)),
                    Text(
                      [m.title, if (m.period != null && m.period!.isNotEmpty) m.period!, if (m.year != null && m.year!.isNotEmpty) m.year!]
                          .join(' · '),
                      style: PiXType.bodySm(cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
