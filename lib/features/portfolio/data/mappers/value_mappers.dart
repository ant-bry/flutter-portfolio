import 'package:flutter/material.dart';

/// The API stores icons by Material name (`code_rounded`). These are the ones
/// the admin dashboard suggests, plus the bundled content's.
///
/// The icons have to be listed as constants: release builds tree-shake the
/// icon font down to the glyphs the code references, so building an IconData
/// from a code point at runtime would render a blank box. To use a new icon,
/// add it here.
const Map<String, IconData> materialIconsByName = {
  'alternate_email_rounded': Icons.alternate_email_rounded,
  'article_outlined': Icons.article_outlined,
  'bug_report_outlined': Icons.bug_report_outlined,
  'business_center_outlined': Icons.business_center_outlined,
  'cloud_outlined': Icons.cloud_outlined,
  'code_rounded': Icons.code_rounded,
  'design_services_outlined': Icons.design_services_outlined,
  'flutter_dash_rounded': Icons.flutter_dash_rounded,
  'groups_outlined': Icons.groups_outlined,
  'inventory_2_outlined': Icons.inventory_2_outlined,
  'language_rounded': Icons.language_rounded,
  'link_rounded': Icons.link_rounded,
  'palette_outlined': Icons.palette_outlined,
  'phone_iphone_rounded': Icons.phone_iphone_rounded,
  'play_circle_outline': Icons.play_circle_outline,
  'rocket_launch_outlined': Icons.rocket_launch_outlined,
  'school_outlined': Icons.school_outlined,
  'speed_rounded': Icons.speed_rounded,
  'storage_rounded': Icons.storage_rounded,
  'terminal_rounded': Icons.terminal_rounded,
  'verified_outlined': Icons.verified_outlined,
  'work_outline': Icons.work_outline,
};

/// The icon for [name], or [fallback] for a name this build doesn't know.
IconData iconFromName(String name, {IconData fallback = Icons.link_rounded}) =>
    materialIconsByName[name] ?? fallback;

/// Parses `#RRGGBB` into an opaque [Color]. Returns null for null or anything
/// malformed, so the UI falls back to the theme colour.
Color? colorFromHex(String? hex) {
  if (hex == null) return null;
  final match = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(hex.trim());
  if (match == null) return null;
  return Color(0xFF000000 | int.parse(match.group(1)!, radix: 16));
}
