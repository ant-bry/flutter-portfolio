import 'package:equatable/equatable.dart';

/// Who you are — everything the hero, about and contact sections need.
class Profile extends Equatable {
  const Profile({
    required this.name,
    required this.role,
    required this.tagline,
    required this.location,
    required this.availability,
    required this.initials,
    required this.email,
    required this.resumeUrl,
    required this.aboutParagraphs,
    required this.highlights,
    required this.contactHeadline,
    required this.contactBlurb,
    required this.footerNote,
    this.avatarUrl,
    this.phone,
  });

  final String name;
  final String role;
  final String tagline;
  final String location;
  final String availability;

  /// Fallback for [avatarUrl], e.g. 'YN'.
  final String initials;

  /// Headshot: a network URL (`https://…`) or a bundled asset path
  /// (`assets/images/avatar.jpg`). Null shows [initials] instead.
  final String? avatarUrl;

  final String email;
  final String? phone;
  final String resumeUrl;

  final List<String> aboutParagraphs;
  final List<String> highlights;

  final String contactHeadline;
  final String contactBlurb;
  final String footerNote;

  @override
  List<Object?> get props => [
    name,
    role,
    tagline,
    location,
    availability,
    initials,
    avatarUrl,
    email,
    phone,
    resumeUrl,
    aboutParagraphs,
    highlights,
    contactHeadline,
    contactBlurb,
    footerNote,
  ];
}
