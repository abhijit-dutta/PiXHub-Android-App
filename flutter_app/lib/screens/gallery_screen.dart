import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/pixhub_theme.dart';
import '../widgets/shared_widgets.dart';
import 'notifications_screen.dart';

class GalleryScreen extends StatefulWidget {
  final PiXAppState appState;
  const GalleryScreen({super.key, required this.appState});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String _tab = 'All';

  void _openClickLightbox(CommunityClick c) {
    final cs = Theme.of(context).colorScheme;
    final s = widget.appState;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: cs.surfaceContainerLowest,
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.title, style: PiXType.titleLg(cs.onSurface)),
                        Text('${c.handle} · ${c.postedLabel}', style: PiXType.monoSm(cs.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: PiXImage(url: c.imageUrl, fallbackAsset: 'assets/images/highlight_street_rain.jpg'),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: '${c.title} by ${c.handle} · PiXelance'));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Credit copied')));
                      },
                      icon: const Icon(Icons.content_copy, size: 18),
                      label: const Text('Copy credit'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: s.followedCreatorIds.contains(c.handle) ? PiXColors.accentLime : cs.primary,
                        foregroundColor: s.followedCreatorIds.contains(c.handle) ? PiXColors.onAccentLime : cs.onPrimary,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () {
                        s.toggleFollowCreator(c.handle);
                        Navigator.pop(ctx);
                      },
                      child: Text(s.followedCreatorIds.contains(c.handle) ? 'Following' : 'Follow'),
                    ),
                  ),
                ],
              ),
              if (c.permalink != null && c.permalink!.startsWith('http')) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                  onPressed: () => launchUrl(Uri.parse(c.permalink!), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('View Post'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _openPortfolioDetail(GalleryPortfolio p) {
    final cs = Theme.of(context).colorScheme;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(backgroundColor: cs.surface, title: Text('Project', style: PiXType.titleLg(cs.onSurface))),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: PiXImage(url: p.imageUrl, fallbackAsset: 'assets/images/highlight_architecture.jpg'),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    label: Text(p.category, style: PiXType.labelSm(PiXColors.onAccentLime)),
                    backgroundColor: PiXColors.accentLime,
                  ),
                  Chip(label: Text('${p.year}')),
                ],
              ),
              const SizedBox(height: 8),
              Text(p.title, style: PiXType.headlineLgMobile(cs.onSurface)),
              const SizedBox(height: 6),
              Text('Curated by ${p.creatorName} (${p.creatorHandle})', style: PiXType.monoSm(cs.onSurfaceVariant)),
              const SizedBox(height: 12),
              Text(p.description, style: PiXType.bodyLg(cs.onSurface)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;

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
                      Text('Gallery', style: PiXType.headlineLgMobile(cs.onSurface)),
                      Text('Portfolios, Community Clicks & club feed', style: PiXType.bodySm(cs.onSurfaceVariant)),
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
              runSpacing: 8,
              children: ['All', 'Portfolios', 'Community Clicks', 'Instagram'].map((t) {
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

            if (_tab == 'All' || _tab == 'Portfolios') ...[
              const SizedBox(height: 24),
              Text('Weekly Portfolios', style: PiXType.headlineMd(cs.onSurface)),
              const SizedBox(height: 12),
              if (s.portfolios.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    'No public portfolios uploaded yet. Member projects published on pixelancesharda.in appear here automatically.',
                    style: PiXType.bodySm(cs.onSurfaceVariant),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: s.portfolios.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (_, i) {
                    final p = s.portfolios[i];
                    return GestureDetector(
                      onTap: () => _openPortfolioDetail(p),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            PiXImage(url: p.imageUrl, fallbackAsset: 'assets/images/highlight_architecture.jpg'),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Color(0xDD18181B)],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 12,
                              right: 12,
                              bottom: 12,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: PiXType.titleMd(Colors.white)),
                                  Text('by ${p.creatorName}', style: PiXType.bodySm(Colors.white70)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],

            if ((_tab == 'All' || _tab == 'Community Clicks') && s.clicks.isNotEmpty) ...[
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Community Clicks', style: PiXType.headlineMd(cs.onSurface)),
                  Text('Live feed', style: PiXType.monoSm(cs.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: s.clicks.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (_, i) {
                  final c = s.clicks[i];
                  return GestureDetector(
                    onTap: () => _openClickLightbox(c),
                    child: Container(
                      decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: PiXImage(
                              url: c.imageUrl,
                              fallbackAsset: 'assets/images/highlight_macro_botanical.jpg',
                              width: double.infinity,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: PiXType.titleMd(cs.onSurface)),
                                Text(c.handle, maxLines: 1, overflow: TextOverflow.ellipsis, style: PiXType.monoSm(cs.onSurfaceVariant).copyWith(fontSize: 11)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],

            if (_tab == 'All' || _tab == 'Instagram') ...[
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(color: PiXColors.accentLime, shape: BoxShape.circle),
                          child: const Icon(Icons.photo_camera, color: PiXColors.onAccentLime),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('PiXelance Instagram', style: PiXType.titleLg(cs.onSurface)),
                              Text('${s.instagramHandle} · Daily frames & reels', style: PiXType.bodySm(cs.onSurfaceVariant)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PiXLimePillCta(
                      label: 'Open ${s.instagramHandle}',
                      icon: Icons.open_in_new,
                      onPressed: () => launchUrl(Uri.parse(s.instagramUrl), mode: LaunchMode.externalApplication),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
