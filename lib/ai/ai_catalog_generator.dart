import 'dart:convert';

import '../seo/models/route_meta.dart';
import '../seo/models/seo_config.dart';
import 'ai_catalog_item.dart';
import 'flenx_ai.dart';

/// `/ai/catalog.json`: páginas e serviços do site em JSON, sem dados de clientes.
class AiCatalogGenerator {
  const AiCatalogGenerator(this.seo, this.ai);

  final SeoConfig seo;
  final FlenxAi ai;

  /// Itens do catálogo: o configurado + as rotas indexáveis.
  List<AiCatalogItem> items(List<RouteMeta> routes) => [
    ...ai.catalog,
    for (final r in routes.where((r) => !r.noindex))
      AiCatalogItem(
        name: r.title,
        url: seo.url(r.path),
        description: r.effectiveSummary,
        keywords: r.keywords,
      ),
  ];

  String generate(List<RouteMeta> routes) {
    final data = {
      'name': seo.organizationName ?? seo.siteName,
      'url': seo.baseUrl,
      'description': seo.description,
      'contact': {
        if (seo.telephone != null) 'telefone': seo.telephone,
        if (seo.email != null) 'email': seo.email,
        if (ai.whatsappUrl != null) 'whatsapp': ai.whatsappUrl,
        if (seo.address != null)
          'endereco': {
            'rua': seo.address!.streetAddress,
            'cidade': seo.address!.addressLocality,
            if (seo.address!.addressRegion != null)
              'uf': seo.address!.addressRegion,
            'cep': seo.address!.postalCode,
            'pais': seo.address!.addressCountry,
            if (seo.address!.hasGeo)
              'coordenadas': {
                'lat': seo.address!.latitude,
                'lng': seo.address!.longitude,
              },
          },
        if ((ai.mapUrl ?? seo.mapUrl) != null) 'mapa': ai.mapUrl ?? seo.mapUrl,
      },
      'itens': [
        for (final i in items(routes))
          {
            'nome': i.name,
            'url': i.url.startsWith('http') ? i.url : seo.url(i.url),
            'descricao': i.description,
            if (i.keywords.isNotEmpty) 'palavras_chave': i.keywords,
          },
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }
}
