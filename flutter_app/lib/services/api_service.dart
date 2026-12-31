import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/env.dart';
import '../models/models.dart';

class ApiResult<T> {
  final bool ok;
  final T? data;
  final String? error;
  const ApiResult({required this.ok, this.data, this.error});
}

class PiXApiService {
  String get baseUrl => AppEnv.apiBaseUrl.replaceAll(RegExp(r'/+$'), '');
  bool _supabaseReady = false;
  bool get isSupabaseReady => _supabaseReady;

  Future<void> initSupabaseFromBackend() async {
    if (_supabaseReady) return;
    String url = AppEnv.supabaseUrlOverride;
    String anon = AppEnv.supabaseAnonKeyOverride;

    if (url.isEmpty || anon.isEmpty) {
      final res = await _getJson('/api/auth/config');
      if (res is Map<String, dynamic> && res['configured'] == true) {
        url = (res['supabaseUrl'] ?? '').toString();
        anon = (res['supabaseAnonKey'] ?? '').toString();
      }
    }

    if (url.isNotEmpty && anon.isNotEmpty) {
      try {
        await Supabase.initialize(url: url, publishableKey: anon);
        _supabaseReady = true;
      } catch (_) {
        _supabaseReady = Supabase.instance.isInitialized;
      }
    }
  }

  String? get _accessToken {
    if (!_supabaseReady) return null;
    try {
      return Supabase.instance.client.auth.currentSession?.accessToken;
    } catch (_) {
      return null;
    }
  }

