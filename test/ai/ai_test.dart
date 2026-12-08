import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flenx/app.dart';
import 'package:flenx/ai/ai.dart';
import 'package:flenx/seo/models/faq_item.dart';
import 'package:flenx/seo/models/route_meta.dart';
import 'package:flenx/seo/models/seo_config.dart';
import 'package:flenx/seo/generators/robots_txt_generator.dart';

void main() {
  const seo = SeoConfig(
    baseUrl: 'https://lp.exemplo.com.br',
    siteName: 'Exemplo',
    description: 'desc',
    organizationName: 'Exemplo',
    trailingSlash: true,
    email: 'a@exemplo.com.br',
  );
  const ai = FlenxAi(
    agentCardUrl: 'https://www.exemplo.com.br/.well-known/agent-card.json',
    mcpUrl: 'https://www.exemplo.com.br/mcp',
    contactEndpoint: '/api/leads.php',
    contactFields: [AiContactField('email', 'E-mail', required: true, format: 'email')],
  );
  const routes = [
    RouteMeta(path: '/', title: 'Home', description: 'd', keywords: ['ponto'], markdown: '## Corpo', faqs: [FaqItem(question: 'Q?', answer: 'R.')]),
    RouteMeta(path: '/guia/', title: 'Guia', description: 'g'),
  ];

  test('AiPaths converte rota em index.md', () {
    expect(AiPaths.markdownOf('/'), '/index.md');
    expect(AiPaths.markdownOf('/guia'), '/guia/index.md');
    expect(AiPaths.markdownOf('/guia/'), '/guia/index.md');
  });

  test('ARD: urn:air, 2 a 5 consultas e uma url por entrada', () {
    final m = jsonDecode(const AiArdGenerator(seo, ai).generate()) as Map;
    final entries = (m['entries'] as List).cast<Map>();
    expect(entries.length, greaterThanOrEqualTo(3));
    for (final e in entries) {
      expect(e['identifier'], matches(RegExp(r'^urn:air:[a-zA-Z0-9.-]+(:[a-zA-Z0-9._-]+)+$')));
      expect((e['representativeQueries'] as List).length, inInclusiveRange(2, 5));
      expect(e.containsKey('url'), isTrue);
      expect(e.containsKey('data'), isFalse);
    }
    expect(entries.any((e) => e['type'] == 'application/a2a-agent-card+json'), isTrue);
  });

  test('Markdown inclui título, URL com barra final, corpo e FAQ', () {
    final md = const AiMarkdownGenerator(seo).generate(routes.first);
    expect(md, contains('# Home'));
    expect(md, contains('URL: https://lp.exemplo.com.br/'));
    expect(md, contains('## Corpo'));
    expect(md, contains('### Q?'));
  });

  test('WebMCP: 4 ferramentas com contato; sem endpoint, 3', () {
    final js = const AiWebMcpScript(seo, ai).build(routes);
    expect(js, contains('enviar_contato'));
    expect(js, contains('document.modelContext'));
    final sem = const AiWebMcpScript(seo, FlenxAi()).build(routes);
    expect(sem.contains("if(D.endpoint&&D.required.length)"), isTrue);
    expect(sem, contains('"endpoint":null'));
  });

  test('Cartão A2A aponta para o endpoint do próprio site', () {
    const own = FlenxAi(a2aEndpoint: '/api/a2a.php');
    final c = jsonDecode(const AiAgentCardGenerator(seo, own).generate()) as Map;
    expect(c['supportedInterfaces'][0]['url'], 'https://lp.exemplo.com.br/api/a2a.php');
    expect(c['supportedInterfaces'][0]['protocolBinding'], 'JSONRPC');
    expect((c['skills'] as List).length, 4);
    final ard = jsonDecode(const AiArdGenerator(seo, own).generate()) as Map;
    final a2a = (ard['entries'] as List).firstWhere((e) => e['type'] == 'application/a2a-agent-card+json');
    expect(a2a['url'], 'https://lp.exemplo.com.br/.well-known/agent-card.json');
  });

  test('a2a.php gerado traz constantes do site e métodos A2A', () {
    final php = const AiA2aPhpGenerator(siteUrl: 'https://lp.exemplo.com.br', organization: "Ex'emplo", notifyEmail: 'a@exemplo.com.br').generate();
    expect(php, contains("const FX_SITE = 'https://lp.exemplo.com.br';"));
    expect(php, contains(r"const FX_ORG = 'Ex\'emplo';"));
    expect(php, contains('SendMessage'));
    expect(php, contains('consentimento'));
    expect(php, isNot(contains('__SITE__')));
  });

  test('Robots: Agentmap só quando informado', () {
    const g = RobotsTxtGenerator(seo);
    expect(g.generate(agentmapPath: AiPaths.ard), contains('Agentmap: https://lp.exemplo.com.br/.well-known/ard.json'));
    expect(g.generate(), isNot(contains('Agentmap')));
  });

  test('.htaccess: Link com aspas simples e negociação markdown', () {
    final h = const AiHtaccess(seo, ai).build();
    expect(h, contains("Header always set Link '</.well-known/ard.json>; rel=\"ard\""));
    expect(h, contains('text/markdown'));
  });

  test('PhpApiGenerator.writeTo grava o a2a.php quando há a2aEndpoint', () async {
    final dir = Directory.systemTemp.createTempSync('flenx_a2a');
    addTearDown(() => dir.deleteSync(recursive: true));
    const seo = SeoConfig(
      baseUrl: 'https://exemplo.com/',
      siteName: 'Exemplo',
      description: 'd',
      organizationName: 'Exemplo Ltda',
      email: 'contato@exemplo.com',
    );
    await const PhpApiGenerator().writeTo(dir.path, const [], ai: const FlenxAi(a2aEndpoint: '/api/a2a.php'), seo: seo);
    final php = File('${dir.path}/a2a.php').readAsStringSync();
    expect(php, contains("FX_SITE = 'https://exemplo.com'"));
    expect(php, contains("FX_ORG = 'Exemplo Ltda'"));
    expect(php, contains("FX_NOTIFY = 'contato@exemplo.com'"));
    final sem = Directory.systemTemp.createTempSync('flenx_sem');
    addTearDown(() => sem.deleteSync(recursive: true));
    await const PhpApiGenerator().writeTo(sem.path, const [], seo: seo);
    expect(File('${sem.path}/a2a.php').existsSync(), isFalse);
  });
}
