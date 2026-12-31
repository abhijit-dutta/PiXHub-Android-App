import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/pixhub_theme.dart';
import '../widgets/shared_widgets.dart';

enum _AuthView { welcome, signin, signup, completeProfile, otp, forgot }

class LaunchLoginScreen extends StatefulWidget {
  final PiXAppState appState;
  const LaunchLoginScreen({super.key, required this.appState});

  @override
  State<LaunchLoginScreen> createState() => _LaunchLoginScreenState();
}

class _LaunchLoginScreenState extends State<LaunchLoginScreen> {
  _AuthView _view = _AuthView.welcome;
  bool _loading = false;
  bool _obscure = true;
  String? _feedback;
  bool _isError = false;
  String? _usernameMsg;
  bool _usernameOk = true;
  bool _sysIdLocked = false;

  final _nameCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _sysIdCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _affiliation = 'Sharda Student';

  static const _affiliations = [
    'Sharda Student',
    'Sharda Employee',
    'Other College',
    'General Member',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _userCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _otpCtrl.dispose();
    _sysIdCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _showMsg(String msg, {bool error = true}) {
    setState(() {
      _feedback = msg;
      _isError = error;
    });
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _loading = true;
      _feedback = null;
    });
    final res = await widget.appState.api.signInWithGoogle();
    if (!mounted) return;
    setState(() => _loading = false);
    if (!res.ok) {
      _showMsg(res.error ?? 'Google sign-in failed.');
    }
  }

  Future<void> _handleSignIn() async {
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      _showMsg('Enter both your email and password.');
      return;
    }
    setState(() {
      _loading = true;
      _feedback = null;
    });
    final res = await widget.appState.api.signIn(_emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!res.ok) {
      _showMsg(res.error ?? 'Sign in failed.');
      return;
    }
    await widget.appState.refreshBootstrap();
  }

  Future<void> _handleSendOtp() async {
    if (_emailCtrl.text.trim().isEmpty) {
      _showMsg('Enter your email first to receive an OTP.');
      return;
    }
    setState(() {
      _loading = true;
      _feedback = null;
    });
    final res = await widget.appState.api.sendEmailOtp(_emailCtrl.text.trim());
    if (!mounted) return;
    setState(() => _loading = false);
    if (!res.ok) {
      _showMsg(res.error ?? 'Could not send OTP.');
      return;
    }
    setState(() => _view = _AuthView.otp);
  }

  Future<void> _handleVerifyOtp() async {
    setState(() {
      _loading = true;
      _feedback = null;
    });
    final res = await widget.appState.api.verifyEmailOtp(_emailCtrl.text.trim(), _otpCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!res.ok) {
      _showMsg(res.error ?? 'Invalid 6-digit OTP.');
      return;
    }
    await widget.appState.refreshBootstrap();
  }

  Future<void> _handleForgot() async {
    if (_emailCtrl.text.trim().isEmpty) {
      _showMsg('Enter your PiXelance email address.');
      return;
    }
    setState(() {
      _loading = true;
      _feedback = null;
    });
    final res = await widget.appState.api.forgotPassword(_emailCtrl.text.trim());
    if (!mounted) return;
    setState(() => _loading = false);
    if (!res.ok) {
      _showMsg(res.error ?? 'Could not send reset link.');
      return;
    }
    _showMsg('Reset link sent! Check your inbox to set a new password.', error: false);
  }

  Future<void> _handleCompleteSignup() async {
    setState(() {
      _loading = true;
      _feedback = null;
    });
    final res = await widget.appState.api.signUp(
      fullName: _nameCtrl.text.trim(),
      username: _userCtrl.text.trim().replaceFirst(RegExp(r'^@'), ''),
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
      affiliation: _affiliation,
      systemId: _sysIdCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!res.ok) {
      _showMsg(res.error ?? 'Account creation failed.');
      return;
    }
    await widget.appState.refreshBootstrap();
  }

  void _openLegalSheet(String title, String body) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cs.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: PiXType.titleLg(cs.onSurface)),
            const SizedBox(height: 12),
            Text(body, style: PiXType.bodyMd(cs.onSurfaceVariant)),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hint,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboard,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: PiXType.labelMd(cs.onSurface)),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: cs.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboard,
                  style: PiXType.bodyMd(cs.onSurface),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: hint ?? label,
                    hintStyle: PiXType.bodyMd(cs.onSurfaceVariant.withValues(alpha: 0.7)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              ?suffix,
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final topPad = MediaQuery.of(context).padding.top;
    final botPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            children: [
              // Top Atmospheric Hero (exact Stitch LaunchLogin.html)
              Expanded(
                flex: _view == _AuthView.welcome ? 11 : 4,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: PiXColors.heroBlush),
                    Image.asset(
                      'assets/images/launch_hero_creator.jpg',
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.35, 0.72, 1.0],
                            colors: [Colors.transparent, Color(0xCC2A1F24), PiXColors.heroScrim],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: topPad + 16,
                      right: 20,
                      child: Material(
                        color: PiXColors.heroScrim.withValues(alpha: 0.75),
                        shape: StadiumBorder(
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: InkWell(
                          customBorder: const StadiumBorder(),
                          onTap: widget.appState.enterAsGuest,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: SizedBox(
                              height: 48,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Browse as Guest', style: PiXType.labelSm(Colors.white)),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 32,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'We Capture to Conquer',
                            style: PiXType.displayLgMobile(Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Events, Gallery and Club related features all in one place.',
                            style: PiXType.bodyMd(Colors.white.withValues(alpha: 0.85)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Auth Sheet (-mt-5 rounded-t-3xl exact match)
              Transform.translate(
                offset: const Offset(0, -18),
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * (_view == _AuthView.welcome ? 0.45 : 0.72),
                  ),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 20,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, botPad + 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: cs.outlineVariant.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        if (_view == _AuthView.welcome) ...[
                          // Exact 7:5 side-by-side button row from LaunchLogin.html
                          Row(
                            children: [
                              Expanded(
                                flex: 7,
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: cs.primary,
                                    foregroundColor: cs.onPrimary,
                                    minimumSize: const Size.fromHeight(48),
                                    shape: const StadiumBorder(),
                                  ),
                                  onPressed: () => setState(() {
                                    _feedback = null;
                                    _view = _AuthView.signup;
                                  }),
                                  child: Text('Create new account', style: PiXType.labelLg(cs.onPrimary)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 5,
                                child: FilledButton.tonal(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: cs.surfaceContainer,
                                    foregroundColor: cs.onSurface,
                                    minimumSize: const Size.fromHeight(48),
                                    shape: const StadiumBorder(),
                                  ),
                                  onPressed: () => setState(() {
                                    _feedback = null;
                                    _view = _AuthView.signin;
                                  }),
                                  child: Text('Sign In', style: PiXType.labelMd(cs.onSurface)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(child: Divider(color: cs.outlineVariant.withValues(alpha: 0.6))),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text('OR', style: PiXType.labelSm(cs.onSurfaceVariant)),
                              ),
                              Expanded(child: Divider(color: cs.outlineVariant.withValues(alpha: 0.6))),
                            ],
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: cs.outlineVariant),
                              minimumSize: const Size.fromHeight(48),
                              shape: const StadiumBorder(),
                            ),
                            onPressed: _loading ? null : _handleGoogleSignIn,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const PiXGoogleIcon(size: 20),
                                const SizedBox(width: 10),
                                Text(
                                  _loading ? 'Connecting to Google…' : 'Continue with Google',
                                  style: PiXType.labelLg(cs.onSurface),
                                ),
                              ],
                            ),
                          ),
                          if (_feedback != null) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _isError ? cs.errorContainer : const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _feedback!,
                                textAlign: TextAlign.center,
                                style: PiXType.bodySm(_isError ? cs.onErrorContainer : PiXColors.success),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            'Sign in with your PiXelance club account.',
                            textAlign: TextAlign.center,
                            style: PiXType.bodySm(cs.onSurfaceVariant),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton(
                                onPressed: () => _openLegalSheet(
                                  'Privacy Policy',
                                  'PiXHub keeps your email, phone number, and university ID private. Only your public portfolio, handle, and allowed profile details are shown in the club directory.',
                                ),
                                child: Text('Privacy Policy', style: PiXType.labelSm(cs.onSurfaceVariant)),
                              ),
                              Text('·', style: TextStyle(color: cs.outline)),
                              TextButton(
                                onPressed: () => _openLegalSheet(
                                  'Terms of Service',
                                  'Members agree to credit photographers when sharing Gallery frames, respect studio equipment rules, and use QR passes solely for registered personal attendance.',
                                ),
                                child: Text('Terms of Service', style: PiXType.labelSm(cs.onSurfaceVariant)),
                              ),
                            ],
                          ),
                        ] else ...[
                          Row(
                            children: [
                              IconButton.filledTonal(
                                style: IconButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                  backgroundColor: cs.surfaceContainerLow,
                                ),
                                onPressed: () => setState(() {
                                  _feedback = null;
                                  if (_view == _AuthView.completeProfile) {
                                    _view = _AuthView.signup;
                                  } else if (_view == _AuthView.otp || _view == _AuthView.forgot) {
                                    _view = _AuthView.signin;
                                  } else {
                                    _view = _AuthView.welcome;
                                  }
                                }),
                                icon: Icon(Icons.arrow_back, color: cs.onSurface),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  switch (_view) {
                                    _AuthView.signin => 'Sign in to PiXHub',
                                    _AuthView.signup => 'Create Account',
                                    _AuthView.completeProfile => 'Complete Profile',
                                    _AuthView.otp => 'Verify Email OTP',
                                    _AuthView.forgot => 'Reset Password',
                                    _ => '',
                                  },
                                  style: PiXType.headlineMd(cs.onSurface),
                                ),
                              ),
                              if (_view == _AuthView.completeProfile)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: PiXColors.accentOf(context),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text('STEP 2/2', style: PiXType.monoSm(PiXColors.onAccentOf(context))),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          if (_view == _AuthView.signin || _view == _AuthView.signup)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                children: [
                                  for (final t in [_AuthView.signin, _AuthView.signup])
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => setState(() {
                                          _feedback = null;
                                          _view = t;
                                        }),
                                        child: Container(
                                          height: 44,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: _view == t ? cs.primary : Colors.transparent,
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            t == _AuthView.signin ? 'Sign In' : 'Create Account',
                                            style: PiXType.labelMd(
                                              _view == t ? cs.onPrimary : cs.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                          if (_feedback != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _isError ? cs.errorContainer : const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _feedback!,
                                style: PiXType.bodySm(
                                  _isError ? cs.onErrorContainer : PiXColors.success,
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 12),
                          if (_view == _AuthView.signin) ...[
                            _field(label: 'Email', controller: _emailCtrl, icon: Icons.mail_outline, keyboard: TextInputType.emailAddress),
                            const SizedBox(height: 10),
                            _field(
                              label: 'Password',
                              controller: _passCtrl,
                              icon: Icons.lock_outline,
                              obscure: _obscure,
                              suffix: IconButton(
                                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off, size: 20),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => setState(() {
                                  _feedback = null;
                                  _view = _AuthView.forgot;
                                }),
                                child: Text('Forgot password?', style: PiXType.labelSm(cs.onSurfaceVariant)),
                              ),
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: cs.primary,
                                foregroundColor: cs.onPrimary,
                                minimumSize: const Size.fromHeight(48),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: _loading ? null : _handleSignIn,
                              icon: const Icon(Icons.arrow_forward, size: 18),
                              label: Text(_loading ? 'Signing in...' : 'Sign in with Email'),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: _loading ? null : _handleSendOtp,
                              icon: const Icon(Icons.mark_email_read_outlined, size: 18),
                              label: const Text('Email OTP'),
                            ),
                          ] else if (_view == _AuthView.signup) ...[
                            _field(label: 'Full Name', controller: _nameCtrl, icon: Icons.person_outline),
                            const SizedBox(height: 10),
                            _field(
                              label: _usernameMsg != null ? 'Username · $_usernameMsg' : 'Username (3–20 chars)',
                              controller: _userCtrl,
                              icon: Icons.alternate_email,
                              suffix: IconButton(
                                tooltip: 'Check availability',
                                icon: Icon(
                                  _usernameMsg == null
                                      ? Icons.search
                                      : (_usernameOk ? Icons.check_circle : Icons.error_outline),
                                  size: 20,
                                  color: _usernameMsg == null
                                      ? cs.onSurfaceVariant
                                      : (_usernameOk ? PiXColors.success : cs.error),
                                ),
                                onPressed: () async {
                                  final r = await widget.appState.api.checkUsername(_userCtrl.text);
                                  if (!mounted) return;
                                  setState(() {
                                    _usernameOk = r.available;
                                    _usernameMsg = r.message;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(height: 10),
                            _field(label: 'Email', controller: _emailCtrl, icon: Icons.mail_outline, keyboard: TextInputType.emailAddress),
                            const SizedBox(height: 10),
                            _field(label: 'Password', controller: _passCtrl, icon: Icons.lock_outline, obscure: _obscure),
                            const SizedBox(height: 10),
                            _field(label: 'Confirm Password', controller: _confirmCtrl, icon: Icons.lock_reset, obscure: _obscure),
                            const SizedBox(height: 14),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: cs.primary,
                                foregroundColor: cs.onPrimary,
                                minimumSize: const Size.fromHeight(48),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: () async {
                                if (_nameCtrl.text.trim().isEmpty || _userCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty) {
                                  _showMsg('Please fill in name, username, and email.');
                                  return;
                                }
                                if (_passCtrl.text != _confirmCtrl.text) {
                                  _showMsg('Passwords do not match.');
                                  return;
                                }
                                final uCheck = await widget.appState.api.checkUsername(_userCtrl.text);
                                if (!mounted) return;
                                setState(() {
                                  _usernameOk = uCheck.available;
                                  _usernameMsg = uCheck.message;
                                });
                                if (!uCheck.available) {
                                  _showMsg('Username unavailable: ${uCheck.message}');
                                  return;
                                }
                                final cls = await widget.appState.api.classifyEmail(_emailCtrl.text);
                                if (!mounted) return;
                                if (cls != null) {
                                  if (cls.exists) {
                                    _showMsg(cls.existsMessage.isNotEmpty
                                        ? cls.existsMessage
                                        : 'An account with this email already exists.');
                                    return;
                                  }
                                  if (cls.userType == 'sharda_student') {
                                    _affiliation = 'Sharda Student';
                                  } else if (cls.userType == 'sharda_employee') {
                                    _affiliation = 'Sharda Employee';
                                  }
                                  if (cls.systemId.isNotEmpty) {
                                    _sysIdCtrl.text = cls.systemId;
                                    _sysIdLocked = cls.systemIdReadonly;
                                  }
                                }
                                setState(() {
                                  _feedback = null;
                                  _view = _AuthView.completeProfile;
                                });
                              },
                              child: const Text('Continue'),
                            ),
                          ] else if (_view == _AuthView.completeProfile) ...[
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _affiliations.map((a) {
                                final sel = _affiliation == a;
                                return ChoiceChip(
                                  label: Text(a),
                                  selected: sel,
                                  selectedColor: cs.primary,
                                  labelStyle: PiXType.labelMd(sel ? cs.onPrimary : cs.onSurface),
                                  onSelected: (_) => setState(() => _affiliation = a),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            _field(
                              label: _sysIdLocked ? '10-Digit System ID (Auto-detected)' : '10-Digit System ID',
                              controller: _sysIdCtrl,
                              icon: Icons.badge_outlined,
                              keyboard: TextInputType.number,
                            ),
                            const SizedBox(height: 10),
                            _field(label: 'Phone (+91)', controller: _phoneCtrl, icon: Icons.phone_outlined, keyboard: TextInputType.phone),
                            const SizedBox(height: 14),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: PiXColors.accentOf(context),
                                foregroundColor: PiXColors.onAccentOf(context),
                                minimumSize: const Size.fromHeight(48),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: _loading ? null : _handleCompleteSignup,
                              child: Text(_loading ? 'Creating...' : 'Finish & Enter PiXHub'),
                            ),
                          ] else if (_view == _AuthView.otp) ...[
                            _field(label: '6-Digit OTP Code', controller: _otpCtrl, icon: Icons.pin_outlined, keyboard: TextInputType.number),
                            const SizedBox(height: 14),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: PiXColors.accentOf(context),
                                foregroundColor: PiXColors.onAccentOf(context),
                                minimumSize: const Size.fromHeight(48),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: _loading ? null : _handleVerifyOtp,
                              child: const Text('Verify & Continue'),
                            ),
                          ] else if (_view == _AuthView.forgot) ...[
                            _field(label: 'Email', controller: _emailCtrl, icon: Icons.mail_outline, keyboard: TextInputType.emailAddress),
                            const SizedBox(height: 14),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: cs.primary,
                                foregroundColor: cs.onPrimary,
                                minimumSize: const Size.fromHeight(48),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: _loading ? null : _handleForgot,
                              child: const Text('Send Reset Link'),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: _loading
                                  ? null
                                  : () async {
                                      if (_emailCtrl.text.trim().isEmpty) {
                                        _showMsg('Enter your email first.');
                                        return;
                                      }
                                      final res = await widget.appState.api.resendVerificationEmail(_emailCtrl.text);
                                      if (!mounted) return;
                                      _showMsg(
                                        res.ok
                                            ? 'If unverified, a verification link has been sent to your email.'
                                            : (res.error ?? 'Could not resend verification.'),
                                        error: !res.ok,
                                      );
                                    },
                              child: const Text('Resend verification email'),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
