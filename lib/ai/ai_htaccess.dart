import '../seo/models/seo_config.dart';
import 'ai_paths.dart';
import 'flenx_ai.dart';

/// Trecho de `.htaccess` (Apache/LiteSpeed) para agentes: `Link` headers,
/// `Accept: text/markdown`, tipo `.md`, charset e CORS dos manifestos.
class AiHtaccess {
  const AiHtaccess(this.seo, this.ai);

  final SeoConfig seo;
  final FlenxAi ai;

  String build() {
    final links = [
      '<${AiPaths.ard}>; rel="ard"; type="application/json"',
      '</llms.txt>; rel="describedby"; type="text/plain"',
    ].join(', ');
    return '\n# --- Agentes de IA (Flenx) ---\n'
        'AddDefaultCharset UTF-8\n'
        '<IfModule mod_mime.c>\n'
        '  AddType text/markdown .md\n'
        '  AddType application/json .json\n'
        '</IfModule>\n'
        '<IfModule mod_headers.c>\n'
        // Aspas simples por fora: o Hostinger não aceita \" literais no valor.
        "  Header always set Link '$links'\n"
        '  Header append Vary Accept\n'
        '  <FilesMatch "(ard|ai)\\.json\$|catalog\\.json\$">\n'
        '    Header set Access-Control-Allow-Origin "*"\n'
        '  </FilesMatch>\n'
        '</IfModule>\n'
        '${ai.markdownPages ? _markdownNegotiation : ''}';
  }

  // Quem envia `Accept: text/markdown` recebe o index.md da página.
  static const String _markdownNegotiation =
      '<IfModule mod_rewrite.c>\n'
      '  RewriteEngine On\n'
      '  RewriteCond %{HTTP:Accept} text/markdown [NC]\n'
      '  RewriteCond %{REQUEST_URI} !\\.[a-zA-Z0-9]+\$\n'
      '  RewriteCond %{DOCUMENT_ROOT}%{REQUEST_URI}index.md -f\n'
      '  RewriteRule ^(.*)\$ \$1index.md [L]\n'
      '</IfModule>\n';
}
