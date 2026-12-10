import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// A single portfolio project / case study.
class Project extends Equatable {
  const Project({
    required this.title,
    required this.summary,
    required this.tags,
    this.subtitle,
    this.imageUrl,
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

  /// Optional screenshot: a network URL (`https://…`) or a bundled asset path
  /// (`assets/images/habit_tracker.png`). When null, or if it fails to load,
  /// a generated gradient cover is shown instead.
  final String? imageUrl;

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
    imageUrl,
    repoUrl,
    liveUrl,
    caseStudyUrl,
    featured,
    accent,
  ];
}
