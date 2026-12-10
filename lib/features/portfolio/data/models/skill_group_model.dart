import 'package:flutter/material.dart';

import 'package:portfolio/features/portfolio/data/mappers/value_mappers.dart';
import 'package:portfolio/features/portfolio/data/models/json.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';

/// One item of `skillGroups` in `GET /api/portfolio`.
class SkillGroupModel {
  const SkillGroupModel({
    required this.title,
    required this.icon,
    required this.skills,
  });

  factory SkillGroupModel.fromJson(Json json) => SkillGroupModel(
    title: json.string('title'),
    icon: json.string('icon'),
    skills: json.strings('skills'),
  );

  final String title;

  /// Material icon name, e.g. `terminal_rounded`.
  final String icon;
  final List<String> skills;

  SkillGroup toEntity() => SkillGroup(
    title: title,
    icon: iconFromName(icon, fallback: Icons.auto_awesome_outlined),
    skills: skills,
  );
}
