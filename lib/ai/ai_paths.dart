/// Caminhos fixos dos recursos de IA gerados pelo Flenx.
abstract final class AiPaths {
  static const ard = '/.well-known/ard.json';
  static const manifest = '/.well-known/ai.json';
  static const catalog = '/ai/catalog.json';
  static const agentCard = '/.well-known/agent-card.json';

  /// Caminho do Markdown de uma rota: `/` → `/index.md`; `/a/b/` → `/a/b/index.md`.
  static String markdownOf(String routePath) {
    var p = routePath;
    final cut = p.indexOf(RegExp(r'[?#]'));
    if (cut >= 0) p = p.substring(0, cut);
    if (!p.startsWith('/')) p = '/$p';
    if (p.endsWith('/')) return '${p}index.md';
    return '$p/index.md';
  }

  /// Se [requestPath] pede o Markdown de uma rota, devolve o caminho da rota (`/a/`).
  static String? routeOfMarkdown(String requestPath) {
    if (!requestPath.endsWith('/index.md')) return null;
    return requestPath.substring(0, requestPath.length - 'index.md'.length);
  }
}
