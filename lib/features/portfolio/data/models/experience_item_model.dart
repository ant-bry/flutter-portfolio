import 'package:portfolio/features/portfolio/data/models/json.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';

/// One item of `experience` in `GET /api/portfolio`.
class ExperienceItemModel {
  const ExperienceItemModel({
    required this.role,
    required this.company,
    required this.period,
    required this.location,
    required this.highlights,
    required this.current,
  });

  factory ExperienceItemModel.fromJson(Json json) => ExperienceItemModel(
    role: json.string('role'),
    company: json.string('company'),
    period: json.string('period'),
    location: json.optionalString('location'),
    highlights: json.strings('highlights'),
    current: json.boolean('current'),
  );

  final String role;
  final String company;
  final String period;
  final String? location;
  final List<String> highlights;
  final bool current;

  ExperienceItem toEntity() => ExperienceItem(
    role: role,
    company: company,
    period: period,
    location: location,
    highlights: highlights,
    current: current,
  );
}
