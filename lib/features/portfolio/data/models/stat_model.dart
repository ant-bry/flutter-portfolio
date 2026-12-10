import 'package:portfolio/features/portfolio/data/models/json.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';

/// One item of `stats` in `GET /api/portfolio`.
class StatModel {
  const StatModel({required this.value, required this.label});

  factory StatModel.fromJson(Json json) =>
      StatModel(value: json.string('value'), label: json.string('label'));

  final String value;
  final String label;

  Stat toEntity() => Stat(value: value, label: label);
}
