import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/core/theme/app_theme.dart';

/// Small corner pill naming the environment and build mode, so a development
/// build is never mistaken for the real thing. Shown only when
/// [AppConfig.showEnvironmentBadge] is true — i.e. development only.
class EnvironmentBadge extends StatelessWidget {
  const EnvironmentBadge({super.key, required this.config});

  final AppConfig config;

  String get _buildMode {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 12,
      bottom: 12,
      child: IgnorePointer(
        child: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              '${config.environment.shortLabel} · $_buildMode',
              style: const TextStyle(
                color: Color(0xFF1B1300),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
