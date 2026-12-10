import 'package:portfolio/features/portfolio/data/models/experience_item_model.dart';
import 'package:portfolio/features/portfolio/data/models/json.dart';
import 'package:portfolio/features/portfolio/data/models/profile_model.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';
import 'package:portfolio/features/portfolio/data/models/skill_group_model.dart';
import 'package:portfolio/features/portfolio/data/models/social_link_model.dart';
import 'package:portfolio/features/portfolio/data/models/stat_model.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';

/// The body of `GET /api/portfolio`.
///
/// Lists arrive already sorted in display order. Fields the app doesn't use
/// (`id`, `position`, timestamps) are ignored.
class PortfolioContentModel {
  const PortfolioContentModel({
    required this.profile,
    required this.socials,
    required this.stats,
    required this.skillGroups,
    required this.projects,
    required this.experience,
  });

  factory PortfolioContentModel.fromJson(Map<String, dynamic> map) {
    final json = Json(map);
    final profile = json.optionalObject('profile');
    return PortfolioContentModel(
      profile: profile == null ? null : ProfileModel.fromJson(profile),
      socials: json.objects('socials').map(SocialLinkModel.fromJson).toList(),
      stats: json.objects('stats').map(StatModel.fromJson).toList(),
      skillGroups: json
          .objects('skillGroups')
          .map(SkillGroupModel.fromJson)
          .toList(),
      projects: json.objects('projects').map(ProjectModel.fromJson).toList(),
      experience: json
          .objects('experience')
          .map(ExperienceItemModel.fromJson)
          .toList(),
    );
  }

  /// Null until the profile is first saved in the admin dashboard.
  final ProfileModel? profile;
  final List<SocialLinkModel> socials;
  final List<StatModel> stats;
  final List<SkillGroupModel> skillGroups;
  final List<ProjectModel> projects;
  final List<ExperienceItemModel> experience;

  /// Throws a [FormatException] when there's no profile: the site can't
  /// render without one.
  PortfolioContent toEntity() {
    final profile = this.profile;
    if (profile == null) {
      throw const FormatException(
        'The API has no profile yet — create it in the admin dashboard',
      );
    }
    return PortfolioContent(
      profile: profile.toEntity(),
      socials: [for (final social in socials) social.toEntity()],
      stats: [for (final stat in stats) stat.toEntity()],
      skillGroups: [for (final group in skillGroups) group.toEntity()],
      projects: [for (final project in projects) project.toEntity()],
      experience: [for (final item in experience) item.toEntity()],
    );
  }
}
