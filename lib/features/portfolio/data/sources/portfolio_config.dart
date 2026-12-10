import 'package:flutter/material.dart';

import 'package:portfolio/features/portfolio/domain/entities/entities.dart';

/// ---------------------------------------------------------------------------
/// BUNDLED CONTENT — the copy compiled into the app.
///
/// The live site reads its content from the portfolio-backend API, edited in
/// its admin dashboard. This file is used only when the app runs with
/// `--dart-define=BUNDLED_CONTENT=true` (`make dev-bundled`) and by the tests,
/// so it doesn't need to match the API.
/// ---------------------------------------------------------------------------
abstract final class Portfolio {
  // ── Identity ──────────────────────────────────────────────────────────────
  static const String name = 'Anthony Bryan Pagarigan';
  static const String role = 'Flutter Developer';
  static const String tagline =
      'I build fast, accessible cross-platform apps from a single Dart '
      'codebase — iOS, Android, web and desktop.'; // TODO
  static const String location = 'Manila, Philippines'; // TODO
  static const String availability = 'Open to new projects';

  /// Optional headshot: `assets/images/avatar.jpg` or an `https://` URL.
  /// Leave null to show your initials in a gradient ring instead.
  static const String? avatarUrl = null;

  /// Shown when [avatarUrl] is null.
  static const String initials = 'YN'; // TODO

  // ── Contact ───────────────────────────────────────────────────────────────
  static const String email = 'you@example.com'; // TODO
  static const String? phone = null; // e.g. '+63 900 000 0000'
  static const String resumeUrl = 'https://example.com/resume.pdf'; // TODO

  static const List<SocialLink> socials = [
    SocialLink(
      label: 'GitHub',
      icon: Icons.code_rounded,
      url: 'https://github.com/yourhandle', // TODO
    ),
    SocialLink(
      label: 'LinkedIn',
      icon: Icons.business_center_outlined,
      url: 'https://linkedin.com/in/yourhandle', // TODO
    ),
    SocialLink(
      label: 'pub.dev',
      icon: Icons.inventory_2_outlined,
      url: 'https://pub.dev/publishers/example.com/packages', // TODO
    ),
    SocialLink(
      label: 'Email',
      icon: Icons.alternate_email_rounded,
      url: 'mailto:you@example.com', // TODO
    ),
  ];

  // ── Hero stats strip ──────────────────────────────────────────────────────
  static const List<Stat> stats = [
    Stat(value: '5+', label: 'Years with Flutter'),
    Stat(value: '14', label: 'Apps shipped'),
    Stat(value: '4.8★', label: 'Avg. store rating'),
    Stat(value: '3', label: 'Pub packages'),
  ];

  // ── About ─────────────────────────────────────────────────────────────────
  static const List<String> aboutParagraphs = [
    'I\'m a Flutter developer who cares about the details users feel: cold '
        'start time, jank-free scrolling, and interfaces that behave the same '
        'on a budget Android phone as on a MacBook.', // TODO
    'Most of my work is product engineering — turning a rough spec into a '
        'shipped app: architecture, state management, CI/CD, store releases, '
        'and the unglamorous work of keeping a codebase healthy after v1.',
    'Outside of client work I write about Dart internals, maintain a couple of '
        'open-source packages, and mentor developers making the jump to '
        'Flutter.',
  ];

  /// Short list rendered next to the About copy.
  static const List<String> highlights = [
    'Clean Architecture + Riverpod / Bloc',
    'Melos monorepos & federated plugins',
    'Golden tests and >80% coverage',
    'Fastlane + GitHub Actions release pipelines',
  ];

  // ── Skills ────────────────────────────────────────────────────────────────
  static const List<SkillGroup> skillGroups = [
    SkillGroup(
      title: 'Languages',
      icon: Icons.terminal_rounded,
      skills: ['Dart', 'Kotlin', 'Swift', 'TypeScript', 'SQL'],
    ),
    SkillGroup(
      title: 'Flutter',
      icon: Icons.flutter_dash_rounded,
      skills: [
        'Riverpod',
        'Bloc',
        'go_router',
        'Custom painters',
        'Animations',
        'Platform channels',
        'Impeller',
      ],
    ),
    SkillGroup(
      title: 'Backend & data',
      icon: Icons.cloud_outlined,
      skills: ['Firebase', 'Supabase', 'REST', 'GraphQL', 'Drift', 'Isar'],
    ),
    SkillGroup(
      title: 'Quality',
      icon: Icons.verified_outlined,
      skills: [
        'Unit & widget tests',
        'Golden tests',
        'Integration tests',
        'Sentry',
        'Accessibility',
      ],
    ),
    SkillGroup(
      title: 'Delivery',
      icon: Icons.rocket_launch_outlined,
      skills: [
        'GitHub Actions',
        'Fastlane',
        'Codemagic',
        'App Store / Play Console',
        'Shorebird',
      ],
    ),
    SkillGroup(
      title: 'Design',
      icon: Icons.design_services_outlined,
      skills: ['Figma', 'Material 3', 'Design tokens', 'Motion design'],
    ),
  ];

