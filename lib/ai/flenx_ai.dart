import 'ai_catalog_item.dart';
import 'ai_contact_field.dart';

/// Configuração ÚNICA dos recursos para agentes de IA. Passe em
/// `FlenxApp.run(ai: ...)`; o Flenx gera, em todo build:
///
/// - `/.well-known/ard.json` (ARD) + `<link rel="ard">` + `Agentmap:` no robots
/// - `/.well-known/ai.json` (manifesto) e `/ai/catalog.json` (catálogo)
/// - Markdown por página (`/<rota>/index.md`) e `<link rel="alternate">`
/// - WebMCP (ferramentas imperativas) + token de origin trial no `<head>`
/// - `.htaccess`: `Link` headers, `Accept: text/markdown`, tipos e charset
///
/// Tudo é opcional: só o que for informado aparece.
class FlenxAi {
  const FlenxAi({
    this.originTrialTokens = const [],
    this.webMcp = true,
    this.contactEndpoint,
    this.contactFields = const [],
    this.contactSource = 'agente-ia',
    this.whatsappUrl,
    this.mapUrl,
    this.catalog = const [],
    this.mcpUrl,
    this.agentCardUrl,
    this.a2aEndpoint,
    this.askUrl,
    this.openApiUrl,
    this.protocolDocUrl,
    this.representativeQueries = const [],
    this.markdownPages = true,
    this.ardPublisher,
  });

  /// Tokens do origin trial do WebMCP (um por origem; gere em
  /// developer.chrome.com/origintrials). Vazio = a API só existe com a flag do Chrome.
  final List<String> originTrialTokens;

  /// Registra as ferramentas WebMCP (`recomendar_solucao`, `listar_servicos_e_solucoes`,
  /// `obter_contato` e, com [contactEndpoint], `enviar_contato`).
  final bool webMcp;

  /// Endereço (relativo ao site ou absoluto) que recebe o POST JSON do contato.
  final String? contactEndpoint;

  /// Campos aceitos por [contactEndpoint].
  final List<AiContactField> contactFields;

  /// Valor enviado junto no campo `origem` (se o endpoint aceitar) — o texto
  /// da mensagem recebe o prefixo `[<contactSource>]`.
  final String contactSource;

  final String? whatsappUrl;

  /// Link do mapa (Google Maps) do endereço do [SeoConfig].
  final String? mapUrl;

  /// Serviços/soluções do site (além das rotas, que entram sozinhas).
  final List<AiCatalogItem> catalog;

  /// Servidor MCP remoto, cartão A2A, `/ask` e OpenAPI de um backend existente
  /// (ex.: o site principal). Entram no manifesto e no ARD.
  final String? mcpUrl;
  final String? agentCardUrl;

  /// Servidor A2A DO PRÓPRIO SITE (ex.: `/api/a2a.php`, gerado por
  /// [AiA2aPhpGenerator]). Quando informado, o Flenx publica o cartão em
  /// `/.well-known/agent-card.json` e o manifesto/ARD apontam para ele
  /// (no lugar de [agentCardUrl]).
  final String? a2aEndpoint;
  final String? askUrl;
  final String? openApiUrl;
  final String? protocolDocUrl;

  /// Consultas de exemplo (2 a 5) usadas nas entradas do ARD.
  final List<String> representativeQueries;

  /// Gera `index.md` de cada página indexável.
  final bool markdownPages;

  /// Identificador do publicador nos URNs do ARD (padrão: host do site).
  final String? ardPublisher;
}
