import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/pixhub_theme.dart';

class AdminScreen extends StatefulWidget {
  final PiXAppState appState;
  const AdminScreen({super.key, required this.appState});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _passCtrl = TextEditingController();
  String? _selectedEventId;
  String? _checkInStatus;
  bool _ok = false;

  static const _roles = ['Owner', 'Developer', 'Executive', 'Core Member', 'Tester'];
  static const _modules = [
    ('Events & Registrations', 'Create events, manage attendee lists', Icons.calendar_month, 'Full'),
    ('Gallery & Documents', 'Curate galleries, club guidelines', Icons.photo_library, 'Full'),
    ('Inquiries & RSVPs', 'Open member inquiries & messages', Icons.inbox, 'Full'),
    ('Members & Leadership', 'Update designations & leadership', Icons.badge, 'Restricted'),
    ('User Roles & Permissions', 'Owner, Developer, Executive policies', Icons.security, 'Restricted'),
  ];

  @override
  void dispose() {
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;
    final ev = s.events.isNotEmpty
        ? s.events.firstWhere((e) => e.id == _selectedEventId, orElse: () => s.events.first)
        : null;

    return ListenableBuilder(
      listenable: s,
      builder: (_, _) => Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          backgroundColor: cs.surface,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Admin Console', style: PiXType.titleLg(cs.onSurface)),
              Text('Signed in as ${s.profile?.role ?? 'Core Member'}', style: PiXType.bodySm(cs.onSurfaceVariant)),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: PiXColors.accentLime, borderRadius: BorderRadius.circular(999)),
                child: Text(s.adminPreviewRole, style: PiXType.labelSm(PiXColors.onAccentLime)),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Role View (Demo Preview)', style: PiXType.labelMd(cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _roles.map((r) {
                  final sel = s.adminPreviewRole == r;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(r),
                      selected: sel,
                      showCheckmark: false,
                      selectedColor: cs.primary,
                      labelStyle: PiXType.labelMd(sel ? cs.onPrimary : cs.onSurfaceVariant),
                      shape: const StadiumBorder(),
                      onSelected: (_) => s.setAdminPreviewRole(r),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // KPIs
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Members', style: PiXType.labelSm(cs.onSurfaceVariant)),
                        Text('${s.stats?.totalMembers ?? '—'}', style: PiXType.headlineLgMobile(cs.onSurface)),
                        Text('${s.stats?.totalTeam ?? s.team.length} team rows', style: PiXType.monoSm(PiXColors.success)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Open Inquiries', style: PiXType.labelSm(cs.onSurfaceVariant)),
                        Text('${s.inquiries.where((i) => i.status == 'open').length}', style: PiXType.headlineLgMobile(cs.onSurface)),
                        Text('${s.stats?.totalEvents ?? s.events.length} events', style: PiXType.monoSm(cs.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Check-In Desk
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Check-In Desk', style: PiXType.titleLg(cs.onSurface)),
                  const SizedBox(height: 4),
                  Text(
                    ev != null ? '${ev.title} · ${ev.goingCount}/${ev.capacity}' : 'No active events published yet',
                    style: PiXType.monoSm(cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Pass Code (e.g. PIX-2026-084)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_checkInStatus != null) ...[
                    const SizedBox(height: 8),
                    Text(_checkInStatus!, style: PiXType.bodySm(_ok ? PiXColors.success : cs.error)),
                  ],
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: PiXColors.accentLime, foregroundColor: PiXColors.onAccentLime, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                    onPressed: ev == null
                        ? null
                        : () async {
                            final res = await s.api.scanCheckIn(ev.id, _passCtrl.text);
                            setState(() {
                              _ok = res.ok;
                              _checkInStatus = res.ok ? 'Checked in!' : (res.error ?? 'Invalid pass code');
                            });
                          },
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Confirm Check In'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Completion OTP
            InkWell(
              onTap: ev == null ? null : () => s.refreshOtp(ev.id),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: PiXColors.lightPrimaryContainer, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  children: [
                    Text('Completion OTP', style: PiXType.labelMd(Colors.white70)),
                    const SizedBox(height: 4),
                    Text(
                      s.lastOtp ?? '— — —',
                      style: PiXType.displayLgMobile(PiXColors.accentLime).copyWith(letterSpacing: 6),
                    ),
                    const SizedBox(height: 4),
                    Text('Tap to fetch rotating TOTP from backend', style: PiXType.bodySm(Colors.white60)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text('Management Modules', style: PiXType.headlineMd(cs.onSurface)),
            const SizedBox(height: 10),
            for (final m in _modules)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  tileColor: cs.surfaceContainerLow,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  leading: CircleAvatar(backgroundColor: cs.surfaceContainer, child: Icon(m.$3, color: cs.onSurface)),
                  title: Text(m.$1, style: PiXType.titleMd(cs.onSurface)),
                  subtitle: Text(m.$2, style: PiXType.bodySm(cs.onSurfaceVariant)),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: m.$4 == 'Full' ? PiXColors.accentLime : cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(m.$4, style: PiXType.labelSm(m.$4 == 'Full' ? PiXColors.onAccentLime : cs.onSurfaceVariant)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
