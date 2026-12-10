import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/features/portfolio/data/mappers/value_mappers.dart';
import 'package:portfolio/features/portfolio/data/models/portfolio_content_model.dart';

import '../../../../helpers/helpers.dart';

void main() {
  group('PortfolioContentModel', () {
    test('parses the real API response into domain entities', () {
      final content = PortfolioContentModel.fromJson(portfolioFixture())
          .toEntity();

      expect(content.profile.name, 'Anthony Bryan Pagarigan');
      expect(content.profile.avatarUrl, isNull);
      expect(content.profile.phone, isNull);
      expect(content.profile.aboutParagraphs, hasLength(3));

      expect(content.socials.map((s) => s.label), [
        'GitHub',
        'LinkedIn',
        'pub.dev',
        'Email',
      ]);
      expect(content.socials.first.icon, Icons.code_rounded);
      expect(content.skillGroups[1].icon, Icons.flutter_dash_rounded);

      final northwind = content.projects.first;
      expect(northwind.title, 'Northwind Field');
      expect(northwind.featured, isTrue);
      expect(northwind.accent, const Color(0xFF5B6CFF));
      expect(northwind.caseStudyUrl, isNull);
      expect(content.featuredProjects, hasLength(2));

      expect(content.experience.first.current, isTrue);
      expect(content.experience.last.location, isNull);
    });

    test('names the field when the payload has the wrong shape', () {
      final json = portfolioFixture();
      (json['projects'] as List).first['title'] = 42;

      expect(
        () => PortfolioContentModel.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            '"title" should be String, got int',
          ),
        ),
      );
    });

    test('reports missing fields', () {
      final json = portfolioFixture()..remove('stats');

      expect(
        () => PortfolioContentModel.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Missing "stats"',
          ),
        ),
      );
    });

    test('refuses to build content without a profile', () {
      final model = PortfolioContentModel.fromJson(
        portfolioFixture()..['profile'] = null,
      );

      expect(model.profile, isNull);
      expect(model.toEntity, throwsFormatException);
    });
  });

  group('value mappers', () {
    test('iconFromName falls back for names this build does not know', () {
      expect(iconFromName('terminal_rounded'), Icons.terminal_rounded);
      expect(iconFromName('not_an_icon'), Icons.link_rounded);
      expect(iconFromName('not_an_icon', fallback: Icons.star), Icons.star);
    });

    test('colorFromHex parses #RRGGBB and rejects anything else', () {
      expect(colorFromHex('#22D3EE'), const Color(0xFF22D3EE));
      expect(colorFromHex('#22d3ee'), const Color(0xFF22D3EE));
      expect(colorFromHex(null), isNull);
      expect(colorFromHex('22D3EE'), isNull);
      expect(colorFromHex('#FFF'), isNull);
      expect(colorFromHex('blue'), isNull);
    });
  });
}
