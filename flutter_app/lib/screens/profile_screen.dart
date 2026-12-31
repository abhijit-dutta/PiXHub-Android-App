import 'package:material_ui/material_ui.dart';
import '../services/update_service.dart';
import '../state/app_state.dart';
import '../theme/pixhub_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/update_dialog.dart';
import 'admin_screen.dart';
import 'event_detail_screen.dart';
import 'notifications_screen.dart';

class ProfileScreen extends StatefulWidget {
  final PiXAppState appState;
  const ProfileScreen({super.key, required this.appState});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _showPortfolio = true;

  void _openEditProfile() {
    final s = widget.appState;
    final p = s.profile;
    if (p == null) return;
    final nameCtrl = TextEditingController(text: p.fullName);
    final userCtrl = TextEditingController(text: p.username);
    final phoneCtrl = TextEditingController(text: p.phone);
    final bioCtrl = TextEditingController(text: p.bio);
    final igCtrl = TextEditingController(text: p.instagram);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          appBar: AppBar(
            title: const Text('Edit Profile'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: PiXColors.accentLime, foregroundColor: PiXColors.onAccentLime),
                  onPressed: () async {
                    final next = p.copyWith(
                      fullName: nameCtrl.text.trim(),
                      username: userCtrl.text.trim().replaceFirst(RegExp(r'^@'), ''),
                      phone: phoneCtrl.text.trim(),
                      bio: bioCtrl.text.trim(),
                      instagram: igCtrl.text.trim(),
                    );
                    await s.api.syncProfile(next);
                    await s.refreshBootstrap();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: userCtrl, decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone (Private)', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: bioCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Bio', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: igCtrl, decoration: const InputDecoration(labelText: 'Instagram Handle', border: OutlineInputBorder())),
            ],
          ),
        ),
      ),
    );
  }

  void _openSettings() {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => ListenableBuilder(
          listenable: s,
          builder: (_, _) {
            final p = s.profile;
            return Scaffold(
              backgroundColor: cs.surface,
              appBar: AppBar(backgroundColor: cs.surface, title: Text('Settings', style: PiXType.titleLg(cs.onSurface))),
              body: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text('Appearance', style: PiXType.labelLg(cs.onSurfaceVariant)),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('System')),
                      ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Light')),
                      ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Dark')),
                    ],
                    selected: {s.themeMode},
                    onSelectionChanged: (set) => s.setThemeMode(set.first),
                  ),
                  if (p != null) ...[
                    const SizedBox(height: 24),
                    Text('Privacy', style: PiXType.labelLg(cs.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: p.publicDirectory,
                      title: const Text('Public Directory Profile'),
                      subtitle: const Text('Email, phone & IDs stay private'),
                      onChanged: (v) async {
                        await s.api.syncProfile(p.copyWith(publicDirectory: v));
                        await s.refreshBootstrap();
                      },
                    ),
                    SwitchListTile(
                      value: p.showAcademicDetails,
                      title: const Text('Show Academic Details'),
                      onChanged: (v) async {
                        await s.api.syncProfile(p.copyWith(showAcademicDetails: v));
                        await s.refreshBootstrap();
                      },
                    ),
                    SwitchListTile(
                      value: p.showGender,
                      title: const Text('Show Gender on Profile'),
                      onChanged: (v) async {
                        await s.api.syncProfile(p.copyWith(showGender: v));
                        await s.refreshBootstrap();
                      },
                    ),
                  ],
                  const SizedBox(height: 20),
                  ListTile(
                    tileColor: cs.surfaceContainerLow,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    leading: const Icon(Icons.admin_panel_settings),
                    title: const Text('Admin Console'),
                    subtitle: const Text('Check-In Desk & Executive tools'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => AdminScreen(appState: s)));
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    tileColor: cs.surfaceContainerLow,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    leading: const Icon(Icons.system_update),
                    title: const Text('Check for App Updates'),
                    subtitle: const Text('Download & install latest APK directly'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final res = await PiXUpdateService.checkForUpdate();
                      if (!ctx.mounted) return;
                      if (res.update != null) {
                        await showPiXUpdateDialog(ctx, res.update!);
                      } else {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text(res.message ?? 'Version ${res.currentVersion}')),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.errorContainer,
                      foregroundColor: cs.onErrorContainer,
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await s.logout();
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Log out of PiXHub'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;

    if (s.isGuest || s.profile == null) {
      return SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('My Profile', style: PiXType.headlineLgMobile(cs.onSurface)),
              Text('Public preview session', style: PiXType.bodySm(cs.onSurfaceVariant)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(color: cs.surfaceContainer, shape: BoxShape.circle),
                          child: Icon(Icons.person_outline, size: 28, color: cs.onSurfaceVariant),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Browsing as Guest', style: PiXType.titleLg(cs.onSurface)),
                              Text('Sign in to access your passes, portfolio, and club profile.', style: PiXType.bodySm(cs.onSurfaceVariant)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: PiXColors.accentLime, foregroundColor: PiXColors.onAccentLime, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                      onPressed: s.logout,
                      child: const Text('Sign in to PiXHub'),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      );
    }

    final p = s.profile!;
    final activePasses = s.passes.where((x) => x.state == 'confirmed' || x.state == 'checkedin').toList();
    final attended = s.passes.where((x) => x.state == 'completed').toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(PiXSpacing.pageMargin, 20, PiXSpacing.pageMargin, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My Profile', style: PiXType.headlineLgMobile(cs.onSurface)),
                    Text('PiXelance Club Member', style: PiXType.bodySm(cs.onSurfaceVariant)),
                  ],
                ),
              ),
              PiXBellButton(
                unreadCount: s.unreadCount,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationsScreen(appState: s))),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                style: IconButton.styleFrom(minimumSize: const Size(48, 48), backgroundColor: cs.surfaceContainerLow),
                onPressed: _openSettings,
                icon: Icon(Icons.settings_outlined, color: cs.onSurface),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Exact Stitch Identity Card w/ 3-col hairline stats strip
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ClipOval(
                      child: PiXImage(url: p.avatarUrl, fallbackAsset: 'assets/images/avatar_maya.jpg', width: 80, height: 80),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(p.fullName, style: PiXType.titleLg(cs.onSurface)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: PiXColors.accentLime, borderRadius: BorderRadius.circular(999)),
                                child: Text(p.role, style: PiXType.labelSm(PiXColors.onAccentLime).copyWith(fontSize: 11)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('@${p.username} · Since ${p.sinceYear}', style: PiXType.monoSm(cs.onSurfaceVariant)),
                          Text('${p.affiliation} ${p.program.isNotEmpty ? '· ${p.program}' : ''}', style: PiXType.bodySm(cs.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ],
                ),
                if (p.bio.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(p.bio, style: PiXType.bodyMd(cs.onSurfaceVariant)),
                ],
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.symmetric(horizontal: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.25))),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        _MiniStat('${activePasses.length}', 'Passes'),
                        VerticalDivider(width: 1, color: cs.outlineVariant.withValues(alpha: 0.25)),
                        _MiniStat('${s.myPortfolios.length}', 'Portfolio'),
                        VerticalDivider(width: 1, color: cs.outlineVariant.withValues(alpha: 0.25)),
                        _MiniStat('${attended.length}', 'Attended'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(backgroundColor: cs.surfaceContainerLowest, foregroundColor: cs.onSurface, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                  onPressed: _openEditProfile,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Profile'),
                ),
              ],
            ),
          ),

          if (activePasses.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('My Event Passes', style: PiXType.headlineMd(cs.onSurface)),
            const SizedBox(height: 10),
            for (final pass in activePasses)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  tileColor: cs.surfaceContainerLow,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  leading: const CircleAvatar(backgroundColor: PiXColors.accentLime, child: Icon(Icons.qr_code_2, color: PiXColors.onAccentLime)),
                  title: Text(pass.eventTitle),
                  subtitle: Text('${pass.dateLabel} · ${pass.venue}'),
                  trailing: const Text('View'),
                  onTap: () {
                    final ev = s.events.where((e) => e.id == pass.eventId).firstOrNull;
                    if (ev != null) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(appState: s, event: ev, openPassImmediately: true)));
                    }
                  },
                ),
              ),
          ],

          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(999)),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _showPortfolio = true),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: _showPortfolio ? cs.primary : Colors.transparent, borderRadius: BorderRadius.circular(999)),
                      child: Text('My Portfolio', style: PiXType.labelMd(_showPortfolio ? cs.onPrimary : cs.onSurfaceVariant)),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _showPortfolio = false),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: !_showPortfolio ? cs.primary : Colors.transparent, borderRadius: BorderRadius.circular(999)),
                      child: Text('Events Attended', style: PiXType.labelMd(!_showPortfolio ? cs.onPrimary : cs.onSurfaceVariant)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_showPortfolio)
            if (s.myPortfolios.isEmpty)
              Text('No portfolio items yet.', style: PiXType.bodySm(cs.onSurfaceVariant))
            else
              for (final item in s.myPortfolios)
                ListTile(
                  tileColor: cs.surfaceContainerLow,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  title: Text(item.title),
                  subtitle: Text('${item.category} · ${item.year}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await s.api.deletePortfolio(item.id);
                      await s.refreshBootstrap();
                    },
                  ),
                )
          else if (attended.isEmpty)
            Text('No completed events yet.', style: PiXType.bodySm(cs.onSurfaceVariant))
          else
            for (final a in attended)
              ListTile(
                tileColor: cs.surfaceContainerLow,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                leading: const Icon(Icons.verified, color: PiXColors.success),
                title: Text(a.eventTitle),
                subtitle: Text('Verified · ${a.completedAt ?? 'Completed'}'),
              ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String val;
  final String lbl;
  const _MiniStat(this.val, this.lbl);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Text(val, style: PiXType.titleLg(cs.onSurface)),
          Text(lbl, style: PiXType.labelSm(cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}
