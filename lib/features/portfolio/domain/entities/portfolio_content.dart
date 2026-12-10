import 'package:equatable/equatable.dart';

import 'package:portfolio/features/portfolio/domain/entities/experience_item.dart';
import 'package:portfolio/features/portfolio/domain/entities/profile.dart';
import 'package:portfolio/features/portfolio/domain/entities/project.dart';
import 'package:portfolio/features/portfolio/domain/entities/skill_group.dart';
import 'package:portfolio/features/portfolio/domain/entities/social_link.dart';
import 'package:portfolio/features/portfolio/domain/entities/stat.dart';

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
