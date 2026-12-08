import 'package:flutter_test/flutter_test.dart';
import 'package:flenx/seo/models/route_meta.dart';
import 'package:flenx/seo/models/seo_config.dart';
import 'package:flenx/seo/generators/llms_txt_generator.dart';
import 'package:flenx/seo/generators/llms_full_generator.dart';
import 'package:flenx/seo/models/faq_item.dart';

void main() {
  const config = SeoConfig(
    baseUrl: 'https://exemplo.com',
    siteName: 'Exemplo',
    description: 'Resumo do site.',
  );

  final routes = [
    const RouteMeta(
      path: '/',
      title: 'Home',
      description: 'Pagina inicial.',
      section: 'Principal',
      faqs: [FaqItem(question: 'O que é?', answer: 'Um teste.')],
    ),
    const RouteMeta(
      path: '/secreto',
      title: 'Secreto',
      description: 'oculto',
      noindex: true,
    ),
  ];

  group('LlmsTxtGenerator', () {
    final out = LlmsTxtGenerator(config).generate(routes);

    test('segue o formato llmstxt.org (H1 + blockquote + seção)', () {
      expect(out, contains('# Exemplo'));
      expect(out, contains('> Resumo do site.'));
      expect(out, contains('## Principal'));
      expect(out, contains('[Home](https://exemplo.com/): Pagina inicial.'));
    });

    test('omite rotas noindex', () {
      expect(out, isNot(contains('Secreto')));
    });
  });

  group('LlmsFullGenerator', () {
    final out = LlmsFullGenerator(config).generate(routes);

    test('inclui conteúdo e FAQs como pergunta-resposta', () {
      expect(out, contains('# Home'));
      expect(out, contains('URL: https://exemplo.com/'));
      expect(out, contains('### O que é?'));
      expect(out, contains('Um teste.'));
    });
  });

  test('não repete "## Sobre" quando o about já traz o próprio título', () {
    const c = SeoConfig(baseUrl: 'https://exemplo.com', siteName: 'E', description: 'd', about: '## Sobre a E\n\nTexto.');
    final txt = const LlmsTxtGenerator(c).generate(routes);
    expect(txt, contains('## Sobre a E'));
    expect(txt, isNot(contains('## Sobre\n')));
    const c2 = SeoConfig(baseUrl: 'https://exemplo.com', siteName: 'E', description: 'd', about: 'Texto livre.');
    expect(const LlmsTxtGenerator(c2).generate(routes), contains('## Sobre\n'));
  });
}
