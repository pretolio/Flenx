import 'dart:convert';

import '../seo/models/seo_config.dart';
import 'ai_paths.dart';
import 'flenx_ai.dart';

/// `/.well-known/ai.json`: manifesto que reúne, num só lugar, tudo que um
/// agente pode usar neste site.
class AiManifestGenerator {
  const AiManifestGenerator(this.seo, this.ai);

  final SeoConfig seo;
  final FlenxAi ai;

  String generate() {
    final interfaces = <String, dynamic>{
      'llms_txt': seo.url('/llms.txt'),
      'llms_full': seo.url('/llms-full.txt'),
      'catalog': seo.url(AiPaths.catalog),
      'ard': seo.url(AiPaths.ard),
      if (ai.markdownPages)
        'markdown_por_pagina': 'Acrescente index.md ao caminho da página ou envie Accept: text/markdown',
      if (ai.webMcp)
        'webmcp': {
          'tools': [
            'recomendar_solucao',
            'listar_servicos_e_solucoes',
            'obter_contato',
            if (ai.contactEndpoint != null) 'enviar_contato',
          ],
        },
      if (ai.mcpUrl != null) 'mcp': ai.mcpUrl,
      if (ai.a2aEndpoint != null)
        'a2a': {
          'agent_card': seo.url(AiPaths.agentCard),
          'endpoint': seo.url(ai.a2aEndpoint!),
          'protocol_version': '1.0',
        }
      else if (ai.agentCardUrl != null)
        'a2a': {'agent_card': ai.agentCardUrl},
      if (ai.askUrl != null) 'ask': ai.askUrl,
      if (ai.openApiUrl != null) 'openapi': ai.openApiUrl,
    };
    final data = {
      'name': seo.organizationName ?? seo.siteName,
      'url': seo.baseUrl,
      'description': seo.description,
      'language': seo.defaultLocale.replaceAll('_', '-'),
      'interfaces': interfaces,
      if (ai.protocolDocUrl != null) 'documentation': ai.protocolDocUrl,
      'policy': {
        'consent': 'Só envie dados pessoais (nome, e-mail, telefone) com autorização explícita do usuário.',
      },
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }
}
