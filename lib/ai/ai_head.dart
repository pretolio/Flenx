import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../seo/models/route_meta.dart';
import '../seo/models/seo_config.dart';
import 'ai_markdown_generator.dart';
import 'ai_paths.dart';
import 'ai_webmcp_script.dart';
import 'flenx_ai.dart';

/// Tags do `<head>` para agentes: origin trial do WebMCP, `rel="ard"`,
/// `rel="describedby"` (llms.txt), Markdown alternativo da página e o script WebMCP.
class AiHead {
  AiHead(this.seo, this.ai);

  final SeoConfig seo;
  final FlenxAi ai;

  List<Component> build(RouteMeta route, List<RouteMeta> allRoutes) {
    return [
      for (final t in ai.originTrialTokens)
        if (t.trim().isNotEmpty)
          Component.element(
            tag: 'meta',
            attributes: {'http-equiv': 'origin-trial', 'content': t.trim()},
          ),
      link(rel: 'ard', href: seo.url(AiPaths.ard), attributes: const {'type': 'application/json'}),
      link(rel: 'describedby', href: seo.url('/llms.txt'), attributes: const {'type': 'text/plain'}),
      if (ai.markdownPages && !route.noindex)
        link(
          rel: 'alternate',
          href: seo.url(AiPaths.markdownOf(route.path)),
          attributes: const {'type': 'text/markdown'},
        ),
      if (ai.webMcp && !route.noindex)
        Component.element(
          tag: 'script',
          children: [RawText(AiWebMcpScript(seo, ai).build(allRoutes))],
        ),
    ];
  }

  /// Markdown de [route] (para `index.md`).
  String markdownOf(RouteMeta route) => AiMarkdownGenerator(seo).generate(route);
}
