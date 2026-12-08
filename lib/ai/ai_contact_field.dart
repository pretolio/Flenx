/// Campo do pedido de contato exposto aos agentes (ferramenta WebMCP
/// `enviar_contato`). Vira propriedade do `inputSchema`.
class AiContactField {
  const AiContactField(
    this.name,
    this.title, {
    this.description = '',
    this.required = false,
    this.format,
    this.pattern,
    this.maxLength,
    this.examples = const [],
  });

  /// Chave enviada no JSON do POST (ex.: `nome`, `email`).
  final String name;
  final String title;
  final String description;

  /// Informe ao menos um campo `requiredAnyOf` quando nenhum for obrigatório sozinho.
  final bool required;

  /// `email`, `uri`… (JSON Schema `format`).
  final String? format;

  /// Expressão regular compatível com o modo `v` do navegador (sem `-`, `(`, `)` soltos em classes).
  final String? pattern;
  final int? maxLength;
  final List<String> examples;

  Map<String, dynamic> toSchema() => {
    'type': 'string',
    'title': title,
    if (description.isNotEmpty) 'description': description,
    if (format != null) 'format': format,
    if (pattern != null) 'pattern': pattern,
    if (maxLength != null) 'maxLength': maxLength,
    if (examples.isNotEmpty) 'examples': examples,
  };
}
