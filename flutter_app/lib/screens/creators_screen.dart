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

  void _openCreatorProfile(CreatorMember c) {
    final cs = Theme.of(context).colorScheme;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => FutureBuilder(
          future: widget.appState.api.fetchCreatorDetail(c.handle),
          builder: (_, snap) {
            final member = snap.data?.member ?? c;
            final projects = snap.data?.portfolio ?? const <GalleryPortfolio>[];
            return Scaffold(
              backgroundColor: cs.surface,
              appBar: AppBar(
                backgroundColor: cs.surface,
                title: Text(member.name, style: PiXType.titleLg(cs.onSurface)),
              ),
              body: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      ClipOval(
                        child: PiXImage(url: member.avatarUrl, fallbackAsset: 'assets/images/avatar_aarav.jpg', width: 72, height: 72),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(child: Text(member.name, style: PiXType.headlineMd(cs.onSurface))),
                                if (member.isVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.verified, size: 18, color: Colors.blue),
                                ],
                              ],
                            ),
                            Text('${member.handle} · ${member.role}', style: PiXType.monoSm(cs.onSurfaceVariant)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(member.bio, style: PiXType.bodyMd(cs.onSurface)),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: PiXColors.accentOf(context), foregroundColor: PiXColors.onAccentOf(context), minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                    onPressed: () => _openContactModal(member),
                    icon: const Icon(Icons.mail_outline),
                    label: const Text('Email Contact'),
                  ),
                  const SizedBox(height: 24),
                  Text('Portfolio (${projects.length})', style: PiXType.headlineMd(cs.onSurface)),
                  const SizedBox(height: 10),
                  if (snap.connectionState == ConnectionState.waiting)
                    const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
                  else if (projects.isEmpty)
                    Text('No public portfolio projects yet.', style: PiXType.bodySm(cs.onSurfaceVariant))
                  else
                    for (final p in projects)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          tileColor: cs.surfaceContainerLow,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: PiXImage(url: p.imageUrl, fallbackAsset: 'assets/images/highlight_architecture.jpg', width: 48, height: 48),
                          ),
                          title: Text(p.title),
                          subtitle: Text('${p.category} · ${p.year}'),
                        ),
                      ),
                ],
              ),
            );
          },
        ),
      ),
    );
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
          padding: const EdgeInsets.fromLTRB(PiXSpacing.pageMargin, 20, PiXSpacing.pageMargin, PiXSpacing.bottomNavClearance),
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
              if (s.documents.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('Club Documents', style: PiXType.headlineMd(cs.onSurface)),
                const SizedBox(height: 10),
                for (final d in s.documents)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      tileColor: cs.surfaceContainerLow,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      leading: const Icon(Icons.description_outlined),
                      title: Text(d.title),
                      subtitle: Text('${d.category} · ${d.date}'),
                      trailing: d.attachmentUrl != null && d.attachmentUrl!.isNotEmpty
                          ? const Icon(Icons.open_in_new, size: 18)
                          : null,
                      onTap: d.attachmentUrl != null && d.attachmentUrl!.startsWith('http')
                          ? () => launchUrl(Uri.parse(d.attachmentUrl!), mode: LaunchMode.externalApplication)
                          : null,
                    ),
                  ),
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
              if (members.isEmpty)
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                  child: Column(
                    children: [
                      Icon(Icons.person_search_outlined, size: 36, color: cs.onSurfaceVariant),
                      const SizedBox(height: 8),
                      Text('No matching profiles', style: PiXType.titleMd(cs.onSurface)),
                      const SizedBox(height: 4),
                      Text('Try another name, handle, or switch tabs.', style: PiXType.bodySm(cs.onSurfaceVariant)),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44), shape: const StadiumBorder()),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                        child: const Text('Clear search'),
                      ),
                    ],
                  ),
                ),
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
                                      decoration: BoxDecoration(color: PiXColors.accentOf(context), borderRadius: BorderRadius.circular(999)),
                                      child: Text(c.role, style: PiXType.labelSm(PiXColors.onAccentOf(context)).copyWith(fontSize: 11)),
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
                          Row(
                            children: [
                              TextButton(
                                onPressed: () => _openCreatorProfile(c),
                                child: const Text('Profile'),
                              ),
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
