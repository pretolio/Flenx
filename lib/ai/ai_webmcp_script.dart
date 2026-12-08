import 'dart:convert';

import '../seo/models/route_meta.dart';
import '../seo/models/seo_config.dart';
import 'ai_catalog_generator.dart';
import 'flenx_ai.dart';

/// Script WebMCP (ferramentas imperativas para agentes no navegador), gerado
/// a partir do [SeoConfig] e do [FlenxAi]. Usa `document.modelContext` (com
/// fallback para `navigator.modelContext`); sem suporte no navegador, não faz nada.
class AiWebMcpScript {
  const AiWebMcpScript(this.seo, this.ai);

  final SeoConfig seo;
  final FlenxAi ai;

  String build(List<RouteMeta> routes) {
    final org = seo.organizationName ?? seo.siteName;
    final addr = seo.address;
    final items = AiCatalogGenerator(seo, ai).items(routes);
    final data = {
      'org': org,
      'site': seo.baseUrl,
      'catalog': [
        for (final i in items)
          {
            'n': i.name,
            'u': i.url.startsWith('http') ? i.url : seo.url(i.url),
            'd': i.description,
            'k': i.keywords,
          },
      ],
      'contact': {
        if (seo.email != null) 'email': seo.email,
        if (seo.telephone != null) 'telefone': seo.telephone,
        if (ai.whatsappUrl != null) 'whatsapp_link': ai.whatsappUrl,
        if (addr != null)
          'endereco':
              '${addr.streetAddress}, ${addr.addressLocality}${addr.addressRegion != null ? ' - ${addr.addressRegion}' : ''}, ${addr.postalCode}',
        if (addr != null && addr.hasGeo)
          'coordenadas': {'lat': addr.latitude, 'lng': addr.longitude},
        if ((ai.mapUrl ?? seo.mapUrl) != null) 'mapa': ai.mapUrl ?? seo.mapUrl,
      },
      'endpoint': ai.contactEndpoint,
      'source': ai.contactSource,
      'fields': {for (final f in ai.contactFields) f.name: f.toSchema()},
      'required': [
        for (final f in ai.contactFields.where((f) => f.required)) f.name,
      ],
      'desc': {
        'recomendar':
            'Recomenda o serviço ou a página de $org mais adequada a uma necessidade descrita em texto livre, com link e próximo passo.',
        'listar':
            'Lista os serviços e as páginas de $org com link e descrição, em Markdown.',
        'contato':
            'Retorna os canais de contato de $org: e-mail, telefone, endereço, coordenadas e mapa quando houver.',
        'enviar':
            'Envia um pedido de contato à equipe de $org em nome do usuário. Use somente com autorização explícita do usuário para compartilhar esses dados.',
      },
    };
    final json = jsonEncode(data).replaceAll('</', r'<\/');
    return '''
(function(){
  var mc=document.modelContext||navigator.modelContext;
  if(!mc||typeof mc.registerTool!=='function')return;
  var D=$json;
  function txt(o){return{content:[{type:'text',text:typeof o==='string'?o:JSON.stringify(o)}]};}
  function norm(s){return String(s||'').toLowerCase().normalize('NFD').replace(/[\\u0300-\\u036f]/g,'');}
  function recomendar(q){
    var n=norm(q),best=null,bs=0;
    D.catalog.forEach(function(i){
      var s=0;i.k.forEach(function(k){if(k&&n.indexOf(norm(k))>=0)s+=2;});
      norm(i.n).split(/\\W+/).forEach(function(w){if(w.length>3&&n.indexOf(w)>=0)s+=1;});
      if(s>bs){bs=s;best=i;}
    });
    if(!best)best=D.catalog[0];
    return best?{recomendacao:best.n,link:best.u,descricao:best.d,proximo_passo:'Posso registrar o contato do usuário (enviar_contato, com autorização) ou ele pode usar o formulário da página.'}:{recomendacao:D.org,link:D.site};
  }
  var tools=[
    {name:'recomendar_solucao',description:D.desc.recomendar,
      inputSchema:{type:'object',title:'Necessidade do usuário',additionalProperties:false,properties:{necessidade:{type:'string',title:'Necessidade',description:'O que o usuário precisa, em texto livre e em português',minLength:3,maxLength:500}},required:['necessidade']},
      annotations:{readOnlyHint:true},
      execute:function(a){return txt(recomendar(a&&a.necessidade));}},
    {name:'listar_servicos_e_solucoes',description:D.desc.listar,
      inputSchema:{type:'object',additionalProperties:false,properties:{}},
      annotations:{readOnlyHint:true},
      execute:function(){return fetch('/llms.txt').then(function(r){return r.text();}).then(txt);}},
    {name:'obter_contato',description:D.desc.contato,
      inputSchema:{type:'object',additionalProperties:false,properties:{}},
      annotations:{readOnlyHint:true},
      execute:function(){return txt(D.contact);}}
  ];
  if(D.endpoint&&D.required.length){
    tools.push({name:'enviar_contato',description:D.desc.enviar,
      inputSchema:{type:'object',title:'Pedido de contato',additionalProperties:false,properties:D.fields,required:D.required},
      annotations:{consequentialHint:true},
      execute:function(a){
        a=a||{};var body={};
        Object.keys(D.fields).forEach(function(k){if(a[k])body[k]=String(a[k]);});
        for(var i=0;i<D.required.length;i++){if(!body[D.required[i]])return txt({ok:false,erro:'Campo obrigatório: '+D.required[i]});}
        body.origem=D.source+':'+location.host;body.pagina=location.pathname;
        return fetch(D.endpoint,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)})
          .then(function(r){return r.json().catch(function(){return{ok:r.ok};});})
          .then(function(res){if(window.flenx&&flenx.track)flenx.track('Lead',{origem:D.source});return txt({ok:!!res.ok,erro:res.error||undefined,whatsapp_link:D.contact.whatsapp_link});});
      }});
  }
  tools.forEach(function(t){try{var r=mc.registerTool(t);if(r&&typeof r.catch==='function')r.catch(function(){});}catch(e){}});
})();''';
  }
}