  Future<dynamic> _getJson(String path, {bool auth = false}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (auth && _accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    try {
      final r = await http
          .get(Uri.parse('$baseUrl$path'), headers: headers)
          .timeout(const Duration(seconds: 12));
      if (r.statusCode >= 200 && r.statusCode < 300) {
        return jsonDecode(r.body);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<ApiResult<Map<String, dynamic>>> _sendJson(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (auth && _accessToken != null) 'Authorization': 'Bearer $_accessToken',
    };
    try {
      final uri = Uri.parse('$baseUrl$path');
      late http.Response r;
      if (method == 'POST') {
        r = await http.post(uri, headers: headers, body: body != null ? jsonEncode(body) : null);
      } else if (method == 'DELETE') {
        r = await http.delete(uri, headers: headers);
      } else {
        r = await http.put(uri, headers: headers, body: body != null ? jsonEncode(body) : null);
      }
      final decoded = r.body.isNotEmpty ? jsonDecode(r.body) : <String, dynamic>{};
      final map = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      if (r.statusCode >= 200 && r.statusCode < 300) {
        return ApiResult(ok: true, data: map);
      }
      return ApiResult(
        ok: false,
        error: (map['error'] ?? map['message'] ?? 'Request failed (${r.statusCode})').toString(),
      );
    } catch (e) {
      return ApiResult(ok: false, error: e.toString());
    }
  }

  // ---- Auth ----
  Future<ApiResult<bool>> signInWithGoogle() async {
    if (!_supabaseReady) {
      await initSupabaseFromBackend();
    }
    if (!_supabaseReady) {
      return const ApiResult(ok: false, error: 'Supabase is not configured yet.');
    }
    try {
      final redirectTo = kIsWeb ? Uri.base.origin : 'pixhub://login-callback';
      final launched = await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectTo,
        authScreenLaunchMode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
        queryParams: const {
          'access_type': 'offline',
          'prompt': 'select_account',
        },
      );
      if (!launched) {
        return const ApiResult(ok: false, error: 'Could not launch Google sign-in.');
      }
      return const ApiResult(ok: true, data: true);
    } on AuthException catch (e) {
      return ApiResult(ok: false, error: e.message);
    } catch (e) {
      return ApiResult(ok: false, error: e.toString());
    }
  }

  Future<ApiResult<bool>> signIn(String email, String password) async {
    if (!_supabaseReady) return const ApiResult(ok: false, error: 'Supabase not connected yet.');
    try {
      await Supabase.instance.client.auth.signInWithPassword(email: email, password: password);
      return const ApiResult(ok: true, data: true);
    } on AuthException catch (e) {
      return ApiResult(ok: false, error: e.message);
    } catch (e) {
      return ApiResult(ok: false, error: e.toString());
    }
  }

  Future<ApiResult<bool>> signUp({
    required String fullName,
    required String username,
    required String email,
    required String password,
    required String affiliation,
    required String systemId,
    required String phone,
  }) async {
    final memberType = affiliation.toLowerCase().contains('sharda') ? 'sharda' : 'non_sharda';
    final userType = affiliation == 'Sharda Student'
        ? 'sharda_student'
        : affiliation == 'Sharda Employee'
            ? 'sharda_employee'
            : affiliation == 'Other College'
                ? 'other_college'
                : 'general';

    final res = await _sendJson('POST', '/api/auth/register', body: {
      'email': email,
      'password': password,
      'confirmPassword': password,
      'name': fullName,
      'username': username,
      'phone': phone,
      'member_type': memberType,
      'user_type': userType,
      'system_id': systemId,
    });
    if (res.ok) {
      return signIn(email, password);
    }
    return ApiResult(ok: false, error: res.error ?? 'Account creation failed.');
  }

  Future<ApiResult<bool>> sendEmailOtp(String email) async {
    if (!_supabaseReady) return const ApiResult(ok: false, error: 'Supabase not connected yet.');
    try {
      await Supabase.instance.client.auth.signInWithOtp(email: email);
      return const ApiResult(ok: true, data: true);
    } on AuthException catch (e) {
      return ApiResult(ok: false, error: e.message);
    }
  }

  Future<ApiResult<bool>> verifyEmailOtp(String email, String token) async {
    if (!_supabaseReady) return const ApiResult(ok: false, error: 'Supabase not connected yet.');
    try {
      await Supabase.instance.client.auth.verifyOTP(
        email: email,
        token: token.trim(),
        type: OtpType.email,
      );
      return const ApiResult(ok: true, data: true);
    } on AuthException catch (e) {
      return ApiResult(ok: false, error: e.message);
    }
  }

  Future<ApiResult<bool>> forgotPassword(String email) async {
    final res = await _sendJson('POST', '/api/auth/forgot-password', body: {'email': email});
    if (res.ok) return const ApiResult(ok: true, data: true);
    return ApiResult(ok: false, error: res.error ?? 'Unable to send reset link.');
  }

  Future<void> signOut() async {
    await _sendJson('POST', '/api/auth/logout', auth: true);
    if (_supabaseReady) {
      await Supabase.instance.client.auth.signOut().catchError((_) {});
    }
  }

  // ---- Public Live Endpoints ----
  Future<bool> checkHealth() async {
    final j = await _getJson('/api/health');
    return j is Map && j['status'] == 'healthy';
  }

  Future<ClubStats?> fetchStats() async {
    final j = await _getJson('/api/stats');
    if (j is Map<String, dynamic>) return ClubStats.fromJson(j);
    return null;
  }

  Future<BillboardBanner?> fetchBillboard() async {
    final j = await _getJson('/api/billboard');
    if (j is Map<String, dynamic> && j['active'] is Map<String, dynamic>) {
      final a = j['active'] as Map<String, dynamic>;
      return BillboardBanner(
        id: (a['id'] ?? 'bb').toString(),
        label: (a['label'] ?? 'Featured').toString(),
        title: (a['title'] ?? '').toString(),
        subtitle: (a['subtitle'] ?? '').toString(),
        ctaLabel: (a['ctaLabel'] ?? 'Open').toString(),
        ctaUrl: (a['ctaUrl'] ?? '').toString(),
        imageUrl: a['imageUrl']?.toString(),
        eventId: a['eventId']?.toString(),
      );
    }
    return null;
  }

  Future<List<ClubEvent>> fetchEvents() async {
    final j = await _getJson('/api/events');
    if (j is! List) return [];
    return j.whereType<Map<String, dynamic>>().map((r) {
      final rawSt = (r['computedStatus'] ?? r['status'] ?? 'upcoming').toString().toLowerCase();
      final st = rawSt == 'past' || rawSt == 'completed'
          ? 'past'
          : (rawSt == 'ongoing' || rawSt == 'live')
              ? 'ongoing'
              : 'upcoming';
      final luma = (r['lumaUrl'] ?? r['luma_url'] ?? '').toString();
      final dateTxt = (r['date'] ?? 'TBA').toString();
      final timeTxt = (r['time'] ?? '').toString().replaceAll('&bull;', '·');
      final loc = (r['location'] ?? 'Sharda University').toString();
      return ClubEvent(
        id: r['id'].toString(),
        title: (r['title'] ?? 'PiXelance Event').toString(),
        shortDate: timeTxt.isNotEmpty ? '$dateTxt · $timeTxt' : dateTxt,
        fullDate: dateTxt,
        timeRange: timeTxt.isNotEmpty ? timeTxt : 'Check details',
        venue: loc,
        shortVenue: loc.split(',').first.trim(),
        description: (r['description'] ?? '').toString(),
        imageUrl: (r['image'] ?? '').toString(),
        status: st,
        mode: (r['type'] ?? 'Offline').toString(),
        category: (r['category'] ?? 'Photowalk').toString(),
        goingCount: (r['registeredCount'] ?? 0) as int,
        capacity: (r['maxCapacity'] ?? r['max_capacity'] ?? 50) as int,
        autoConfirm: (r['registrationMode'] ?? r['registration_mode'] ?? 'auto').toString() != 'manual',
        isLuma: luma.isNotEmpty || (r['platform'] ?? '').toString().toLowerCase() == 'luma',
        lumaUrl: luma.isNotEmpty ? luma : null,
      );
    }).toList();
  }

  Future<List<GalleryPortfolio>> fetchPublicPortfolios() async {
    final j = await _getJson('/api/creator-zone/portfolio?limit=48');
    if (j is! Map<String, dynamic> || j['items'] is! List) return [];
    return (j['items'] as List).whereType<Map<String, dynamic>>().map((r) {
      final owner = (r['owner'] is Map<String, dynamic>) ? r['owner'] as Map<String, dynamic> : {};
      return GalleryPortfolio(
        id: r['id'].toString(),
        title: (r['title'] ?? 'Project').toString(),
        category: (r['category'] ?? 'Photography').toString(),
        creatorName: (owner['name'] ?? 'Creator').toString(),
        creatorHandle: (owner['handle'] ?? '@pixelance').toString(),
        imageUrl: (r['cover_image'] ?? r['coverImage'] ?? '').toString(),
        projectUrl: r['project_url']?.toString(),
        description: (r['description'] ?? '').toString(),
        year: DateTime.tryParse((r['created_at'] ?? '').toString())?.year ?? 2026,
      );
    }).toList();
  }

  Future<({String handle, String url, List<CommunityClick> clicks})> fetchGalleryAndInstagram() async {
    final clicks = <CommunityClick>[];
    final hl = await _getJson('/api/highlights?limit=48');
    if (hl is List) {
      for (final r in hl.whereType<Map<String, dynamic>>()) {
        clicks.add(CommunityClick(
          id: r['id'].toString(),
          title: (r['title'] ?? 'Highlight').toString(),
          handle: (r['subtitle'] ?? '@pixelance_sharda').toString(),
          category: (r['category'] ?? 'Gallery').toString(),
          imageUrl: (r['url'] ?? '').toString(),
          permalink: (r['url'] ?? '').toString(),
          postedLabel: (r['date'] ?? 'Recent').toString(),
        ));
      }
    }

    String handle = '@pixelance_sharda';
    String url = 'https://www.instagram.com/pixelance_sharda';
    final ig = await _getJson('/api/instagram');
    if (ig is Map<String, dynamic>) {
      final p = ig['profile'];
      if (p is Map<String, dynamic>) {
        handle = (p['handle'] ?? handle).toString();
        url = (p['profileUrl'] ?? url).toString();
      }
      final posts = ig['posts'];
      if (posts is List) {
        for (final post in posts.whereType<Map<String, dynamic>>().take(8)) {
          final img = (post['thumbnailUrl'] ?? post['mediaUrl'] ?? '').toString();
          if (img.isEmpty) continue;
          final cap = (post['caption'] ?? 'PiXelance Frame').toString().split('\n').first;
          clicks.add(CommunityClick(
            id: 'ig-${post['id']}',
            title: cap.length > 36 ? '${cap.substring(0, 36)}…' : cap,
            handle: handle,
            category: post['mediaType'] == 'VIDEO' ? 'Reel' : 'Instagram',
            imageUrl: img,
            permalink: post['permalink']?.toString(),
            postedLabel: (post['timestamp'] ?? '').toString().split('T').first,
          ));
        }
      }
    }
    return (handle: handle, url: url, clicks: clicks);
  }

  Future<List<CreatorMember>> fetchCreators() async {
    final j = await _getJson('/api/creator-zone?limit=60');
    if (j is! Map<String, dynamic> || j['members'] is! List) return [];
    return (j['members'] as List).whereType<Map<String, dynamic>>().map((m) {
      final interests = m['interests'] is List
          ? (m['interests'] as List).map((e) => e.toString()).toList()
          : <String>[];
      return CreatorMember(
        id: (m['id'] ?? '').toString(),
        name: (m['name'] ?? 'Member').toString(),
        handle: (m['handle'] ?? '@member').toString(),
        role: (m['userTypeLabel'] ?? m['designation'] ?? 'Member').toString(),
        bio: (m['bio'] ?? 'PiXelance Photography & Videography Club member.').toString(),
        specialty: (m['designation'] ?? (interests.isNotEmpty ? interests.first : (m['userTypeLabel'] ?? 'Creator'))).toString(),
        tags: interests.isNotEmpty ? interests.take(3).toList() : [(m['userTypeLabel'] ?? 'Member').toString()],
        avatarUrl: (m['avatar'] ?? '').toString(),
        isVerified: m['isVerified'] == true,
        isCreator: m['isVerified'] == true || interests.isNotEmpty || (m['bio'] ?? '').toString().isNotEmpty,
      );
    }).toList();
  }

  Future<List<TeamMemberItem>> fetchTeamDirectory() async {
    final results = await Future.wait([
      _getJson('/api/coordinator-founders'),
      _getJson('/api/team'),
      _getJson('/api/former-presidents'),
    ]);
    final out = <TeamMemberItem>[];

    if (results[0] is List) {
      for (final f in (results[0] as List).whereType<Map<String, dynamic>>()) {
        out.add(TeamMemberItem(
          id: 'cf-${f['id']}',
          group: 'mentor',
          name: (f['name'] ?? '').toString(),
          title: (f['designation'] ?? f['role'] ?? 'Coordinator / Founder').toString(),
          bio: f['bio']?.toString(),
          imageUrl: (f['image'] ?? '').toString(),
        ));
      }
    }
    if (results[1] is List) {
      for (final t in (results[1] as List).whereType<Map<String, dynamic>>()) {
        out.add(TeamMemberItem(
          id: 'tm-${t['id']}',
          group: 'current',
          name: (t['name'] ?? '').toString(),
          title: (t['role'] ?? t['category'] ?? 'Core Team').toString(),
          dept: t['dept']?.toString(),
          year: t['year']?.toString(),
          imageUrl: (t['image'] ?? '').toString(),
        ));
      }
    }
    if (results[2] is List) {
      for (final fp in (results[2] as List).whereType<Map<String, dynamic>>()) {
        out.add(TeamMemberItem(
          id: 'fp-${fp['id']}',
          group: 'former',
          name: (fp['name'] ?? '').toString(),
          title: (fp['designation'] ?? fp['role'] ?? 'President').toString(),
          period: (fp['tenureYear'] ?? fp['tenure'] ?? '').toString(),
          imageUrl: (fp['image'] ?? '').toString(),
        ));
      }
    }
    return out;
  }

  // ---- Authenticated ----
  Future<({UserProfile? profile, List<EventPass> passes, List<GalleryPortfolio> portfolio})?> fetchBootstrap() async {
    final j = await _getJson('/api/profile/bootstrap', auth: true);
    if (j is! Map<String, dynamic> || j['authenticated'] != true) return null;

    final s = (j['session'] as Map<String, dynamic>?) ?? {};
    final p = (s['profile'] as Map<String, dynamic>?) ?? {};
    final uid = (s['userId'] ?? p['user_id'] ?? '').toString();
    final handle = (p['handle'] ?? p['username'] ?? 'member').toString().replaceFirst(RegExp(r'^@'), '');

    final profile = UserProfile(
      id: uid,
      fullName: (p['name'] ?? s['name'] ?? 'PiXelance Member').toString(),
      username: handle,
      email: (s['email'] ?? p['email'] ?? '').toString(),
      phone: (p['phone'] ?? '').toString(),
      affiliation: (p['userTypeLabel'] ?? 'Sharda University').toString(),
      program: [p['course'], p['school']].where((e) => e != null && e.toString().isNotEmpty).join(' · '),
      bio: (p['bio'] ?? '').toString(),
      instagram: (p['instagram'] ?? '').toString(),
      linkedin: (p['linkedin'] ?? '').toString(),
      github: (p['github'] ?? '').toString(),
      pinterest: (p['pinterest'] ?? '').toString(),
      website: (p['portfolio_url'] ?? '').toString(),
      role: (s['roleLabel'] ?? 'Member').toString(),
      roleKey: (s['roleKey'] ?? 'member').toString(),
      isAdmin: s['isAdmin'] == true,
      isOwner: s['isOwner'] == true,
      verified: p['is_verified'] == true || p['isVerified'] == true,
      publicDirectory: (p['profile_visibility'] ?? 'public').toString().toLowerCase() != 'private',
      showAcademicDetails: p['show_academic_details'] == true,
      showGender: p['show_gender'] == true,
      avatarUrl: (p['avatar'] ?? '').toString(),
      sinceYear: DateTime.tryParse((p['created_at'] ?? '').toString())?.year ?? 2026,
    );

    final passes = <EventPass>[];
    final passesMap = j['passes'];
    if (passesMap is Map<String, dynamic>) {
      for (final bucket in ['upcoming', 'ongoing', 'past', 'inactive']) {
        final list = passesMap[bucket];
        if (list is List) {
          for (final c in list.whereType<Map<String, dynamic>>()) {
            final st = (c['registrationStatus'] ?? 'confirmed').toString().toLowerCase();
            passes.add(EventPass(
              registrationId: (c['registrationId'] ?? '').toString(),
              eventId: (c['eventId'] ?? '').toString(),
              eventTitle: (c['eventTitle'] ?? 'Event').toString(),
              dateLabel: '${c['eventDate'] ?? ''} · ${c['eventTime'] ?? ''}'.trim(),
              venue: (c['venue'] ?? 'Sharda University').toString(),
              state: st == 'attended' ? 'checkedin' : st,
              passCode: (c['passCode'] ?? '').toString(),
              qrToken: c['qrToken']?.toString(),
              verificationToken: c['verificationToken']?.toString(),
              waitlistPosition: c['waitlistPosition'] as int?,
              checkedInAt: c['checkedInAt']?.toString(),
              completedAt: c['completedAt']?.toString(),
              canCancel: c['canCancel'] == true,
              canFeedback: c['canFeedback'] == true,
              feedbackSubmitted: c['feedbackSubmitted'] == true,
            ));
          }
        }
      }
    }

    final portfolio = <GalleryPortfolio>[];
    if (j['portfolio'] is List) {
      for (final item in (j['portfolio'] as List).whereType<Map<String, dynamic>>()) {
        portfolio.add(GalleryPortfolio(
          id: item['id'].toString(),
          title: (item['title'] ?? 'Untitled').toString(),
          category: (item['category'] ?? 'Photography').toString(),
          creatorName: profile.fullName,
          creatorHandle: '@${profile.username}',
          imageUrl: (item['cover_image'] ?? item['coverImage'] ?? '').toString(),
          projectUrl: item['project_url']?.toString(),
          description: (item['description'] ?? '').toString(),
          year: DateTime.tryParse((item['created_at'] ?? '').toString())?.year ?? 2026,
          isUserOwned: true,
        ));
      }
    }

    return (profile: profile, passes: passes, portfolio: portfolio);
  }

  Future<ApiResult<Map<String, dynamic>>> syncProfile(UserProfile p) =>
      _sendJson('POST', '/api/auth/sync-profile', auth: true, body: {
        'name': p.fullName,
        'username': p.username,
        'phone': p.phone,
        'bio': p.bio,
        'instagram': p.instagram,
        'linkedin': p.linkedin,
        'github': p.github,
        'pinterest': p.pinterest,
        'portfolio_url': p.website,
        'profile_visibility': p.publicDirectory ? 'public' : 'private',
        'show_academic_details': p.showAcademicDetails,
        'show_gender': p.showGender,
      });

  Future<ApiResult<Map<String, dynamic>>> registerEvent(
    String eventId, {
    required String university,
    required String cameraGear,
  }) =>
      _sendJson('POST', '/api/events/$eventId/register', auth: true, body: {
        'university': university,
        'answers': {'primary_gear': cameraGear},
      });

  Future<ApiResult<Map<String, dynamic>>> cancelRsvp(String registrationId) =>
      _sendJson('POST', '/api/rsvps/$registrationId/cancel', auth: true);

  Future<ApiResult<Map<String, dynamic>>> verifyCompletion(String verificationToken, String otp) =>
      _sendJson('POST', '/api/events/verify-completion', auth: true, body: {
        'verificationToken': verificationToken,
        'otp': otp.trim(),
      });

  Future<ApiResult<Map<String, dynamic>>> submitFeedback(
    String eventId,
    int eventRating,
    int expRating,
    int orgRating,
    bool anonymous, {
    String comments = '',
  }) =>
      _sendJson('POST', '/api/events/$eventId/feedback', auth: true, body: {
        'eventRating': eventRating,
        'experienceRating': expRating,
        'organizationRating': orgRating,
        'isAnonymous': anonymous,
        'comments': comments.trim(),
      });

  Future<ApiResult<Map<String, dynamic>>> createPortfolio(String title, String category, String description) =>
      _sendJson('POST', '/api/portfolio', auth: true, body: {
        'title': title,
        'category': category,
        'description': description,
      });

  Future<ApiResult<Map<String, dynamic>>> deletePortfolio(String id) =>
      _sendJson('DELETE', '/api/portfolio/$id', auth: true);

  Future<ApiResult<Map<String, dynamic>>> contactCreator({
    required String handle,
    required String subject,
    required String message,
  }) =>
      _sendJson('POST', '/api/profile/contact', auth: true, body: {
        'recipientHandle': handle,
        'subject': subject,
        'message': message,
      });

  Future<ApiResult<Map<String, dynamic>>> scanCheckIn(String eventId, String passCode) =>
      _sendJson('POST', '/api/checkin/scan', auth: true, body: {
        'eventId': eventId,
        'passCode': passCode.trim(),
        'method': 'manual',
      });

  Future<String?> refreshEventOtp(String eventId) async {
    final res = await _sendJson('POST', '/api/events/$eventId/completion/otp', auth: true, body: {
      'intervalSeconds': 10,
    });
    if (res.ok && res.data != null) {
      return (res.data!['otp'] ?? res.data!['currentOtp'])?.toString();
    }
    return null;
  }

  Future<List<MemberInquiry>> fetchInquiries() async {
    final j = await _getJson('/api/inquiries', auth: true);
    if (j is! List) return [];
    return j.whereType<Map<String, dynamic>>().map((r) => MemberInquiry(
          id: r['id'].toString(),
          senderName: (r['user_name'] ?? r['name'] ?? 'Member').toString(),
          subject: (r['event_name'] ?? r['subject'] ?? 'Inquiry').toString(),
          message: (r['details'] ?? r['message'] ?? '').toString(),
          status: (r['status'] ?? 'open').toString().toLowerCase() == 'resolved' ? 'resolved' : 'open',
          createdAt: (r['created_at'] ?? '').toString().split('T').first,
        )).toList();
  }

  // ---- High-Priority Shared Backend Methods ----

  Future<({bool available, String message})> checkUsername(String raw) async {
    final clean = raw.trim().replaceFirst(RegExp(r'^@'), '');
    if (clean.length < 3) {
      return (available: false, message: 'At least 3 characters');
    }
    final j = await _getJson('/api/username/check?username=${Uri.encodeComponent(clean)}');
    if (j is Map<String, dynamic>) {
      final avail = j['available'] == true;
      return (available: avail, message: (j['message'] ?? (avail ? 'Available' : 'Already taken')).toString());
    }
    return (available: true, message: '3–20 chars');
  }

  Future<EmailClassification?> classifyEmail(String email) async {
    final res = await _sendJson('POST', '/api/auth/classify-email', body: {
      'email': email.trim(),
      'checkExists': true,
    });
    if (!res.ok || res.data == null) return null;
    final d = res.data!;
    return EmailClassification(
      userType: (d['userType'] ?? 'general').toString(),
      systemId: (d['systemId'] ?? '').toString(),
      systemIdReadonly: d['systemIdReadonly'] == true,
      exists: d['exists'] == true,
      existsMessage: (d['existsMessage'] ?? '').toString(),
    );
  }

  Future<ApiResult<Map<String, dynamic>>> resendVerificationEmail(String email) =>
      _sendJson('POST', '/api/auth/resend-verification', body: {'email': email.trim()});

  Future<({bool verified, String status})> fetchVerificationStatus() async {
    final j = await _getJson('/api/profile/verification-status', auth: true);
    if (j is Map<String, dynamic>) {
      return (
        verified: j['verified'] == true,
        status: (j['requestStatus'] ?? 'none').toString(),
      );
    }
    return (verified: false, status: 'none');
  }

  Future<ApiResult<Map<String, dynamic>>> requestVerification(String note) =>
      _sendJson('POST', '/api/profile/request-verification', auth: true, body: {'note': note.trim()});

  Future<ApiResult<Map<String, dynamic>>> uploadAvatarBytes({
    required List<int> bytes,
    required String filename,
    String contentType = 'image/jpeg',
  }) =>
      _sendJson('POST', '/api/profile/avatar', auth: true, body: {
        'dataUrl': 'data:$contentType;base64,${base64Encode(bytes)}',
        'filename': filename,
        'contentType': contentType,
      });

  Future<ApiResult<Map<String, dynamic>>> deleteAvatar() =>
      _sendJson('DELETE', '/api/profile/avatar', auth: true);

  Future<ApiResult<Map<String, dynamic>>> uploadPortfolioCoverBytes({
    required List<int> bytes,
    required String filename,
    String contentType = 'image/jpeg',
  }) =>
      _sendJson('POST', '/api/portfolio/upload', auth: true, body: {
        'dataUrl': 'data:$contentType;base64,${base64Encode(bytes)}',
        'filename': filename,
        'contentType': contentType,
        'kind': 'image',
      });

  Future<ApiResult<Map<String, dynamic>>> createPortfolioFull({
    required String title,
    required String category,
    required String description,
    String? projectUrl,
    String? coverImage,
  }) =>
      _sendJson('POST', '/api/portfolio', auth: true, body: {
        'title': title,
        'category': category,
        'description': description,
        if (projectUrl != null && projectUrl.isNotEmpty) 'project_url': projectUrl,
        if (coverImage != null && coverImage.isNotEmpty) 'cover_image': coverImage,
      });

  Future<({CreatorMember? member, List<GalleryPortfolio> portfolio})> fetchCreatorDetail(String handle) async {
    final j = await _getJson('/api/creator-zone/${Uri.encodeComponent(handle)}');
    if (j is! Map<String, dynamic>) return (member: null, portfolio: <GalleryPortfolio>[]);
    CreatorMember? member;
    final m = j['member'];
    if (m is Map<String, dynamic>) {
      final interests = m['interests'] is List
          ? (m['interests'] as List).map((e) => e.toString()).toList()
          : <String>[];
      member = CreatorMember(
        id: (m['id'] ?? '').toString(),
        name: (m['name'] ?? 'Member').toString(),
        handle: (m['handle'] ?? handle).toString(),
        role: (m['userTypeLabel'] ?? m['designation'] ?? 'Member').toString(),
        bio: (m['bio'] ?? '').toString(),
        specialty: (m['designation'] ?? (interests.isNotEmpty ? interests.first : 'Creator')).toString(),
        tags: interests,
        avatarUrl: (m['avatar'] ?? '').toString(),
        isVerified: m['isVerified'] == true,
        isCreator: true,
      );
    }
    final portfolio = <GalleryPortfolio>[];
    if (j['portfolio'] is List) {
      for (final item in (j['portfolio'] as List).whereType<Map<String, dynamic>>()) {
        portfolio.add(GalleryPortfolio(
          id: item['id'].toString(),
          title: (item['title'] ?? 'Project').toString(),
          category: (item['category'] ?? 'Photography').toString(),
          creatorName: member?.name ?? 'Creator',
          creatorHandle: member?.handle ?? handle,
          imageUrl: (item['cover_image'] ?? item['coverImage'] ?? '').toString(),
          projectUrl: item['project_url']?.toString(),
          description: (item['description'] ?? '').toString(),
          year: DateTime.tryParse((item['created_at'] ?? '').toString())?.year ?? 2026,
        ));
      }
    }
    return (member: member, portfolio: portfolio);
  }

  Future<List<ClubDocument>> fetchDocuments() async {
    final j = await _getJson('/api/documents');
    if (j is! List) return [];
    return j.whereType<Map<String, dynamic>>().map((d) => ClubDocument(
          id: d['id'].toString(),
          title: (d['title'] ?? 'Document').toString(),
          category: (d['category'] ?? 'Notice').toString(),
          content: (d['content'] ?? '').toString(),
          date: (d['date'] ?? '').toString(),
          attachmentUrl: d['attachmentUrl']?.toString(),
          attachmentName: d['attachmentName']?.toString(),
        )).toList();
  }

  Future<List<ClubEvent>> fetchCheckInEvents() async {
    final j = await _getJson('/api/checkin/events', auth: true);
    if (j is! Map<String, dynamic> || j['events'] is! List) return [];
    return (j['events'] as List).whereType<Map<String, dynamic>>().map((r) {
      final loc = (r['location'] ?? 'Sharda University').toString();
      return ClubEvent(
        id: r['id'].toString(),
        title: (r['title'] ?? 'Event').toString(),
        shortDate: (r['date'] ?? 'TBA').toString(),
        fullDate: (r['date'] ?? 'TBA').toString(),
        timeRange: (r['time'] ?? '').toString(),
        venue: loc,
        shortVenue: loc.split(',').first.trim(),
        description: (r['description'] ?? '').toString(),
        imageUrl: (r['image'] ?? '').toString(),
        status: (r['status'] ?? 'upcoming').toString(),
        mode: (r['type'] ?? 'Offline').toString(),
        category: (r['category'] ?? 'Event').toString(),
        goingCount: (r['registeredCount'] ?? 0) as int,
        capacity: (r['maxCapacity'] ?? r['max_capacity'] ?? 50) as int,
      );
    }).toList();
  }

  Future<List<CheckInAttendee>> fetchCheckInAttendees(String eventId, {String search = ''}) async {
    final q = search.trim().isNotEmpty ? '&search=${Uri.encodeComponent(search.trim())}' : '';
    final j = await _getJson('/api/checkin/attendees?eventId=${Uri.encodeComponent(eventId)}$q', auth: true);
    if (j is! Map<String, dynamic> || j['registrations'] is! List) return [];
    return (j['registrations'] as List).whereType<Map<String, dynamic>>().map((r) => CheckInAttendee(
          registrationId: (r['id'] ?? '').toString(),
          name: (r['user_name'] ?? r['name'] ?? 'Attendee').toString(),
          email: (r['user_email'] ?? r['email'] ?? '').toString(),
          passCode: (r['passCode'] ?? r['pass_code'] ?? '').toString(),
          status: (r['status'] ?? 'confirmed').toString(),
          checkedInAt: r['checkedInAt']?.toString(),
        )).toList();
  }

  // ---- Remaining WebApp Parity Methods (Edit Portfolio, Password Check, Admin CRUD) ----

  Future<ApiResult<Map<String, dynamic>>> updatePortfolio({
    required String id,
    required String title,
    required String category,
    required String description,
    String? projectUrl,
    String? coverImage,
  }) =>
      _sendJson('PUT', '/api/portfolio/$id', auth: true, body: {
        'title': title,
        'category': category,
        'description': description,
        'project_url': ?projectUrl,
        if (coverImage != null && coverImage.isNotEmpty) 'cover_image': coverImage,
      });

  Future<bool?> checkPasswordBreached(String password) async {
    final res = await _sendJson('POST', '/api/auth/check-password', auth: true, body: {
      'password': password,
    });
    if (!res.ok || res.data == null) return null;
    return res.data!['breached'] == true;
  }

  Future<ApiResult<Map<String, dynamic>>> setCompletionState(String eventId, bool enabled) =>
      _sendJson('POST', '/api/events/$eventId/completion/state', auth: true, body: {
        'enabled': enabled,
      });

  Future<List<Map<String, dynamic>>> fetchAdminRsvps({String? eventId}) async {
    final q = eventId != null && eventId.isNotEmpty ? '?eventId=${Uri.encodeComponent(eventId)}&limit=100' : '?limit=100';
    final j = await _getJson('/api/admin/rsvps$q', auth: true);
    if (j is Map<String, dynamic> && j['registrations'] is List) {
      return (j['registrations'] as List).whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  Future<ApiResult<Map<String, dynamic>>> promoteRsvp(String registrationId) =>
      _sendJson('POST', '/api/admin/rsvps/$registrationId/promote', auth: true);

  Future<ApiResult<Map<String, dynamic>>> decideVerification(String inquiryId, bool approve) =>
      _sendJson('POST', '/api/admin/verifications/$inquiryId/decision', auth: true, body: {
        'decision': approve ? 'verified' : 'rejected',
      });

  Future<List<Map<String, dynamic>>> fetchActivityLogs({int limit = 30}) async {
    final j = await _getJson('/api/activity-logs?limit=$limit', auth: true);
    if (j is List) return j.whereType<Map<String, dynamic>>().toList();
    return [];
  }

  Future<ApiResult<Map<String, dynamic>>> createHighlightFrame({
    required String title,
    required String category,
    required String subtitle,
    String? url,
  }) =>
      _sendJson('POST', '/api/highlights', auth: true, body: {
        'title': title,
        'category': category,
        'subtitle': subtitle,
        'section': 'community',
        'status': 'Active',
        if (url != null && url.isNotEmpty) 'url': url,
      });
}
