import 'dart:convert';

import '../seo/models/seo_config.dart';
import 'flenx_ai.dart';

/// `/.well-known/agent-card.json`: cartão A2A 1.0 do agente do próprio site
/// (servidor em [FlenxAi.a2aEndpoint]).
class AiAgentCardGenerator {
  const AiAgentCardGenerator(this.seo, this.ai);

  final SeoConfig seo;
  final FlenxAi ai;

  String generate({String version = '1.0.0'}) {
    final org = seo.organizationName ?? seo.siteName;
    final end = seo.address;
    final card = {
      'name': org,
      'description':
          '${seo.description} Indica o serviço certo para uma necessidade, informa contato e endereço e, com autorização do usuário, registra um pedido de contato.',
      'supportedInterfaces': [
        {
          'url': seo.url(ai.a2aEndpoint!),
          'protocolBinding': 'JSONRPC',
          'protocolVersion': '1.0',
        },
      ],
      'provider': {'organization': org, 'url': seo.baseUrl},
      if (seo.logoUrl != null) 'iconUrl': seo.url(seo.logoUrl!),
      'version': version,
      if (ai.protocolDocUrl != null) 'documentationUrl': ai.protocolDocUrl,
      'capabilities': {
        'streaming': false,
        'pushNotifications': false,
        'extendedAgentCard': false,
      },
      'defaultInputModes': ['text/plain', 'application/json'],
      'defaultOutputModes': ['text/plain', 'application/json'],
      'skills': [
        {
          'id': 'recomendar-solucao',
          'name': 'Recomendar serviço ou solução',
          'description':
              'Recebe uma necessidade em texto livre e devolve o serviço ou a página de $org mais adequada, com link e próximo passo.',
          'tags': ['recomendação', 'serviços', org.toLowerCase()],
          'examples': [
            if (ai.representativeQueries.isNotEmpty) ai.representativeQueries.first,
            'qual serviço de $org serve para a minha empresa',
          ],
          'inputModes': ['text/plain'],
          'outputModes': ['text/plain', 'application/json'],
        },
        {
          'id': 'informar-contato-e-endereco',
          'name': 'Informar contato e endereço',
          'description':
              'Informa WhatsApp, e-mail${end != null ? ', endereço da sede (${end.streetAddress}, ${end.addressLocality}${end.addressRegion != null ? ' - ${end.addressRegion}' : ''})' : ''} e link do mapa.',
          'tags': ['contato', 'endereço', 'localização'],
          'examples': ['qual o endereço de $org', 'como falo com $org'],
          'inputModes': ['text/plain'],
          'outputModes': ['text/plain', 'application/json'],
        },
        {
          'id': 'listar-servicos',
          'name': 'Listar serviços e páginas',
          'description': 'Devolve em Markdown os serviços e páginas do site com link e descrição.',
          'tags': ['catálogo', 'serviços'],
          'examples': ['quais serviços $org oferece'],
          'inputModes': ['text/plain'],
          'outputModes': ['text/plain'],
        },
        {
          'id': 'registrar-contato',
          'name': 'Registrar contato comercial',
          'description':
              'Registra um pedido de contato para a equipe. Exige uma parte de dados com acao "registrar_contato", consentimento true (autorização explícita do usuário), nome e ao menos e-mail ou telefone. Limite de 10 por hora por IP.',
          'tags': ['contato', 'lead', 'orçamento'],
          'examples': [
            '{"acao":"registrar_contato","consentimento":true,"nome":"Maria","email":"maria@empresa.com.br","mensagem":"Quero um orçamento"}',
          ],
          'inputModes': ['application/json'],
          'outputModes': ['text/plain', 'application/json'],
        },
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(card);
  }
}
