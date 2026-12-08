import 'dart:convert';

import '../seo/models/seo_config.dart';
import 'ai_paths.dart';
import 'flenx_ai.dart';

/// `/.well-known/ard.json` (Agentic Resource Discovery): cada recurso vira uma
/// entrada com `urn:air:`, tipo de mídia padrão, `url` e 2 a 5 consultas de exemplo.
class AiArdGenerator {
  const AiArdGenerator(this.seo, this.ai);

  final SeoConfig seo;
  final FlenxAi ai;

  String get _publisher {
    final p = ai.ardPublisher ?? Uri.parse(seo.baseUrl).host;
    return p.replaceAll(RegExp(r'[^a-zA-Z0-9.-]'), '-');
  }

  String? get _cardUrl =>
      ai.a2aEndpoint != null ? seo.url(AiPaths.agentCard) : ai.agentCardUrl;

  List<String> _queries(List<String> own) {
    final all = [...own, ...ai.representativeQueries];
    final out = all.take(5).toList();
    while (out.length < 2) {
      out.add('informações sobre ${seo.organizationName ?? seo.siteName}');
    }
    return out;
  }

  Map<String, dynamic> _entry(
    String name,
    String display,
    String type,
    String url,
    String description,
    List<String> capabilities,
    List<String> queries,
  ) => {
    'identifier': 'urn:air:$_publisher:$name',
    'displayName': display,
    'type': type,
    'url': url,
    'description': description,
    'capabilities': capabilities,
    'representativeQueries': _queries(queries),
  };

  static String _slug(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+\$'), '');

  String generate() {
    final org = seo.organizationName ?? seo.siteName;
    final entries = [
      if (_cardUrl != null)
        _entry(
          'agent:${_slug(org)}',
          '$org (agente A2A)',
          'application/a2a-agent-card+json',
          _cardUrl!,
          'Cartão A2A do agente de $org: recomenda serviços, informa contato e, com consentimento do usuário, registra um contato comercial.',
          const ['RecomendarSolucao', 'InformarContato', 'RegistrarContato'],
          ['falar com o agente de $org', 'qual serviço de $org indicar'],
        ),
      if (ai.mcpUrl != null)
        _entry(
          'mcp-server',
          '$org MCP',
          'application/json',
          ai.mcpUrl!,
          'Servidor MCP remoto (JSON-RPC 2.0) de $org com ferramentas de recomendação, contato e envio de pedido de contato (só com autorização do usuário).',
          const ['RecomendarSolucao', 'ObterContato', 'EnviarContato'],
          ['recomendar um serviço de $org', 'enviar contato para $org'],
        ),
      if (ai.askUrl != null)
        _entry(
          'api-ask',
          '$org Ask',
          'application/json',
          ai.askUrl!,
          'Responde perguntas em linguagem natural sobre os serviços de $org em Schema.org ItemList.',
          const ['PerguntasEmLinguagemNatural'],
          ['quais serviços $org oferece', 'onde fica $org'],
        ),
      if (ai.openApiUrl != null)
        _entry(
          'api-openapi',
          '$org API (OpenAPI)',
          'application/json',
          ai.openApiUrl!,
          'Descrição OpenAPI da API de contato de $org.',
          const ['RegistrarContato'],
          ['como enviar um pedido de contato por API para $org', 'API de orçamento de $org'],
        ),
      _entry(
        'dados-catalogo',
        'Catálogo de $org',
        'application/json',
        seo.url(AiPaths.catalog),
        'Páginas, serviços e contato de $org em JSON, sem dados de clientes.',
        const ['CatalogoDeServicos'],
        ['lista de serviços de $org', 'contato e endereço de $org'],
      ),
      _entry(
        'manifesto-ai-entry',
        'Manifesto de IA de $org',
        'application/json',
        seo.url(AiPaths.manifest),
        'Manifesto que reúne as interfaces para agentes de IA de $org: llms.txt, catálogo, Markdown por página, WebMCP e demais.',
        const ['ManifestoDeAgentes'],
        ['como um agente de IA se conecta ao site de $org', 'interfaces para agentes de $org'],
      ),
    ];
    return const JsonEncoder.withIndent('  ').convert({'entries': entries});
  }
}
