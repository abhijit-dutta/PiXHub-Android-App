import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class PiXAppState extends ChangeNotifier {
  final PiXApiService api = PiXApiService();

  bool ready = false;
  bool loading = false;
  bool backendHealthy = false;
  ThemeMode themeMode = ThemeMode.system;
  SessionMode session = SessionMode.unauthenticated;
  int currentTab = 0;

  UserProfile? profile;
  ClubStats? stats;
  BillboardBanner? billboard;
  String instagramHandle = '@pixelance_sharda';
  String instagramUrl = 'https://www.instagram.com/pixelance_sharda';
  List<ClubEvent> events = [];
  List<EventPass> passes = [];
  List<GalleryPortfolio> portfolios = [];
  List<GalleryPortfolio> myPortfolios = [];
  List<CommunityClick> clicks = [];
  List<CreatorMember> creators = [];
  List<TeamMemberItem> team = [];
  List<ClubDocument> documents = [];
  List<MemberInquiry> inquiries = [];
  String verificationStatus = 'none';
  Set<String> savedEventIds = {};
  Set<String> followedCreatorIds = {};
  Set<String> readNotifIds = {};
  String adminPreviewRole = 'Core Member';
  String? lastOtp;
  StreamSubscription<AuthState>? _authSub;

  bool get isGuest => session == SessionMode.guest;
  bool get isMember => session == SessionMode.member;

  List<AppNotificationItem> get notifications {
    if (isGuest) return [];
    final out = <AppNotificationItem>[];
    if (billboard != null) {
      final id = 'bb-${billboard!.id}';
      out.add(AppNotificationItem(
        id: id,
        category: 'Club',
        tag: billboard!.label,
        timeAgo: 'Live',
        title: billboard!.title,
        body: billboard!.subtitle,
        unread: !readNotifIds.contains(id),
        actionEventId: billboard!.eventId,
      ));
    }
    for (final p in passes) {
      final id = 'pass-${p.registrationId}';
      out.add(AppNotificationItem(
        id: id,
        category: 'Events',
        tag: p.state == 'confirmed' ? 'Registration Confirmed' : p.state.toUpperCase(),
        timeAgo: 'Active',
        title: p.eventTitle,
        body: p.passCode.isNotEmpty
            ? 'Pass code ${p.passCode} · Present QR at check-in desk.'
            : 'Tap to view registration details.',
        unread: !readNotifIds.contains(id),
        actionEventId: p.eventId,
        openPass: p.passCode.isNotEmpty,
      ));
    }
    if (profile?.verified == true) {
      const id = 'acct-verified';
      out.add(AppNotificationItem(
        id: id,
        category: 'Account',
        tag: 'Account',
        timeAgo: 'Verified',
        title: 'PiXelance Account Verified',
        body: 'Synced with pixelancesharda.in.',
        unread: !readNotifIds.contains(id),
      ));
    }
    return out;
  }

  int get unreadCount => notifications.where((n) => n.unread).length;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString('pixhub-theme') ?? 'system';
    themeMode = savedTheme == 'dark'
        ? ThemeMode.dark
        : savedTheme == 'light'
            ? ThemeMode.light
            : ThemeMode.system;

    savedEventIds = (prefs.getStringList('pixhub-saved-events') ?? []).toSet();
    followedCreatorIds = (prefs.getStringList('pixhub-followed') ?? []).toSet();
    readNotifIds = (prefs.getStringList('pixhub-read-notifs') ?? []).toSet();

    await api.initSupabaseFromBackend();
    if (api.isSupabaseReady) {
      _authSub?.cancel();
      _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
        if (data.event == AuthChangeEvent.signedIn && data.session != null) {
          refreshBootstrap();
        }
      });
    }
    await refreshPublicData();

    if (api.isSupabaseReady && Supabase.instance.client.auth.currentSession != null) {
      await refreshBootstrap();
    } else if (prefs.getString('pixhub-session') == 'guest') {
      session = SessionMode.guest;
    }

    ready = true;
    notifyListeners();
  }

  Future<void> refreshPublicData() async {
    loading = true;
    notifyListeners();
    final results = await Future.wait([
      api.checkHealth(),
      api.fetchStats(),
      api.fetchBillboard(),
      api.fetchEvents(),
      api.fetchPublicPortfolios(),
      api.fetchGalleryAndInstagram(),
      api.fetchCreators(),
      api.fetchTeamDirectory(),
      api.fetchDocuments(),
    ]);
    backendHealthy = results[0] as bool;
    stats = results[1] as ClubStats?;
    billboard = results[2] as BillboardBanner?;
    events = results[3] as List<ClubEvent>;
    portfolios = results[4] as List<GalleryPortfolio>;
    final gal = results[5] as ({String handle, String url, List<CommunityClick> clicks});
    instagramHandle = gal.handle;
    instagramUrl = gal.url;
    clicks = gal.clicks;
    creators = results[6] as List<CreatorMember>;
    team = results[7] as List<TeamMemberItem>;
    documents = results[8] as List<ClubDocument>;
    loading = false;
    notifyListeners();
  }

  Future<void> refreshBootstrap() async {
    final boot = await api.fetchBootstrap();
    if (boot == null || boot.profile == null) return;
    profile = boot.profile;
    passes = boot.passes;
    myPortfolios = boot.portfolio;
    adminPreviewRole = boot.profile!.role;
    session = SessionMode.member;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pixhub-session', 'member');
    if (boot.profile!.isAdmin || boot.profile!.isOwner) {
      inquiries = await api.fetchInquiries();
    }
    final ver = await api.fetchVerificationStatus();
    verificationStatus = ver.verified ? 'verified' : ver.status;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'pixhub-theme',
      mode == ThemeMode.dark ? 'dark' : mode == ThemeMode.light ? 'light' : 'system',
    );
  }

  void setTab(int idx) {
    currentTab = idx;
    notifyListeners();
  }

  Future<void> enterAsGuest() async {
    session = SessionMode.guest;
    currentTab = 0;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pixhub-session', 'guest');
  }

  Future<void> logout() async {
    await api.signOut();
    profile = null;
    passes = [];
    myPortfolios = [];
    inquiries = [];
    session = SessionMode.unauthenticated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pixhub-session', 'unauthenticated');
    notifyListeners();
  }

  Future<void> toggleSaveEvent(String eventId) async {
    if (savedEventIds.contains(eventId)) {
      savedEventIds.remove(eventId);
    } else {
      savedEventIds.add(eventId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('pixhub-saved-events', savedEventIds.toList());
  }

  Future<void> toggleFollowCreator(String id) async {
    if (followedCreatorIds.contains(id)) {
      followedCreatorIds.remove(id);
    } else {
      followedCreatorIds.add(id);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('pixhub-followed', followedCreatorIds.toList());
  }

  Future<void> markNotifRead(String id) async {
    readNotifIds.add(id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('pixhub-read-notifs', readNotifIds.toList());
  }

  Future<void> markAllRead() async {
    for (final n in notifications) {
      readNotifIds.add(n.id);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('pixhub-read-notifs', readNotifIds.toList());
  }

  EventPass? passForEvent(String eventId) {
    for (final p in passes) {
      if (p.eventId == eventId) return p;
    }
    return null;
  }

  void setAdminPreviewRole(String role) {
    adminPreviewRole = role;
    notifyListeners();
  }

  Future<String?> refreshOtp(String eventId) async {
    final otp = await api.refreshEventOtp(eventId);
    if (otp != null) {
      lastOtp = otp;
      notifyListeners();
    }
    return otp;
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
