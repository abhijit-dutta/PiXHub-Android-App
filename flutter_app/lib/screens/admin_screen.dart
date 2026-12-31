import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/models.dart';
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
  List<ClubEvent> _staffEvents = [];
  List<CheckInAttendee> _attendees = [];
  String? _selectedEventId;
  String? _checkInStatus;
  bool _ok = false;
  int _otpCountdown = 60;
  Timer? _otpTimer;

  static const _modules = [
    ('rsvps', 'Events & Registrations', 'Manage RSVPs, approvals & promotions', Icons.calendar_month, 'Full'),
    ('gallery', 'Gallery & Documents', 'Curate highlights & club guidelines', Icons.photo_library, 'Full'),
    ('inquiries', 'Inquiries & Verifications', 'Member messages & blue-tick requests', Icons.inbox, 'Full'),
    ('activity', 'Activity History', 'Recent audit logs from live backend', Icons.history, 'Full'),
    ('roles', 'User Roles & Permissions', 'Owner, Developer, Executive policies', Icons.security, 'Restricted'),
  ];

  @override
  void initState() {
    super.initState();
    _loadStaffEvents();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _otpCountdown = _otpCountdown > 1 ? _otpCountdown - 1 : 60);
    });
  }

  Future<void> _loadStaffEvents() async {
    final evs = await widget.appState.api.fetchCheckInEvents();
    if (!mounted) return;
    setState(() {
      _staffEvents = evs.isNotEmpty ? evs : widget.appState.events;
      if (_staffEvents.isNotEmpty && _selectedEventId == null) {
        _selectedEventId = _staffEvents.first.id;
        _loadAttendees(_selectedEventId!);
      }
    });
  }

  Future<void> _loadAttendees(String eventId) async {
    final rows = await widget.appState.api.fetchCheckInAttendees(eventId);
    if (!mounted) return;
    setState(() => _attendees = rows);
  }

  Future<void> _performScan(String eventId, String code) async {
    final res = await widget.appState.api.scanCheckIn(eventId, code);
    if (!mounted) return;
    setState(() {
      _ok = res.ok;
      _checkInStatus = res.ok ? 'Checked in: $code' : (res.error ?? 'Invalid pass code');
    });
    if (res.ok) await _loadAttendees(eventId);
  }

  void _openQrCamera(String eventId) {
    bool handled = false;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          appBar: AppBar(title: const Text('Scanning camera feed…')),
          body: MobileScanner(
            onDetect: (capture) {
              if (handled) return;
              final raw = capture.barcodes.firstOrNull?.rawValue;
              if (raw == null || raw.isEmpty) return;
              handled = true;
              Navigator.pop(ctx);
              _passCtrl.text = raw;
              _performScan(eventId, raw);
            },
          ),
        ),
      ),
    );
  }

  void _openModuleSubView(String id, String title) {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(backgroundColor: cs.surface, title: Text(title, style: PiXType.titleLg(cs.onSurface))),
          body: switch (id) {
            'inquiries' => ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: s.inquiries.length,
                itemBuilder: (ctx, i) {
                  final inq = s.inquiries[i];
                  final isVer = inq.subject.toLowerCase().contains('verification');
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(inq.subject, style: PiXType.titleMd(cs.onSurface))),
                              Text(inq.status.toUpperCase(), style: PiXType.monoSm(inq.status == 'open' ? PiXColors.warning : PiXColors.success)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('${inq.senderName} · ${inq.createdAt}', style: PiXType.bodySm(cs.onSurfaceVariant)),
                          const SizedBox(height: 6),
                          Text(inq.message, style: PiXType.bodyMd(cs.onSurface)),
                          if (isVer && inq.status == 'open') ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary, shape: const StadiumBorder()),
                                    onPressed: () async {
                                      await s.api.decideVerification(inq.id, true);
                                      await s.refreshBootstrap();
                                    },
                                    child: const Text('Approve'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                                    onPressed: () async {
                                      await s.api.decideVerification(inq.id, false);
                                      await s.refreshBootstrap();
                                    },
                                    child: const Text('Reject'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            'rsvps' => FutureBuilder<List<Map<String, dynamic>>>(
                future: s.api.fetchAdminRsvps(eventId: _selectedEventId),
                builder: (_, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final rows = snap.data ?? const [];
                  if (rows.isEmpty) {
                    return Center(child: Text('No RSVPs recorded yet.', style: PiXType.bodyMd(cs.onSurfaceVariant)));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: rows.length,
                    itemBuilder: (_, i) {
                      final r = rows[i];
                      final st = (r['status'] ?? 'confirmed').toString();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          tileColor: cs.surfaceContainerLow,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          title: Text((r['user_name'] ?? r['name'] ?? 'Attendee').toString()),
                          subtitle: Text('${r['user_email'] ?? ''} · $st'),
                          trailing: st == 'waitlisted'
                              ? TextButton(
                                  onPressed: () async {
                                    await s.api.promoteRsvp(r['id'].toString());
                                    if (mounted) setState(() {});
                                  },
                                  child: const Text('Promote'),
                                )
                              : null,
                        ),
                      );
                    },
                  );
                },
              ),
            'activity' => FutureBuilder<List<Map<String, dynamic>>>(
                future: s.api.fetchActivityLogs(),
                builder: (_, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final logs = snap.data ?? const [];
                  if (logs.isEmpty) {
                    return Center(child: Text('No activity logs available.', style: PiXType.bodyMd(cs.onSurfaceVariant)));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: logs.length,
                    itemBuilder: (_, i) {
                      final l = logs[i];
                      return ListTile(
                        leading: const Icon(Icons.history),
                        title: Text((l['description'] ?? l['action'] ?? 'Activity').toString()),
                        subtitle: Text('${l['entity'] ?? ''} · ${(l['created_at'] ?? '').toString().split('T').first}'),
                      );
                    },
                  );
                },
              ),
            _ => Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Live data synced with https://www.pixelancesharda.in. Full bulk policy and media curation tools are also available on the web Admin Dashboard.',
                  style: PiXType.bodyMd(cs.onSurfaceVariant),
                ),
              ),
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final cs = Theme.of(context).colorScheme;
    final isAuthorized = s.profile?.isAdmin == true || s.profile?.isOwner == true;

    // Stitch v3 Locked State for standard members
    if (!isAuthorized) {
      return Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(backgroundColor: cs.surface, title: Text('Admin Console', style: PiXType.titleLg(cs.onSurface))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: cs.surfaceContainerHigh,
                  child: Icon(Icons.lock_outline, size: 32, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                Text('Admin Access Required', style: PiXType.headlineMd(cs.onSurface)),
                const SizedBox(height: 8),
                Text(
                  'Standard Member accounts cannot access the Admin Console or Check-In Desk. Contact an Executive if you need volunteer check-in access.',
                  textAlign: TextAlign.center,
                  style: PiXType.bodyMd(cs.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary, minimumSize: const Size(200, 48), shape: const StadiumBorder()),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Return to Profile'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final availableEvents = _staffEvents.isNotEmpty ? _staffEvents : s.events;
    final ev = availableEvents.isNotEmpty
        ? availableEvents.firstWhere((e) => e.id == _selectedEventId, orElse: () => availableEvents.first)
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
              Text('Signed in as ${s.profile?.role ?? 'Admin'}', style: PiXType.bodySm(cs.onSurfaceVariant)),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(999)),
                child: Text(s.profile?.role ?? 'Admin', style: PiXType.labelSm(cs.onPrimary)),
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

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text('Check-In Desk', style: PiXType.titleLg(cs.onSurface)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(999)),
                                  child: Text('VOLUNTEER MODE', style: PiXType.monoSm(cs.onSurfaceVariant).copyWith(fontSize: 9)),
                                ),
                              ],
                            ),
                            Text(
                              ev != null
                                  ? '${_attendees.where((a) => a.checkedInAt != null).length} Checked-In · ${_attendees.length} Loaded'
                                  : 'No active events assigned yet',
                              style: PiXType.monoSm(cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      if (ev != null)
                        FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(minimumSize: const Size(0, 44), shape: const StadiumBorder()),
                          onPressed: () => _openQrCamera(ev.id),
                          icon: const Icon(Icons.qr_code_scanner, size: 18),
                          label: const Text('Scan'),
                        ),
                    ],
                  ),
                  if (availableEvents.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: ev?.id,
                      decoration: const InputDecoration(labelText: 'Select Event', border: OutlineInputBorder()),
                      items: availableEvents
                          .map((e) => DropdownMenuItem(value: e.id, child: Text(e.title, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _selectedEventId = v);
                          _loadAttendees(v);
                        }
                      },
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Manual Pass Code', border: OutlineInputBorder()),
                  ),
                  if (_checkInStatus != null) ...[
                    const SizedBox(height: 8),
                    Text(_checkInStatus!, style: PiXType.bodySm(_ok ? PiXColors.success : cs.error)),
                  ],
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                    onPressed: ev == null ? null : () => _performScan(ev.id, _passCtrl.text),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Confirm Check In'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Completion OTP w/ 60s countdown (exact Stitch v3)
            InkWell(
              onTap: ev == null
                  ? null
                  : () async {
                      await s.refreshOtp(ev.id);
                      setState(() => _otpCountdown = 60);
                    },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: PiXColors.lightPrimaryContainer, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Completion OTP', style: PiXType.labelMd(Colors.white70)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(999)),
                          child: Text('${_otpCountdown}s', style: PiXType.monoSm(Colors.white).copyWith(fontSize: 11)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.lastOtp ?? '— — —',
                      style: PiXType.displayLgMobile(Colors.white).copyWith(letterSpacing: 6),
                    ),
                    const SizedBox(height: 4),
                    Text('Share at wrap-up · Tap to refresh', style: PiXType.bodySm(Colors.white60)),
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
                  leading: CircleAvatar(backgroundColor: cs.surfaceContainer, child: Icon(m.$4, color: cs.onSurface)),
                  title: Text(m.$2, style: PiXType.titleMd(cs.onSurface)),
                  subtitle: Text(
                    m.$1 == 'inquiries' ? '${s.inquiries.where((i) => i.status == 'open').length} open inquiries' : m.$3,
                    style: PiXType.bodySm(cs.onSurfaceVariant),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: m.$5 == 'Full' ? cs.primary : cs.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(m.$5, style: PiXType.labelSm(m.$5 == 'Full' ? cs.onPrimary : cs.onSurfaceVariant)),
                  ),
                  onTap: () => _openModuleSubView(m.$1, m.$2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
