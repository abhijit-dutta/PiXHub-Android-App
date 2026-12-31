enum SessionMode { unauthenticated, guest, member }

class ClubStats {
  final int totalMembers;
  final int activeCore;
  final int totalTeam;
  final int totalEvents;
  final int upcomingEvents;
  final int liveEvents;
  final int publicHighlights;

  const ClubStats({
    required this.totalMembers,
    required this.activeCore,
    required this.totalTeam,
    required this.totalEvents,
    required this.upcomingEvents,
    required this.liveEvents,
    required this.publicHighlights,
  });

  factory ClubStats.fromJson(Map<String, dynamic> j) => ClubStats(
        totalMembers: (j['totalMembers'] ?? 0) as int,
        activeCore: (j['activeCore'] ?? 0) as int,
        totalTeam: (j['totalTeam'] ?? 0) as int,
        totalEvents: (j['totalEvents'] ?? 0) as int,
        upcomingEvents: (j['upcomingEvents'] ?? 0) as int,
        liveEvents: (j['liveEvents'] ?? 0) as int,
        publicHighlights: (j['publicHighlights'] ?? 0) as int,
      );
}

class BillboardBanner {
  final String id;
  final String label;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String ctaUrl;
  final String? imageUrl;
  final String? eventId;

  const BillboardBanner({
    required this.id,
    required this.label,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.ctaUrl,
    this.imageUrl,
    this.eventId,
  });
}

class ClubEvent {
  final String id;
  final String title;
  final String shortDate;
  final String fullDate;
  final String timeRange;
  final String venue;
  final String shortVenue;
  final String description;
  final String imageUrl;
  final String status; // upcoming | ongoing | past
  final String mode; // Offline | Online | Hybrid
  final String category;
  final int goingCount;
  final int capacity;
  final bool autoConfirm;
  final bool isLuma;
  final String? lumaUrl;
  final String completionOtp;

  const ClubEvent({
    required this.id,
    required this.title,
    required this.shortDate,
    required this.fullDate,
    required this.timeRange,
    required this.venue,
    required this.shortVenue,
    required this.description,
    required this.imageUrl,
    required this.status,
    required this.mode,
    required this.category,
    required this.goingCount,
    required this.capacity,
    this.autoConfirm = true,
    this.isLuma = false,
    this.lumaUrl,
    this.completionOtp = '------',
  });
}

class EventPass {
  final String registrationId;
  final String eventId;
  final String eventTitle;
  final String dateLabel;
  final String venue;
  final String state; // pending | waitlisted | confirmed | checkedin | completed | cancelled | rejected
  final String passCode;
  final String? qrToken;
  final String? verificationToken;
  final int? waitlistPosition;
  final String? checkedInAt;
  final String? completedAt;
  final bool canCancel;
  final bool canFeedback;
  final bool feedbackSubmitted;

  const EventPass({
    required this.registrationId,
    required this.eventId,
    required this.eventTitle,
    required this.dateLabel,
    required this.venue,
    required this.state,
    required this.passCode,
    this.qrToken,
    this.verificationToken,
    this.waitlistPosition,
    this.checkedInAt,
    this.completedAt,
    this.canCancel = false,
    this.canFeedback = false,
    this.feedbackSubmitted = false,
  });
}

class GalleryPortfolio {
  final String id;
  final String title;
  final String category;
  final String creatorName;
  final String creatorHandle;
  final String imageUrl;
  final String? projectUrl;
  final String description;
  final int year;
  final bool isUserOwned;

  const GalleryPortfolio({
    required this.id,
    required this.title,
    required this.category,
    required this.creatorName,
    required this.creatorHandle,
    required this.imageUrl,
    this.projectUrl,
    required this.description,
    required this.year,
    this.isUserOwned = false,
  });
}

class CommunityClick {
  final String id;
  final String title;
  final String handle;
  final String category;
  final String imageUrl;
  final String? permalink;
  final String postedLabel;

  const CommunityClick({
    required this.id,
    required this.title,
    required this.handle,
    required this.category,
    required this.imageUrl,
    this.permalink,
    required this.postedLabel,
  });
}

class CreatorMember {
  final String id;
  final String name;
  final String handle;
  final String role;
  final String bio;
  final String specialty;
  final List<String> tags;
  final String avatarUrl;
  final bool isVerified;
  final bool isCreator;

