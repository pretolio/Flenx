import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../ai/ai.dart';
import 'generators/llms_full_generator.dart';
import 'generators/llms_txt_generator.dart';
import 'generators/robots_txt_generator.dart';
import 'generators/sitemap_xml_generator.dart';
import 'models/seo_config.dart';
import 'sources/route_registry.dart';

/// Monta os endpoints de otimização servidos automaticamente pelo servidor:
/// `/robots.txt`, `/sitemap.xml`, `/llms.txt` e `/llms-full.txt`.
///
/// Todos derivam da mesma [RouteRegistry] — qualquer rota (estática ou dinâmica)
/// adicionada ao registry aparece automaticamente em todos eles.
class SeoEndpoints {
  SeoEndpoints({required this.config, required this.registry, this.ai})
    : _sitemap = SitemapXmlGenerator(config),
      _robots = RobotsTxtGenerator(config),
      _llms = LlmsTxtGenerator(config),
      _llmsFull = LlmsFullGenerator(config);

  final SeoConfig config;
  final RouteRegistry registry;

  /// Recursos de IA (ARD, manifesto, catálogo, Markdown por página). Nulo = desligado.
  final FlenxAi? ai;
  final SitemapXmlGenerator _sitemap;
  final RobotsTxtGenerator _robots;
  final LlmsTxtGenerator _llms;
  final LlmsFullGenerator _llmsFull;

  /// Registra as rotas no [router] shelf da aplicação.
  void mountOn(Router router) {
    router.get('/robots.txt', (Request _) async {
      return _text(
        _robots.generate(agentmapPath: ai == null ? null : AiPaths.ard),
      );
    });

    router.get('/sitemap.xml', (Request _) async {
      final routes = await registry.indexable();
      return _xml(_sitemap.generate(routes));
    });

    router.get('/llms.txt', (Request _) async {
      final routes = await registry.resolveAll();
      return _text(_llms.generate(routes));
    });

    router.get('/llms-full.txt', (Request _) async {
      final routes = await registry.resolveAll();
      return _text(_llmsFull.generate(routes));
    });

    final a = ai;
    if (a != null) _mountAi(router, a);
  }

  /// Caminhos extras (JSON/Markdown de IA) a gerar no build estático.
  Future<List<String>> aiPaths() async {
    final a = ai;
    if (a == null) return const [];
    final routes = await registry.indexable();
    return [
      AiPaths.ard,
      AiPaths.manifest,
      AiPaths.catalog,
      if (a.a2aEndpoint != null) AiPaths.agentCard,
      if (a.markdownPages) for (final r in routes) AiPaths.markdownOf(r.path),
    ];
  }

  void _mountAi(Router router, FlenxAi a) {
    router.get(AiPaths.ard, (Request _) async => _json(AiArdGenerator(config, a).generate()));
    router.get(AiPaths.manifest, (Request _) async => _json(AiManifestGenerator(config, a).generate()));
    if (a.a2aEndpoint != null) {
      router.get(AiPaths.agentCard, (Request _) async => _json(AiAgentCardGenerator(config, a).generate()));
    }
    router.get(AiPaths.catalog, (Request _) async {
      return _json(AiCatalogGenerator(config, a).generate(await registry.resolveAll()));
    });
    if (a.markdownPages) {
      // `/<rota>/index.md`: devolve o Markdown da página; outros caminhos seguem adiante.
      router.get('/<rest|.*>', (Request req) async {
        final path = '/${req.url.path}';
        if (!path.endsWith('/index.md')) return Router.routeNotFound;
        for (final r in await registry.indexable()) {
          if (AiPaths.markdownOf(r.path) == path) {
            return Response.ok(
              AiMarkdownGenerator(config).generate(r),
              headers: {'content-type': 'text/markdown; charset=utf-8'},
            );
          }
        }
        return Router.routeNotFound;
      });
    }
  }

  Response _json(String body) => Response.ok(
    body,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'access-control-allow-origin': '*',
    },
  );

  Response _xml(String body) => Response.ok(
    body,
    headers: {'content-type': 'application/xml; charset=utf-8'},
  );

  Response _text(String body) =>
      Response.ok(body, headers: {'content-type': 'text/plain; charset=utf-8'});
}
