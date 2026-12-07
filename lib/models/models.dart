import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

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
    this.avatarAsset,
    this.phone,
  });

  final String name;
  final String role;
  final String tagline;
  final String location;
  final String availability;

  /// Fallback for [avatarAsset], e.g. 'YN'.
  final String initials;
  final String? avatarAsset;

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
    avatarAsset,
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

/// A single portfolio project / case study.
class Project extends Equatable {
  const Project({
    required this.title,
    required this.summary,
    required this.tags,
    this.subtitle,
    this.imageAsset,
    this.repoUrl,
    this.liveUrl,
    this.caseStudyUrl,
    this.featured = false,
    this.accent,
  });

  /// Project name, e.g. "Habit Tracker".
  final String title;

  /// Optional one-liner under the title, e.g. "iOS · Android · Web".
  final String? subtitle;

  /// 1–3 sentences: the problem, what you built, the outcome.
  final String summary;

  /// Tech / role tags rendered as chips.
  final List<String> tags;

  /// Optional screenshot, e.g. `assets/images/habit_tracker.png`.
  /// When null a generated gradient cover is shown instead.
  final String? imageAsset;

  final String? repoUrl;
  final String? liveUrl;
  final String? caseStudyUrl;

  /// Featured projects render in a wider card at the top of the grid.
  final bool featured;

  /// Optional cover tint used by the generated gradient cover.
  final Color? accent;

  @override
  List<Object?> get props => [
    title,
    subtitle,
    summary,
    tags,
    imageAsset,
    repoUrl,
    liveUrl,
    caseStudyUrl,
    featured,
    accent,
  ];
}

/// One row in the experience timeline.
class ExperienceItem extends Equatable {
  const ExperienceItem({
    required this.role,
    required this.company,
    required this.period,
    required this.highlights,
    this.location,
    this.current = false,
  });

  final String role;
  final String company;

  /// Free-form, e.g. "Jan 2024 — Present".
  final String period;
  final String? location;

  /// Bullet points. Lead with impact, not responsibilities.
  final List<String> highlights;

  /// Draws the timeline dot filled + a "Now" badge.
  final bool current;

  @override
  List<Object?> get props => [
    role,
    company,
    period,
    location,
    highlights,
    current,
  ];
}

/// A titled cluster of skills, rendered as one card.
class SkillGroup extends Equatable {
  const SkillGroup({
    required this.title,
    required this.icon,
    required this.skills,
  });

  final String title;
  final IconData icon;
  final List<String> skills;

  @override
  List<Object?> get props => [title, icon, skills];
}

/// A link with an icon — used in the hero, contact section and footer.
class SocialLink extends Equatable {
  const SocialLink({
    required this.label,
    required this.icon,
    required this.url,
  });

  final String label;
  final IconData icon;
  final String url;

  @override
  List<Object?> get props => [label, icon, url];
}

/// A headline number in the hero strip ("5+ years", "12 apps shipped", ...).
class Stat extends Equatable {
  const Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  List<Object?> get props => [value, label];
}

/// Everything the site renders, loaded as one unit by `PortfolioBloc`.
class PortfolioContent extends Equatable {
  const PortfolioContent({
    required this.profile,
    required this.socials,
    required this.stats,
    required this.skillGroups,
    required this.projects,
    required this.experience,
  });

  final Profile profile;
  final List<SocialLink> socials;
  final List<Stat> stats;
  final List<SkillGroup> skillGroups;
  final List<Project> projects;
  final List<ExperienceItem> experience;

  List<Project> get featuredProjects =>
      projects.where((project) => project.featured).toList();

  List<Project> get otherProjects =>
      projects.where((project) => !project.featured).toList();

  @override
  List<Object?> get props => [
    profile,
    socials,
    stats,
    skillGroups,
    projects,
    experience,
  ];
}
