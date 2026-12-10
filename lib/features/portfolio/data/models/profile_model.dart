import 'package:portfolio/features/portfolio/data/models/json.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';

/// `profile` in `GET /api/portfolio`.
class ProfileModel {
  const ProfileModel({
    required this.name,
    required this.role,
    required this.tagline,
    required this.location,
    required this.availability,
    required this.initials,
    required this.avatarUrl,
    required this.email,
    required this.phone,
    required this.resumeUrl,
    required this.aboutParagraphs,
    required this.highlights,
    required this.contactHeadline,
    required this.contactBlurb,
    required this.footerNote,
  });

  factory ProfileModel.fromJson(Json json) => ProfileModel(
    name: json.string('name'),
    role: json.string('role'),
    tagline: json.string('tagline'),
    location: json.string('location'),
    availability: json.string('availability'),
    initials: json.string('initials'),
    avatarUrl: json.optionalString('avatarUrl'),
    email: json.string('email'),
    phone: json.optionalString('phone'),
    resumeUrl: json.string('resumeUrl'),
    aboutParagraphs: json.strings('aboutParagraphs'),
    highlights: json.strings('highlights'),
    contactHeadline: json.string('contactHeadline'),
    contactBlurb: json.string('contactBlurb'),
    footerNote: json.string('footerNote'),
  );

  final String name;
  final String role;
  final String tagline;
  final String location;
  final String availability;
  final String initials;
  final String? avatarUrl;
  final String email;
  final String? phone;
  final String resumeUrl;
  final List<String> aboutParagraphs;
  final List<String> highlights;
  final String contactHeadline;
  final String contactBlurb;
  final String footerNote;

  Profile toEntity() => Profile(
    name: name,
    role: role,
    tagline: tagline,
    location: location,
    availability: availability,
    initials: initials,
    avatarUrl: avatarUrl,
    email: email,
    phone: phone,
    resumeUrl: resumeUrl,
    aboutParagraphs: aboutParagraphs,
    highlights: highlights,
    contactHeadline: contactHeadline,
    contactBlurb: contactBlurb,
    footerNote: footerNote,
  );
}
