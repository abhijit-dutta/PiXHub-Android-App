import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/pixhub_theme.dart';
import '../widgets/shared_widgets.dart';
import 'event_detail_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  final PiXAppState appState;
  const HomeScreen({super.key, required this.appState});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  String _greeting() {
    if (widget.appState.isGuest) return 'Explore PiXHub';
    final h = DateTime.now().hour;
    final prefix = h >= 12 && h < 17
        ? 'Good afternoon'
        : (h >= 17 || h < 5)
            ? 'Good evening'
            : 'Good morning';
    final first = (widget.appState.profile?.fullName ?? 'Creator').split(' ').first;
    return '$prefix, $first';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;
    final q = _query.trim().toLowerCase();

    final featuredEvent = s.events.isNotEmpty ? s.events.first : null;
    final featuredPass = featuredEvent != null ? s.passForEvent(featuredEvent.id) : null;
    final clicks = s.clicks
        .where((c) => q.isEmpty || c.title.toLowerCase().contains(q) || c.handle.toLowerCase().contains(q))
        .take(2)
        .toList();
    final featuredCreators = s.creators
        .where((c) => q.isEmpty || c.name.toLowerCase().contains(q) || c.specialty.toLowerCase().contains(q))
        .take(2)
        .toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: s.refreshPublicData,
        child: ListView(
          controller: _scrollCtrl,
          padding: const EdgeInsets.fromLTRB(PiXSpacing.pageMargin, 20, PiXSpacing.pageMargin, PiXSpacing.bottomNavClearance),
          children: [
            // Exact Stitch Greeting Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_greeting(), style: PiXType.headlineLgMobile(cs.onSurface)),
                      const SizedBox(height: 2),
                      Text(
                        s.isGuest ? 'Public club preview' : 'PiXelance · ${s.profile?.role ?? 'Member'}',
                        style: PiXType.bodySm(cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (s.isGuest)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      minimumSize: const Size(0, 48),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    onPressed: s.logout,
                    child: const Text('Sign in'),
                  )
                else ...[
                  PiXBellButton(
                    unreadCount: s.unreadCount,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NotificationsScreen(appState: s)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => s.setTab(4),
                    child: ClipOval(
                      child: PiXImage(
                        url: s.profile?.avatarUrl ?? '',
                        fallbackAsset: 'assets/images/avatar_maya.jpg',
                        width: 48,
                        height: 48,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // Search Bar (exact pill + embedded dark tune button)
            PiXSearchBar(
              controller: _searchCtrl,
              hint: 'Search events, photos, creators...',
              onChanged: (v) => setState(() => _query = v),
              onActionTap: () => s.setTab(1),
            ),

            // Announcement Banner (live /api/billboard)
            if (s.billboard != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: PiXColors.accentOf(context),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.campaign, size: 20, color: PiXColors.onAccentOf(context)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.billboard!.title, style: PiXType.titleMd(cs.onSurface)),
                          const SizedBox(height: 4),
                          Text(s.billboard!.subtitle, style: PiXType.bodySm(cs.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Featured Event Hero Card (exact 320px rounded-xl w/ lime pill + white QR circle)
            if (featuredEvent != null) ...[
              const SizedBox(height: 28),
              _SectionHeader(
                title: 'Featured Event',
                action: 'All events',
                onTap: () => s.setTab(1),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventDetailScreen(appState: s, event: featuredEvent),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: SizedBox(
                    height: 320,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PiXImage(
                          url: featuredEvent.imageUrl,
                          fallbackAsset: 'assets/images/event_photowalk.jpg',
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0xB318181B), Color(0xEE18181B)],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 16,
                          left: 16,
                          right: 16,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  featuredEvent.shortDate,
                                  style: PiXType.monoSm(PiXColors.lightOnSurface),
                                ),
                              ),
                              Material(
                                color: s.savedEventIds.contains(featuredEvent.id)
                                    ? PiXColors.accentOf(context)
                                    : Colors.white.withValues(alpha: 0.9),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => s.toggleSaveEvent(featuredEvent.id),
                                  child: SizedBox(
                                    width: 48,
                                    height: 48,
                                    child: Icon(
                                      s.savedEventIds.contains(featuredEvent.id)
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      size: 20,
                                      color: s.savedEventIds.contains(featuredEvent.id)
                                          ? PiXColors.onAccentOf(context)
                                          : PiXColors.lightOnSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${featuredPass?.state == 'confirmed' ? 'Confirmed · ' : ''}${featuredEvent.shortVenue} · ${featuredEvent.goingCount}/${featuredEvent.capacity} Going',
                                style: PiXType.labelSm(Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                featuredEvent.title,
                                style: PiXType.headlineLgMobile(Colors.white),
                              ),
                              const SizedBox(height: 12),
                              PiXLimePillCta(
                                label: featuredPass?.state == 'confirmed'
                                    ? 'Show pass'
                                    : 'RSVP & View Details',
                                icon: featuredPass?.state == 'confirmed'
                                    ? Icons.qr_code_2
                                    : Icons.arrow_forward,
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EventDetailScreen(
                                      appState: s,
                                      event: featuredEvent,
                                      openPassImmediately: featuredPass?.state == 'confirmed',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],

            // Gallery & Clicks (exact 2-col 3:4 cards)
            if (clicks.isNotEmpty) ...[
              const SizedBox(height: 28),
              _SectionHeader(
                title: 'Gallery & Clicks',
                action: 'Open gallery',
                onTap: () => s.setTab(2),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < clicks.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => s.setTab(2),
                        child: Container(
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AspectRatio(
                                aspectRatio: 3 / 4,
                                child: PiXImage(
                                  url: clicks[i].imageUrl,
                                  fallbackAsset: i == 0
                                      ? 'assets/images/highlight_architecture.jpg'
                                      : 'assets/images/highlight_portrait.jpg',
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      clicks[i].title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: PiXType.titleMd(cs.onSurface),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'by ${clicks[i].handle}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: PiXType.bodySm(cs.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],

            // Featured Creators (exact flat tonal cards)
            if (featuredCreators.isNotEmpty) ...[
              const SizedBox(height: 28),
              _SectionHeader(
                title: 'Featured Creators',
                action: 'Explore all',
                onTap: () => s.setTab(3),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < featuredCreators.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                Material(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => s.setTab(3),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ClipOval(
                            child: PiXImage(
                              url: featuredCreators[i].avatarUrl,
                              fallbackAsset: i == 0
                                  ? 'assets/images/avatar_aarav.jpg'
                                  : 'assets/images/avatar_elena.jpg',
                              width: 48,
                              height: 48,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(featuredCreators[i].name, style: PiXType.titleMd(cs.onSurface)),
                                Text(
                                  '${featuredCreators[i].handle} · ${featuredCreators[i].specialty}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PiXType.bodySm(cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],

            // PiXelance Club Stats (exact Stitch tonal surfaceContainerLow card w/ hairline grid)
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('We Capture to Conquer', style: PiXType.titleMd(cs.onSurface)),
                      Text('EST. 2022', style: PiXType.monoSm(cs.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.25)),
                      ),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          _StatCol(value: '${s.stats?.totalMembers ?? '—'}', label: 'Members'),
                          VerticalDivider(width: 1, color: cs.outlineVariant.withValues(alpha: 0.25)),
                          _StatCol(value: '${s.stats?.totalEvents ?? s.events.length}', label: 'Events'),
                          VerticalDivider(width: 1, color: cs.outlineVariant.withValues(alpha: 0.25)),
                          _StatCol(value: '${s.stats?.totalTeam ?? s.team.length}', label: 'Team'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: () => s.setTab(3),
                        iconAlignment: IconAlignment.end,
                        icon: Icon(Icons.chevron_right, size: 18, color: cs.onSurface),
                        label: Text('About PiXelance & Socials', style: PiXType.labelMd(cs.onSurface)),
                      ),
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: cs.surfaceContainer,
                          foregroundColor: cs.onSurfaceVariant,
                          minimumSize: const Size(0, 40),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        onPressed: () => _scrollCtrl.animateTo(
                          0,
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                        ),
                        icon: const Icon(Icons.arrow_upward, size: 16),
                        label: const Text('Top'),
                      ),
                    ],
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onTap;

  const _SectionHeader({required this.title, required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: PiXType.headlineMd(cs.onSurface)),
        Material(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Text(action, style: PiXType.labelMd(cs.onSurface)),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCol extends StatelessWidget {
  final String value;
  final String label;
  const _StatCol({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Text(value, style: PiXType.headlineMd(cs.onSurface)),
          const SizedBox(height: 2),
          Text(label, style: PiXType.labelSm(cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}