  const CreatorMember({
    required this.id,
    required this.name,
    required this.handle,
    required this.role,
    required this.bio,
    required this.specialty,
    required this.tags,
    required this.avatarUrl,
    this.isVerified = false,
    this.isCreator = false,
  });
}

class TeamMemberItem {
  final String id;
  final String group; // mentor | current | former
  final String name;
  final String title;
  final String? dept;
  final String? year;
  final String? period;
  final String? bio;
  final String imageUrl;

  const TeamMemberItem({
    required this.id,
    required this.group,
    required this.name,
    required this.title,
    this.dept,
    this.year,
    this.period,
    this.bio,
    this.imageUrl = '',
  });
}

class UserProfile {
  final String id;
  final String fullName;
  final String username;
  final String email;
  final String phone;
  final String affiliation;
  final String program;
  final String bio;
  final String instagram;
  final String linkedin;
  final String github;
  final String pinterest;
  final String website;
  final String role;
  final String roleKey;
  final bool isAdmin;
  final bool isOwner;
  final bool verified;
  final bool publicDirectory;
  final bool showAcademicDetails;
  final bool showGender;
  final String avatarUrl;
  final int sinceYear;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.phone,
    required this.affiliation,
    required this.program,
    required this.bio,
    required this.instagram,
    this.linkedin = '',
    this.github = '',
    this.pinterest = '',
    this.website = '',
    required this.role,
    required this.roleKey,
    required this.isAdmin,
    required this.isOwner,
    required this.verified,
    required this.publicDirectory,
    required this.showAcademicDetails,
    required this.showGender,
    required this.avatarUrl,
    required this.sinceYear,
  });

  UserProfile copyWith({
    String? fullName,
    String? username,
    String? phone,
    String? bio,
    String? instagram,
    String? linkedin,
    String? github,
    String? pinterest,
    String? website,
    bool? publicDirectory,
    bool? showAcademicDetails,
    bool? showGender,
  }) =>
      UserProfile(
        id: id,
        fullName: fullName ?? this.fullName,
        username: username ?? this.username,
        email: email,
        phone: phone ?? this.phone,
        affiliation: affiliation,
        program: program,
        bio: bio ?? this.bio,
        instagram: instagram ?? this.instagram,
        linkedin: linkedin ?? this.linkedin,
        github: github ?? this.github,
        pinterest: pinterest ?? this.pinterest,
        website: website ?? this.website,
        role: role,
        roleKey: roleKey,
        isAdmin: isAdmin,
        isOwner: isOwner,
        verified: verified,
        publicDirectory: publicDirectory ?? this.publicDirectory,
        showAcademicDetails: showAcademicDetails ?? this.showAcademicDetails,
        showGender: showGender ?? this.showGender,
        avatarUrl: avatarUrl,
        sinceYear: sinceYear,
      );
}

class AppNotificationItem {
  final String id;
  final String category; // Events | Club | Account
  final String tag;
  final String timeAgo;
  final String title;
  final String body;
  final bool unread;
  final String? actionEventId;
  final bool openPass;

  const AppNotificationItem({
    required this.id,
    required this.category,
    required this.tag,
    required this.timeAgo,
    required this.title,
    required this.body,
    required this.unread,
    this.actionEventId,
    this.openPass = false,
  });
}

class MemberInquiry {
  final String id;
  final String senderName;
  final String subject;
  final String message;
  final String status;
  final String createdAt;

  const MemberInquiry({
    required this.id,
    required this.senderName,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
  });
}

class ClubDocument {
  final String id;
  final String title;
  final String category;
  final String content;
  final String date;
  final String? attachmentUrl;
  final String? attachmentName;

  const ClubDocument({
    required this.id,
    required this.title,
    required this.category,
    required this.content,
    required this.date,
    this.attachmentUrl,
    this.attachmentName,
  });
}

class CheckInAttendee {
  final String registrationId;
  final String name;
  final String email;
  final String passCode;
  final String status;
  final String? checkedInAt;

  const CheckInAttendee({
    required this.registrationId,
    required this.name,
    required this.email,
    required this.passCode,
    required this.status,
    this.checkedInAt,
  });
}

class EmailClassification {
  final String userType;
  final String systemId;
  final bool systemIdReadonly;
  final bool exists;
  final String existsMessage;

  const EmailClassification({
    required this.userType,
    required this.systemId,
    required this.systemIdReadonly,
    required this.exists,
    required this.existsMessage,
  });
}
