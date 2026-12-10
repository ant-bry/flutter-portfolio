import 'package:portfolio/features/portfolio/data/mappers/value_mappers.dart';
import 'package:portfolio/features/portfolio/data/models/json.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';

/// One item of `projects` in `GET /api/portfolio`.
class ProjectModel {
  const ProjectModel({
    required this.title,
    required this.subtitle,
    required this.summary,
    required this.tags,
    required this.imageUrl,
    required this.repoUrl,
    required this.liveUrl,
    required this.caseStudyUrl,
    required this.featured,
    required this.accent,
  });

  factory ProjectModel.fromJson(Json json) => ProjectModel(
    title: json.string('title'),
    subtitle: json.optionalString('subtitle'),
    summary: json.string('summary'),
    tags: json.strings('tags'),
    imageUrl: json.optionalString('imageUrl'),
    repoUrl: json.optionalString('repoUrl'),
    liveUrl: json.optionalString('liveUrl'),
    caseStudyUrl: json.optionalString('caseStudyUrl'),
    featured: json.boolean('featured'),
    accent: json.optionalString('accent'),
  );

  final String title;
  final String? subtitle;
  final String summary;
  final List<String> tags;
  final String? imageUrl;
  final String? repoUrl;
  final String? liveUrl;
  final String? caseStudyUrl;
  final bool featured;

  /// Hex colour, e.g. `#5B6CFF`.
  final String? accent;

  Project toEntity() => Project(
    title: title,
    subtitle: subtitle,
    summary: summary,
    tags: tags,
    imageUrl: imageUrl,
    repoUrl: repoUrl,
    liveUrl: liveUrl,
    caseStudyUrl: caseStudyUrl,
    featured: featured,
    accent: colorFromHex(accent),
  );
}
