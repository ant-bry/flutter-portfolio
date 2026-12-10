import 'package:flutter/material.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/utils/image_source.dart';
import 'package:portfolio/core/widgets/section_shell.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_selectors.dart';

/// A faux editor window used as the hero's visual. Costs nothing to ship (no
/// image assets) and says "developer" faster than a stock photo.
///
/// Swap [_source] for whatever you'd like to show off.
class CodeCard extends StatelessWidget {
  const CodeCard({super.key});

  static const String _fileName = 'developer.dart';

  /// Takes the role from the bloc so the snippet stays in sync with the hero.
  static List<String> _source(String role) => [
    'class Developer extends StatelessWidget {',
    '  const Developer({super.key});',
    '',
    '  @override',
    '  Widget build(BuildContext context) {',
    '    return Portfolio(',
    "      role: '$role',",
    '      platforms: const [iOS, Android, Web, Desktop],',
    '      shipsOnTime: true,',
    '    );',
    '  }',
    '}',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = context.selectProfile();
    final source = _source(profile.role);

    return Panel(
      clip: true,
      padding: EdgeInsets.zero,
      radius: AppTheme.radiusLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              border: Border(bottom: BorderSide(color: colors.outlineVariant)),
            ),
            child: Row(
              children: [
                const _WindowDot(Color(0xFFFF5F57)),
                const SizedBox(width: 7),
                const _WindowDot(Color(0xFFFEBC2E)),
                const SizedBox(width: 7),
                const _WindowDot(Color(0xFF28C840)),
                const SizedBox(width: 16),
                Text(
                  _fileName,
                  style: context.text.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: colors.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < source.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 26,
                          child: Text(
                            '${i + 1}',
                            textAlign: TextAlign.right,
                            style: _mono(context).copyWith(
                              color: colors.onSurface.withValues(alpha: 0.28),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: _highlight(context, source[i])),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: Row(
              children: [
                const Avatar(size: 40),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(profile.role, style: context.text.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static TextStyle _mono(BuildContext context) => TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: const ['Menlo', 'Consolas', 'Roboto Mono'],
    fontSize: 12.5,
    height: 1.5,
    color: context.colors.onSurface.withValues(alpha: 0.9),
  );

  /// Very small Dart highlighter — enough for a decorative snippet.
  static Widget _highlight(BuildContext context, String line) {
    final base = _mono(context);
    final colors = context.colors;
    final dark = context.isDark;
    final palette = <String, Color>{
      'keyword': colors.primary,
      'type': colors.secondary,
      // Darker on white so the snippet stays readable in light mode.
      'string': dark ? const Color(0xFF4ADE80) : const Color(0xFF15803D),
      'annotation': dark ? const Color(0xFFF59E0B) : const Color(0xFFB45309),
      'comment': colors.onSurface.withValues(alpha: 0.45),
    };

    final pattern = RegExp(
      r"(?<comment>//.*$)"
      r"|(?<string>'[^']*')"
      r"|(?<keyword>\b(?:class|const|extends|return|final|var|true|false|super|void|override)\b)"
      r"|(?<annotation>@\w+)"
      r"|(?<type>\b[A-Z][A-Za-z0-9_]*\b)",
    );

    final spans = <TextSpan>[];
    var index = 0;
    for (final match in pattern.allMatches(line)) {
      if (match.start > index) {
        spans.add(TextSpan(text: line.substring(index, match.start)));
      }
      final kind = palette.keys.firstWhere(
        (k) => match.namedGroup(k) != null,
        orElse: () => 'keyword',
      );
      spans.add(
        TextSpan(
          text: match[0],
          style: TextStyle(
            color: palette[kind],
            fontWeight: kind == 'keyword' ? FontWeight.w600 : null,
          ),
        ),
      );
      index = match.end;
    }
    if (index < line.length) spans.add(TextSpan(text: line.substring(index)));

    return Text.rich(TextSpan(style: base, children: spans));
  }
}

class _WindowDot extends StatelessWidget {
  const _WindowDot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Photo if the profile has an `avatarUrl`, initials in a gradient ring if not
/// — or while the photo loads, or if it fails to.
class Avatar extends StatelessWidget {
  const Avatar({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    final profile = context.selectProfile();
    final source = profile.avatarUrl;

    final initials = Text(
      profile.initials,
      style: TextStyle(
        fontSize: size * 0.34,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: context.colors.onSurface,
      ),
    );

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppTheme.brandGradient(context.colors),
      ),
      child: Container(
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.colors.surfaceContainer,
        ),
        child: source == null
            ? initials
            : Image(
                image: imageProviderFor(source),
                fit: BoxFit.cover,
                width: size,
                height: size,
                semanticLabel: profile.name,
                frameBuilder: (context, child, frame, loadedSynchronously) =>
                    loadedSynchronously || frame != null ? child : initials,
                errorBuilder: (context, error, stackTrace) => initials,
              ),
      ),
    );
  }
}
