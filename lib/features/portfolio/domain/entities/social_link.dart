import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// A link with an icon — used in the hero, contact section and footer.
class SocialLink extends Equatable {
  const SocialLink({
    required this.label,
    required this.icon,
    required this.url,
  });

  final String label;
  final IconData icon;
  final String url;

  @override
  List<Object?> get props => [label, icon, url];
}
