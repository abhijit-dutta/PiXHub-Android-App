import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/pixhub_theme.dart';
import '../widgets/shared_widgets.dart';

class EventDetailScreen extends StatefulWidget {
  final PiXAppState appState;
  final ClubEvent event;
  final bool openPassImmediately;

  const EventDetailScreen({
    super.key,
    required this.appState,
    required this.event,
    this.openPassImmediately = false,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final _instCtrl = TextEditingController(text: 'Sharda University');
  final _gearCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _commentsCtrl = TextEditingController();
  bool _showPass = false;
  bool _busy = false;
  String? _statusMsg;
  String _expLevel = 'Intermediate';
  bool _agreedSafety = true;
  int _cRating = 5, _eRating = 5, _oRating = 5;
  bool _anon = true;

  @override
  void initState() {
    super.initState();
    _showPass = widget.openPassImmediately;
  }

  @override
  void dispose() {
    _instCtrl.dispose();
    _gearCtrl.dispose();
    _otpCtrl.dispose();
    _commentsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final ev = widget.event;
    final pass = s.passForEvent(ev.id);
    final cs = Theme.of(context).colorScheme;

    if (_showPass && pass != null) {
      final qrData = pass.qrToken ?? pass.passCode;
      return Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          backgroundColor: cs.surface,
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => _showPass = false)),
          title: Text('Event Pass', style: PiXType.titleLg(cs.onSurface)),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(28), border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4))),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: PiXColors.accentOf(context), borderRadius: BorderRadius.circular(999)),
                  child: Text('RSVP Confirmed', style: PiXType.labelMd(PiXColors.onAccentOf(context))),
                ),
                const SizedBox(height: 12),
                Text(ev.title, textAlign: TextAlign.center, style: PiXType.headlineMd(cs.onSurface)),
                const SizedBox(height: 4),
                Text('Attendee: ${s.profile?.fullName ?? 'Member'}', style: PiXType.bodyMd(cs.onSurfaceVariant)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: QrImageView(data: qrData, size: 190),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: pass.passCode));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pass code copied')));
                  },
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(999)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(pass.passCode, style: PiXType.monoSm(cs.onSurface).copyWith(fontSize: 15)),
                        const SizedBox(width: 8),
                        Icon(Icons.content_copy, size: 18, color: cs.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('${ev.shortDate}\n${ev.venue}', textAlign: TextAlign.center, style: PiXType.bodyMd(cs.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: cs.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: PiXColors.lightPrimary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PiXImage(url: ev.imageUrl, fallbackAsset: 'assets/images/event_photowalk.jpg'),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x66000000), Colors.transparent, Color(0xEE18181B)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${ev.goingCount} / ${ev.capacity} GOING', style: PiXType.monoSm(Colors.white.withValues(alpha: 0.9))),
                        Text(ev.title, style: PiXType.headlineLgMobile(Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${ev.fullDate} · ${ev.timeRange}', style: PiXType.titleMd(cs.onSurface)),
                      const SizedBox(height: 6),
                      Text(ev.venue, style: PiXType.bodyMd(cs.onSurfaceVariant)),
                      const SizedBox(height: 12),
                      Text(ev.description, style: PiXType.bodyMd(cs.onSurface)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (s.isGuest)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Sign in to RSVP', style: PiXType.titleLg(cs.onSurface)),
                        const SizedBox(height: 6),
                        Text('Sign in with your PiXelance account to reserve a spot and receive your QR pass.', style: PiXType.bodyMd(cs.onSurfaceVariant)),
                        const SizedBox(height: 14),
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                          onPressed: () {
                            Navigator.pop(context);
                            s.logout();
                          },
                          child: const Text('Sign in to Register'),
                        ),
                      ],
                    ),
                  )
                else if (pass == null && ev.status == 'past')
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Registration Closed', style: PiXType.titleLg(cs.onSurface)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(999)),
                              child: Text('CLOSED', style: PiXType.monoSm(cs.onSurfaceVariant).copyWith(fontSize: 10)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('This session is no longer accepting new RSVPs. Explore upcoming photowalks and studio labs on the Events tab.', style: PiXType.bodyMd(cs.onSurfaceVariant)),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Back to Events'),
                        ),
                      ],
                    ),
                  )
                else if (pass == null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Reserve Your Spot', style: PiXType.titleLg(cs.onSurface)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: PiXColors.accentOf(context), borderRadius: BorderRadius.circular(999)),
                              child: Text(ev.autoConfirm ? 'AUTO-CONFIRM' : 'APPROVAL', style: PiXType.monoSm(PiXColors.onAccentOf(context)).copyWith(fontSize: 10)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(controller: _instCtrl, decoration: const InputDecoration(labelText: 'Institution', border: OutlineInputBorder())),
                        const SizedBox(height: 10),
                        TextField(controller: _gearCtrl, decoration: const InputDecoration(labelText: 'Primary Camera / Gear (Required)', border: OutlineInputBorder())),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: _expLevel,
                          decoration: const InputDecoration(labelText: 'Shooting Experience Level', border: OutlineInputBorder()),
                          items: const ['Beginner', 'Intermediate', 'Advanced']
                              .map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl)))
                              .toList(),
                          onChanged: (v) => setState(() => _expLevel = v ?? 'Intermediate'),
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _agreedSafety,
                          onChanged: (v) => setState(() => _agreedSafety = v ?? false),
                          title: Text('I agree to the PiXelance field safety & attribution guidelines', style: PiXType.bodySm(cs.onSurface)),
                        ),
                        if (_statusMsg != null) ...[
                          const SizedBox(height: 8),
                          Text(_statusMsg!, style: PiXType.bodySm(cs.error)),
                        ],
                        const SizedBox(height: 10),
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                          onPressed: _busy || !_agreedSafety ? null : () async {
                            setState(() => _busy = true);
                            final res = await s.api.registerEvent(
                              ev.id,
                              university: _instCtrl.text.trim(),
                              cameraGear: '${_gearCtrl.text.trim()} ($_expLevel)',
                            );
                            if (!mounted) return;
                            setState(() => _busy = false);
                            if (res.ok) {
                              await s.refreshBootstrap();
                              if (s.passForEvent(ev.id)?.state == 'confirmed') {
                                setState(() => _showPass = true);
                              }
                            } else {
                              setState(() => _statusMsg = res.error);
                            }
                          },
                          child: Text(_busy ? 'Registering...' : 'Confirm RSVP'),
                        ),
                      ],
                    ),
                  )
                else if (pass.state == 'pending')
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.hourglass_top, color: PiXColors.warning),
                            const SizedBox(width: 8),
                            Expanded(child: Text('Pending Approval', style: PiXType.titleLg(cs.onSurface))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(999)),
                              child: Text('IN REVIEW', style: PiXType.monoSm(PiXColors.warning).copyWith(fontSize: 10)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Your registration is awaiting organizer approval. Your QR entry pass will unlock here once approved.', style: PiXType.bodyMd(cs.onSurfaceVariant)),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                          onPressed: () async {
                            await s.api.cancelRsvp(pass.registrationId);
                            await s.refreshBootstrap();
                          },
                          child: const Text('Withdraw Request'),
                        ),
                      ],
                    ),
                  )
                else if (pass.state == 'waitlisted')
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Waitlist Status · #${pass.waitlistPosition ?? 1}', style: PiXType.titleLg(cs.onSurface)),
                        const SizedBox(height: 6),
                        Text('No QR pass is issued while waitlisted. You will be notified automatically if a seat opens up.', style: PiXType.bodyMd(cs.onSurfaceVariant)),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                          onPressed: () async {
                            await s.api.cancelRsvp(pass.registrationId);
                            await s.refreshBootstrap();
                          },
                          child: const Text('Leave Waitlist'),
                        ),
                      ],
                    ),
                  )
                else if (pass.state == 'confirmed') ...[
                  PiXLimePillCta(label: 'Show Pass', icon: Icons.qr_code_2, onPressed: () => setState(() => _showPass = true)),
                  if (pass.canCancel) ...[
                    const SizedBox(height: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                      onPressed: () async {
                        await s.api.cancelRsvp(pass.registrationId);
                        await s.refreshBootstrap();
                      },
                      child: const Text('Cancel Registration'),
                    ),
                  ],
                ] else if (pass.state == 'checkedin')
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Verify Event Completion', style: PiXType.titleLg(cs.onSurface)),
                        const SizedBox(height: 6),
                        Text('Enter the 6-digit rotating event OTP.', style: PiXType.bodySm(cs.onSurfaceVariant)),
                        const SizedBox(height: 10),
                        TextField(controller: _otpCtrl, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: '6-digit OTP', border: OutlineInputBorder())),
                        FilledButton(
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                          onPressed: () async {
                            if (pass.verificationToken == null) return;
                            final res = await s.api.verifyCompletion(pass.verificationToken!, _otpCtrl.text);
                            if (res.ok) await s.refreshBootstrap();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.ok ? 'Completion verified!' : (res.error ?? 'Invalid OTP'))));
                          },
                          child: const Text('Verify Completion'),
                        ),
                      ],
                    ),
                  )
                else if (pass.state == 'completed' && !pass.feedbackSubmitted)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Rate your experience (1–5)', style: PiXType.titleLg(cs.onSurface)),
                        const SizedBox(height: 8),
                        _ratingBar('Event Content', _cRating, (v) => setState(() => _cRating = v)),
                        _ratingBar('Experience', _eRating, (v) => setState(() => _eRating = v)),
                        _ratingBar('Organization', _oRating, (v) => setState(() => _oRating = v)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _commentsCtrl,
                          maxLines: 3,
                          maxLength: 2000,
                          decoration: const InputDecoration(labelText: 'Comments (Optional)', border: OutlineInputBorder()),
                        ),
                        SwitchListTile(value: _anon, onChanged: (v) => setState(() => _anon = v), title: const Text('Submit anonymously')),
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: PiXColors.accentOf(context), foregroundColor: PiXColors.onAccentOf(context), minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                          onPressed: () async {
                            await s.api.submitFeedback(ev.id, _cRating, _eRating, _oRating, _anon, comments: _commentsCtrl.text);
                            await s.refreshBootstrap();
                          },
                          child: const Text('Submit Feedback'),
                        ),
                      ],
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ratingBar(String label, int val, ValueChanged<int> onPick) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            for (var n = 1; n <= 5; n++)
              IconButton(
                onPressed: () => onPick(n),
                icon: Icon(n <= val ? Icons.star : Icons.star_border, color: n <= val ? Colors.amber : null),
              ),
          ],
        ),
      );
}
