/// Ferramentas públicas para testar um site feito com o Flenx.
abstract final class FlenxCheckTools {
  /// Desempenho, acessibilidade, boas práticas, SEO e Navegação agêntica (Lighthouse).
  /// Cole a URL do site no campo.
  static const pageSpeed = 'https://pagespeed.web.dev/analysis/';

  /// Dados estruturados elegíveis a resultados avançados do Google.
  static const richResults = 'https://search.google.com/test/rich-results?hl=pt-br';

  /// Validação de qualquer JSON-LD/schema.org (inclusive tipos sem rich result).
  static const schemaValidator = 'https://validator.schema.org';

  /// Registro do token do origin trial do WebMCP (necessário para 6/6 na Navegação agêntica).
  static const originTrial =
      'https://developer.chrome.com/origintrials/#/register_trial/4163014905550602241';

  static const all = <String, String>{
    'PageSpeed Insights': pageSpeed,
    'Teste de Resultados Multimídia': richResults,
    'Schema Markup Validator': schemaValidator,
    'Token do origin trial (WebMCP)': originTrial,
  };
}
