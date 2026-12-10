import 'package:portfolio/features/portfolio/data/mappers/value_mappers.dart';
import 'package:portfolio/features/portfolio/data/models/json.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';

/// One item of `socials` in `GET /api/portfolio`.
class SocialLinkModel {
  const SocialLinkModel({
    required this.label,
    required this.icon,
    required this.url,
  });

  factory SocialLinkModel.fromJson(Json json) => SocialLinkModel(
    label: json.string('label'),
    icon: json.string('icon'),
    url: json.string('url'),
  );

  final String label;

  /// Material icon name, e.g. `code_rounded`.
  final String icon;
  final String url;

  SocialLink toEntity() =>
      SocialLink(label: label, icon: iconFromName(icon), url: url);
}
