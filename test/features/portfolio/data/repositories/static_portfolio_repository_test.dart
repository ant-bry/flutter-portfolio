import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/features/portfolio/data/repositories/static_portfolio_repository.dart';

void main() {
  group('StaticPortfolioRepository', () {
    test('maps the config into content', () async {
      final content = await const StaticPortfolioRepository().fetchContent();

      expect(content.profile.name, isNotEmpty);
      expect(content.projects, isNotEmpty);
      expect(content.skillGroups, isNotEmpty);
      expect(
        content.featuredProjects.every((project) => project.featured),
        isTrue,
      );
      expect(
        content.otherProjects.every((project) => !project.featured),
        isTrue,
      );
      expect(
        content.featuredProjects.length + content.otherProjects.length,
        content.projects.length,
      );
    });
  });
}
