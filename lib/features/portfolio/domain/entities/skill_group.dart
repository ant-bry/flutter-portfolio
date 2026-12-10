import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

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
