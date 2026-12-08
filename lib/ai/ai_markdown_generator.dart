import '../seo/models/route_meta.dart';
import '../seo/models/seo_config.dart';

/// Versão em Markdown de UMA página (`/<rota>/index.md`), para agentes que
/// pedem `Accept: text/markdown` ou seguem o `<link rel="alternate">`.
class AiMarkdownGenerator {
  const AiMarkdownGenerator(this.seo);

  final SeoConfig seo;

  String generate(RouteMeta r) {
    final b = StringBuffer()
      ..writeln('# ${r.title}')
      ..writeln()
      ..writeln('> ${r.description}')
      ..writeln()
      ..writeln('URL: ${seo.url(r.path)}')
      ..writeln();
    final md = r.markdown?.trim() ?? '';
    if (md.isNotEmpty) {
      b
        ..writeln(md)
        ..writeln();
    }
    if (r.faqs.isNotEmpty) {
      b
        ..writeln('## Perguntas frequentes')
        ..writeln();
      for (final f in r.faqs) {
        b
          ..writeln('### ${f.question}')
          ..writeln()
          ..writeln(f.answer)
          ..writeln();
      }
    }
    final contact = <String>[
      if (seo.telephone != null) '- **Telefone:** ${seo.telephone}',
      if (seo.email != null) '- **E-mail:** ${seo.email}',
    ];
    if (contact.isNotEmpty) {
      b
        ..writeln('## Contato')
        ..writeln()
        ..writeln(contact.join('\n'))
        ..writeln();
    }
    return b.toString();
  }
}
