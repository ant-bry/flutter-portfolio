import 'package:equatable/equatable.dart';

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
