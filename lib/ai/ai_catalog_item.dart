/// Serviço/solução do catálogo para agentes de IA (`/ai/catalog.json`,
/// ferramenta WebMCP `recomendar_solucao`).
class AiCatalogItem {
  const AiCatalogItem({
    required this.name,
    required this.url,
    required this.description,
    this.keywords = const [],
  });

  final String name;

  /// URL absoluta ou caminho do site (`/servico/`).
  final String url;
  final String description;

  /// Termos que, ditos pelo usuário, indicam este item (ex.: `['ponto','jornada']`).
  final List<String> keywords;
}