  // ── Projects ──────────────────────────────────────────────────────────────
  static const List<Project> projects = [
    Project(
      title: 'Northwind Field',
      subtitle: 'iOS · Android · offline-first',
      summary:
          'Field-service app for 400+ technicians. Offline-first sync layer '
          'built on Drift with conflict resolution, cutting failed job '
          'submissions by 92%.',
      tags: ['Flutter', 'Riverpod', 'Drift', 'Background sync'],
      liveUrl: 'https://example.com',
      repoUrl: 'https://github.com/yourhandle/project',
      featured: true,
      accent: Color(0xFF5B6CFF),
    ),
    Project(
      title: 'Cadence',
      subtitle: 'Habit tracking · 60fps charts',
      summary:
          'A habit tracker with hand-rolled CustomPainter charts that stay at '
          '60fps on low-end devices. 30k downloads, 4.8★ on both stores.',
      tags: ['Flutter', 'CustomPainter', 'Isar', 'Widgets/Complications'],
      liveUrl: 'https://example.com',
      featured: true,
      accent: Color(0xFF22D3EE),
    ),
    Project(
      title: 'flutter_snap_scroll',
      subtitle: 'Open-source package',
      summary:
          'A physics-accurate snapping scroll package with 100% test coverage '
          'and golden tests across three platforms.',
      tags: ['Dart', 'Package', 'Testing'],
      repoUrl: 'https://github.com/yourhandle/package',
      accent: Color(0xFF34D399),
    ),
    Project(
      title: 'Mercado POS',
      subtitle: 'Android · Windows',
      summary:
          'Point-of-sale for a regional grocery chain. Bluetooth printer and '
          'barcode scanner integration through custom platform channels.',
      tags: ['Flutter', 'Platform channels', 'Bloc', 'Desktop'],
      accent: Color(0xFFF59E0B),
    ),
    Project(
      title: 'Atlas Design System',
      subtitle: 'Internal component library',
      summary:
          'A themeable Material 3 component library shared by four apps, '
          'published to a private pub server and documented with Widgetbook.',
      tags: ['Melos', 'Design tokens', 'Widgetbook'],
      accent: Color(0xFFEC4899),
    ),
    Project(
      title: 'Tidepool',
      subtitle: 'Web · data visualisation',
      summary:
          'Flutter Web dashboard rendering 50k live data points with a custom '
          'canvas renderer and WASM-compiled aggregation.',
      tags: ['Flutter Web', 'WASM', 'Charts'],
      liveUrl: 'https://example.com',
      accent: Color(0xFF8B5CF6),
    ),
  ];

  // ── Experience ────────────────────────────────────────────────────────────
  static const List<ExperienceItem> experience = [
    ExperienceItem(
      role: 'Senior Flutter Developer',
      company: 'Acme Studio',
      period: 'Jan 2024 — Present',
      location: 'Remote',
      current: true,
      highlights: [
        'Lead mobile engineer on a fintech app with 200k monthly users.',
        'Cut cold start from 3.1s to 1.2s by deferring plugin registration '
            'and trimming the initial widget tree.',
        'Introduced golden tests and a GitHub Actions pipeline; release cycle '
            'went from two weeks to two days.',
      ],
    ),
    ExperienceItem(
      role: 'Flutter Developer',
      company: 'Bluebird Labs',
      period: 'Mar 2021 — Dec 2023',
      location: 'Manila, PH',
      highlights: [
        'Shipped six client apps across health, logistics and retail.',
        'Migrated a legacy native Android app to Flutter without losing the '
            'existing user base.',
        'Mentored three juniors through their first production release.',
      ],
    ),
    ExperienceItem(
      role: 'Mobile Developer',
      company: 'Freelance',
      period: 'Jun 2019 — Feb 2021',
      highlights: [
        'Built MVPs for early-stage startups, from Figma to store listing.',
        'Wrote the first version of a package now used by 1.2k projects.',
      ],
    ),
  ];

  // ── Contact ───────────────────────────────────────────────────────────────
  static const String contactHeadline = 'Let\'s build something';
  static const String contactBlurb =
      'I\'m currently taking on new Flutter work — product builds, rescues, '
      'and performance audits. Tell me what you\'re making and I\'ll reply '
      'within a day.'; // TODO

  static const String footerNote = 'Built with Flutter.';
}
