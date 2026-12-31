import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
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
  bool _uploadingAvatar = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickAndUploadAvatar() async {
    final s = widget.appState;
    final img = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 900, imageQuality: 82);
    if (img == null) return;
    setState(() => _uploadingAvatar = true);
    final bytes = await img.readAsBytes();
    final res = await s.api.uploadAvatarBytes(bytes: bytes, filename: img.name);
    if (!mounted) return;
    setState(() => _uploadingAvatar = false);
    if (res.ok) {
      await s.refreshBootstrap();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile photo updated!')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.error ?? 'Upload failed')));
    }
  }

  void _openAddPortfolioSheet() {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    String category = 'Photography';
    XFile? coverFile;
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(sheetCtx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Add Portfolio Project', style: PiXType.headlineMd(cs.onSurface)),
                const SizedBox(height: 12),
                TextField(controller: titleCtrl, maxLength: 140, decoration: const InputDecoration(labelText: 'Project Title', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: const ['Photography', 'Cinematography', 'Documentary', 'Color Grading', 'Direction', 'Design', 'Other']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setSheet(() => category = v ?? 'Photography'),
                ),
                const SizedBox(height: 10),
                TextField(controller: descCtrl, maxLines: 3, maxLength: 800, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'External Project URL (Optional)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                  onPressed: () async {
                    final f = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1400, imageQuality: 85);
                    if (f != null) setSheet(() => coverFile = f);
                  },
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(coverFile != null ? 'Cover selected: ${coverFile!.name}' : 'Choose Cover Photo'),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: PiXColors.accentOf(context),
                    foregroundColor: PiXColors.onAccentOf(context),
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          if (titleCtrl.text.trim().isEmpty) return;
                          setSheet(() => saving = true);
                          String? uploadedCover;
                          if (coverFile != null) {
                            final bytes = await coverFile!.readAsBytes();
                            final up = await s.api.uploadPortfolioCoverBytes(bytes: bytes, filename: coverFile!.name);
                            if (up.ok) uploadedCover = up.data?['url']?.toString();
                          }
                          final res = await s.api.createPortfolioFull(
                            title: titleCtrl.text.trim(),
                            category: category,
                            description: descCtrl.text.trim(),
                            projectUrl: urlCtrl.text.trim(),
                            coverImage: uploadedCover,
                          );
                          await s.refreshBootstrap();
                          await s.refreshPublicData();
                          if (!sheetCtx.mounted) return;
                          final messenger = ScaffoldMessenger.of(sheetCtx);
                          Navigator.pop(sheetCtx);
                          messenger.showSnackBar(
                            SnackBar(content: Text(res.ok ? 'Portfolio project added!' : (res.error ?? 'Failed to add project'))),
                          );
                        },
                  child: Text(saving ? 'Saving…' : 'Publish Project'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openEditProfile() {
    final s = widget.appState;
    final p = s.profile;
    if (p == null) return;
    final nameCtrl = TextEditingController(text: p.fullName);
    final userCtrl = TextEditingController(text: p.username);
    final phoneCtrl = TextEditingController(text: p.phone);
    final bioCtrl = TextEditingController(text: p.bio);
    final igCtrl = TextEditingController(text: p.instagram);
    final liCtrl = TextEditingController(text: p.linkedin);
    final ghCtrl = TextEditingController(text: p.github);
    final pinCtrl = TextEditingController(text: p.pinterest);
    final webCtrl = TextEditingController(text: p.website);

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
                  style: FilledButton.styleFrom(backgroundColor: PiXColors.accentOf(ctx), foregroundColor: PiXColors.onAccentOf(ctx)),
                  onPressed: () async {
                    final next = p.copyWith(
                      fullName: nameCtrl.text.trim(),
                      username: userCtrl.text.trim().replaceFirst(RegExp(r'^@'), ''),
                      phone: phoneCtrl.text.trim(),
                      bio: bioCtrl.text.trim(),
                      instagram: igCtrl.text.trim(),
                      linkedin: liCtrl.text.trim(),
                      github: ghCtrl.text.trim(),
                      pinterest: pinCtrl.text.trim(),
                      website: webCtrl.text.trim(),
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
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46), shape: const StadiumBorder()),
                      onPressed: _pickAndUploadAvatar,
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: const Text('Change Photo'),
                    ),
                  ),
                  if (p.avatarUrl.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46), shape: const StadiumBorder()),
                      onPressed: () async {
                        await s.api.deleteAvatar();
                        await s.refreshBootstrap();
                      },
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Remove'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: userCtrl, decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone (Private)', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: bioCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Bio', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: igCtrl, decoration: const InputDecoration(labelText: 'Instagram Handle', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: liCtrl, decoration: const InputDecoration(labelText: 'LinkedIn URL', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: ghCtrl, decoration: const InputDecoration(labelText: 'GitHub URL', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: pinCtrl, decoration: const InputDecoration(labelText: 'Pinterest URL', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: webCtrl, decoration: const InputDecoration(labelText: 'Portfolio Website', border: OutlineInputBorder())),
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
                  if (p != null) ...[
                    ListTile(
                      tileColor: cs.surfaceContainerLow,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      leading: Icon(
                        Icons.verified,
                        color: s.verificationStatus == 'verified' ? Colors.blue : cs.onSurfaceVariant,
                      ),
                      title: Text(
                        s.verificationStatus == 'verified'
                            ? 'Verified Account (Blue Tick)'
                            : s.verificationStatus == 'pending'
                                ? 'Verification Pending Review'
                                : 'Request Blue Tick Verification',
                      ),
                      subtitle: Text(
                        s.verificationStatus == 'verified'
                            ? 'Your verified badge is live in the directory'
                            : 'Admin reviews club identity verification requests',
                      ),
                      onTap: s.verificationStatus == 'verified' || s.verificationStatus == 'pending'
                          ? null
                          : () async {
                              final res = await s.api.requestVerification('Requested from PiXHub mobile app');
                              if (!ctx.mounted) return;
                              await s.refreshBootstrap();
                              if (!ctx.mounted) return;
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(res.ok ? 'Verification request sent!' : (res.error ?? 'Failed'))),
                              );
                            },
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (p?.isAdmin == true || p?.isOwner == true) ...[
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
                  ],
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
                      style: FilledButton.styleFrom(backgroundColor: PiXColors.accentOf(context), foregroundColor: PiXColors.onAccentOf(context), minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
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
        padding: const EdgeInsets.fromLTRB(PiXSpacing.pageMargin, 20, PiXSpacing.pageMargin, PiXSpacing.bottomNavClearance),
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
                    GestureDetector(
                      onTap: _uploadingAvatar ? null : _pickAndUploadAvatar,
                      child: Stack(
                        children: [
                          ClipOval(
                            child: PiXImage(url: p.avatarUrl, fallbackAsset: 'assets/images/avatar_maya.jpg', width: 80, height: 80),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                              child: Icon(
                                _uploadingAvatar ? Icons.hourglass_top : Icons.photo_camera,
                                size: 15,
                                color: cs.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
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
                                decoration: BoxDecoration(color: PiXColors.accentOf(context), borderRadius: BorderRadius.circular(999)),
                                child: Text(p.role, style: PiXType.labelSm(PiXColors.onAccentOf(context)).copyWith(fontSize: 11)),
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
                  leading: CircleAvatar(backgroundColor: PiXColors.accentOf(context), child: Icon(Icons.qr_code_2, color: PiXColors.onAccentOf(context))),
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
          if (_showPortfolio) ...[
            if (s.myPortfolios.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('No portfolio items yet.', style: PiXType.bodySm(cs.onSurfaceVariant)),
              )
            else
              for (final item in s.myPortfolios)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    tileColor: cs.surfaceContainerLow,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: PiXImage(url: item.imageUrl, fallbackAsset: 'assets/images/highlight_portrait.jpg', width: 48, height: 48),
                    ),
                    title: Text(item.title),
                    subtitle: Text('${item.category} · ${item.year}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        showDialog<void>(
                          context: context,
                          builder: (dCtx) => AlertDialog(
                            title: const Text('Delete Project?'),
                            content: Text('Remove "${item.title}" from your public portfolio? This cannot be undone.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Cancel')),
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: cs.error, foregroundColor: cs.onError),
                                onPressed: () async {
                                  Navigator.pop(dCtx);
                                  await s.api.deletePortfolio(item.id);
                                  await s.refreshBootstrap();
                                },
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
              onPressed: _openAddPortfolioSheet,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Add Portfolio Project'),
            ),
          ]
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
