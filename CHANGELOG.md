# Changelog

## 0.6.2+1

- **chore:** remove imports redundantes do teste de IA (zero avisos de análise).

## 0.6.2

- **feat(ai):** `PhpApiGenerator.writeTo(..., ai:, seo:, notifyEmail:)` grava também o `a2a.php` quando há `FlenxAi.a2aEndpoint` — sem ferramenta manual no build. Docs esclarecem que `contactEndpoint` só informa a URL (o `leads.php` vem do `ApiEndpoint`).

## 0.6.1+1

- **docs:** o exemplo de `FlenxAi` mostra só o essencial; `mcpUrl`, `agentCardUrl`, `askUrl` e `openApiUrl` são opcionais (só para apontar a um backend de agente em outro endereço).

## 0.6.1

- **fix(lint):** os 26 avisos do pub.dev (`package:flutter/material.dart` obsoleto) — o shell/admin usa `package:material_ui/material_ui.dart`. O mínimo passa a ser Dart ^3.13 / Flutter ≥ 3.47.

## 0.6.0

- **feat(ai):** `FlenxAi` — uma única configuração (`FlenxApp.run(ai: FlenxAi(...))`) liga os recursos para agentes de IA: `/.well-known/ard.json` (ARD, validado contra o schema oficial) + `<link rel="ard">` + `Agentmap:` no `robots.txt`; `/.well-known/ai.json` (manifesto); `/ai/catalog.json`; Markdown por página (`/<rota>/index.md` + `<link rel="alternate" type="text/markdown">`); ferramentas WebMCP imperativas (`recomendar_solucao`, `listar_servicos_e_solucoes`, `obter_contato`, `enviar_contato`) com `inputSchema` tipado; meta `origin-trial` (`originTrialTokens`); e, no `.htaccess` do build estático, `Link` headers, `Accept: text/markdown`, `AddType .md` e charset. Cada projeto só informa a sua configuração (tokens, endpoint de contato, catálogo, URLs de MCP/A2A).
- **feat(ui):** `FlenxLeadForm(toolName:, toolDescription:)` e `FlenxFormField(toolDescription:)` — WebMCP declarativo (`toolname`, `tooldescription`, `toolparamdescription`).
- **fix(seo):** JSON-LD: `LocalBusiness` ganha `@id` e `image` (`defaultImage`/`logoUrl`) e aceita `SeoConfig.priceRange`; `Service.provider` referencia por `@id`, sem criar um segundo `LocalBusiness` incompleto (avisos do Teste de Rich Results).
- **docs/feat(ai):** `FlenxCheckTools` e seção "Como testar o site" (PageSpeed, Rich Results, Schema Validator) no README/AGENTS/CLAUDE, com o aviso de que o token do origin trial é necessário para 6/6.
- **fix(ui):** `FlenxFloatingButton` (WhatsApp, Telegram, Messenger) com fundos de contraste AA (≥ 4,5:1) com o texto branco.
- **fix(seo):** `llms.txt`/`llms-full.txt` não repetem o título "Sobre" quando `SeoConfig.about` já começa com um título Markdown.
- **feat(ai):** A2A 1.0 por site: `FlenxAi(a2aEndpoint: '/api/a2a.php')` publica o cartão em `/.well-known/agent-card.json` (`AiAgentCardGenerator`) e liga o ARD/manifesto a ele; `AiA2aPhpGenerator` gera o `api/a2a.php` (JSON-RPC, lê `ai/catalog.json`, registra contato só com consentimento e e-mail à equipe) para hospedagem PHP estática, no molde do `leads.php`.
- **feat(ui):** `FlenxImage` e o logo do header leem o tamanho real da imagem em `web/` (JPEG, PNG, GIF, WebP, SVG) no servidor e emitem `width`/`height` no `<img>` — o navegador reserva o espaço (sem layout shift), sem configurar nada.
- **feat(site):** `.htaccess` do build estático com cache de 1 ano também para SVG, GIF, AVIF, ícones, JS (`text/javascript`) e WOFF2.
- **fix(a11y):** o link da política no consentimento do `FlenxLeadForm` agora é sublinhado (os links dentro de texto não dependem só da cor).
- **feat(seo):** `SeoConfig(mapUrl:)` → JSON-LD `hasMap`; `RobotsTxtGenerator.generate(agentmapPath:)`.

## 0.5.1

- **fix(lint):** corrige avisos de análise estática do pub.dev (comentário de biblioteca solto em `flenx_pdf_models.dart` e `<veículo>` interpretado como HTML em `GooglePreferredSource`).

## 0.5.0

- **feat(site):** `GooglePreferredSource` — botão "Adicione o <veículo> como fonte preferencial no Google" (popup do Google), por `publicationId` ou por `domain`. No blog: `FlenxApp.run(blogPreferredSource: ...)` exibe o botão em cada post (`BlogPostPage`/`Blog.pageFor` ganham `preferredSource`).

- **feat(ui):** `FlenxButton(trackEvent:)` — dispara `flenx.track(evento)` no clique.

- **feat(ui):** `FlenxLeadForm` ganha `extraData` (valores fixos no POST), `pagePathKey` (envia o caminho da página) e `successRedirect` (redireciona após o envio com sucesso).

- **feat(seo):** `SeoConfig(trailingSlash: true)` — canonical, `og:url`, sitemap, JSON-LD e `llms.txt` passam a usar `/pagina/` (com barra final). Para hospedagem estática que serve `pasta/index.html` e redireciona `/pagina` → `/pagina/`: antes o canonical e o sitemap apontavam para uma URL que dava 301. Arquivos (`.png`, `.xml`, `.txt`) e a raiz não mudam; o padrão continua `false` (nada muda para quem não ligar).

## 0.4.1

- **fix(pub.dev/dartdoc):** renomeia `lib/docs/` → `lib/documents/` (o nome `docs` dentro de `lib/` fazia a descoberta de bibliotecas do dartdoc/pana falhar — "unable to locate the input directory at 'lib/docs'" — deixando a análise do pub.dev incompleta). API pública inalterada (mesmos símbolos exportados por `package:flenx/app.dart`).

## 0.4.0

### Marketing e medição (novo — `package:flenx/app.dart`)
- **`FlenxTracking`** — ligue pixels e analytics só passando os IDs (nada fica fixo):
  `Ga4`, `GoogleAds`, `MetaPixel`, `BingUet`, `LinkedInInsight`, `FirebasePush` e
  `CustomPixel` (para qualquer outro pixel, sem alterar a lib).
- **`flenx.track('Lead')`** — um comando avisa TODOS os pixels de uma vez.
  Eventos prontos: WhatsApp → `Contact`, `FlenxLeadForm` → `Lead`, `FlenxViewEvent`
  → `ViewContent`.
- **`FlenxConsent`** — banner de cookies (LGPD) com Google Consent Mode: os pixels
  só disparam depois do aceite.
- **`FlenxLeadForm`** agora envia o lead por `postUrl` (Brevo/HubSpot/webhook) além
  do mailto, com checkbox de consentimento opcional. Textos dos alertas configuráveis.

### SEO
- **`FlenxFaq`** — seção de perguntas & respostas visível (sem JS); combine com
  `RouteMeta.faqs` para o rich result FAQPage.
- **`RouteMeta.services`** (`SeoService`) → JSON-LD `Service` (ajuda a aparecer em
  buscas por IA / GEO).
- **`SeoConfig`**: `googleSiteVerification` / `bingSiteVerification` (metas do Search
  Console) e `ratingValue` / `reviewCount` (JSON-LD `AggregateRating` — estrelas).

### Acessibilidade / tema
- Cor do "eyebrow" das seções agora escurece automaticamente para passar no contraste
  WCAG **considerando o fundo real** da seção (não só o branco).
- Componentes usam tokens da paleta (`var(--token)`) em vez de cinzas fixos — qualquer
  projeto re-tematiza sobrescrevendo os tokens.

## 0.3.4

### PDF (`package:flenx/pdf.dart`)
- **Novo módulo de PDF on-brand** — `FlenxPdf.build(FlenxPdfDoc)` monta documentos
  A4 a partir de blocos tipados: `FlenxPdfCover`, `FlenxPdfChecklist`,
  `FlenxPdfSpotlight`, `FlenxPdfSteps`, `FlenxPdfCompare`, `FlenxPdfCombo`,
  `FlenxPdfText`, `FlenxPdfContact` e `FlenxPdfTable`, com paleta/logo por
  `FlenxPdfBrand`. Sem HTML — tudo em Dart.
- **`FlenxCardPdf`** — cartão de visita em PDF (frente/verso, 85×55 mm com sangria,
  QR code) no padrão da marca.
- **Rodapé configurável por marca** — `FlenxPdfBrand.footerText` / `footerSite`
  (antes o rodapé era fixo). Sem quebra de API (ambos opcionais).
- **Papel timbrado preserva a proporção do logo** (`FittedBox`) — logos largos não
  são mais distorcidos.

### UI
- **`FlenxPromo`**: liga/desliga manual via `enabled`, além do agendamento por
  `start`/`end`. Padrão `enabled: true` (sem quebra de API).

## 0.3.3

- `FlenxFloatingButton`: novos parâmetros `pulse` (animação de anel/pulso para
  chamar atenção, com elevação no hover) e `pulseColor`. Respeita
  `prefers-reduced-motion`. Sem quebra de API (padrão `pulse: false`).

## 0.3.2

- **Compatibilidade com a plataforma Web**: `package:flenx/flenx.dart` não puxa
  mais `dart:io`. As partes que dependem do servidor usam imports condicionais —
  no navegador viram stubs que lançam `UnsupportedError`:
  `BlogRepository`, `BlogScaffold`, `JsonlDbExecutor`, `PhpApiGenerator` e
  `FileLeadStore`. `DbConfig` e os canais FCM/Twilio agora leem variáveis de
  ambiente por um helper multiplataforma (`platformEnv`), vazio no navegador.
  Nenhuma mudança de API no servidor.

## 0.3.1

- `SiteHeader` mobile: o menu agora abre como **drawer lateral direito** (desliza
  da direita, com backdrop escuro que fecha ao tocar fora) e o hambúrguer fica
  encostado à direita do header. Antes o menu caía como painel de largura total.

## 0.3.0

### Deploy / geração estática
- **`jaspr build` em `mode: static` agora funciona** — a flenx passou a reportar
  todas as suas rotas ao proxy do `jaspr_cli` no modo generate (`ServerApp.requestRouteGeneration`).
  Antes o build travava em "Starting server app..." porque a flenx usa servidor
  próprio (shelf) e não a `ServerApp` do jaspr, então nenhuma rota era reportada.
- **SEO + 404 gerados automaticamente no build estático, sem config**: o build
  agora emite `robots.txt`, `sitemap.xml`, `llms.txt`, `llms-full.txt` e `404.html`
  direto na saída (a flenx reporta esses paths e serve `/404.html` com status 200).

### UI / só-Dart (sem HTML/CSS no app)
- **`FlenxHeroCover`** — hero de tela cheia com imagem de fundo (Ken Burns), logo
  flutuando e conteúdo animado, 100% via parâmetros (o CSS fica dentro do componente).
- **`FlenxFloatingButton`** — botão flutuante genérico para qualquer chat/ação
  (presets `.whatsapp`/`.telegram`/`.messenger` + configurável: ícone, cor, canto).
- **`FlenxApp.run(floatingButtons:)`** — botões flutuantes globais (todas as páginas).
- **`FlenxApp.run(globalScripts:)`** — injeta `<script src defer>` global (ex.: analytics).
- **`SiteBrand(logoHeight:)`** — altura do logo no header sem escrever CSS.
- **`FlenxStyle` + `globalStyles: List<FlenxStyle>`** — estilo global no padrão Flutter:
  seletor + props tipadas (`Color`, `EdgeInsets`, `FontWeight`, `TextAlign`, `double` em px),
  ex.: `FlenxStyle('h1', color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)`.
  A flenx converte em CSS. **`rawGlobalStyles: List<String>`** é o escape hatch de CSS puro
  (aceita até o conteúdo de um arquivo `.css`).

### Tema / marca
- **`FlenxApp.run(primaryColor:, primaryColorDark:)`** — define os tokens CSS
  `--primary`/`--primary-dark` (usados por botões, links e destaques) sem precisar
  escrever CSS.
- **`FlenxApp.run(faviconUrl:, appleTouchIconUrl:)`** — emite `<link rel="icon">` e
  `<link rel="apple-touch-icon">` no `<head>`.

### SEO
- **`SeoConfig(defaultImage:)`** — `og:image`/`twitter:image` padrão para todas as
  páginas quando a rota não define `RouteMeta.image` (cai para `logoUrl` se ausente).

### Acessibilidade
- **`FlenxPage` agora emite um landmark `<main>`** — o conteúdo fica dentro de
  `<main>`, com header/footer (SiteHeader/FlenxFooter) fora, preservando os
  landmarks banner/contentinfo no topo. Corrige o aviso "documento sem main".

### DX
- `package:flenx/app.dart` agora re-exporta `css`, `Styles` e `StyleRule` — dá para
  customizar `globalStyles` (ex.: `css.keyframes(...)`) sem importar jaspr direto.

## 0.2.0

### Novos componentes
- **FlenxAnimated** — scroll-reveal com IntersectionObserver (fadeIn, slideUp, slideDown, slideLeft, slideRight, zoomIn, pulse, bounce, float, spin)
- **FlenxAnimation** — enum de animações para todos os componentes
- **FlenxHeroSplit** — hero duas colunas (texto + imagem); no mobile a imagem vira fundo desfocado
- **FlenxSvg** — exibe SVG externo (`<img>`) ou inline (sem HTML/CSS)
- **FlenxLottie** — animação Lottie via CDN com fila de inicialização
- **FlenxRive** — animação Rive via CDN com fila de inicialização
- **FlenxAudioPlayer** — player de áudio inline (faixa ou rádio ao vivo)
- **FlenxAudioPlayerFloat** — player flutuante fixo no bottom (rádio / podcast)
- **FlenxAccordion / FlenxAccordionItem** — acordeão FAQ puro CSS
- **FlenxBanner** — banner de anúncio/alerta com ícone e dismiss
- **FlenxAlert** — alerta inline com variantes (info, success, warning, error)
- **FlenxSpacer** — espaçamento vertical explícito

### Animações em componentes existentes
- `FlenxColumn`, `FlenxGrid` — parâmetro `animation` com stagger automático nos filhos
- `FlenxCard`, `FlenxHeading`, `FlenxText`, `FlenxButton`, `FlenxSection` — parâmetro `animation`
- `FeaturesSection`, `FlenxSteps` — parâmetro `animate: bool`

### Background image
- `FlenxSection` e `FlenxCard` — parâmetros `backgroundImage` e `backgroundImageOpacity`

### Sistema de temas (CSS custom properties)
- `FlenxPage` — novos parâmetros `primaryColor`, `primaryDarkColor`, `secondaryColor`; injeta `:root { --primary: X; --primary-d: Y; }` para que **todos** os componentes usem a cor da marca automaticamente
- `site_header_styles` — `.login-btn`, `.brand`, `.nav-link:hover` e dropdown usam `var(--primary)` / `var(--primary-d)`
- `FlenxButton` — default via `var(--primary, fallback)`; aceita `color` para sobrescrever por instância
- `FeaturesSection` e `FlenxSteps` — eyebrow/badge via `var(--primary, fallback)`

### SEO / GEO / AEO
- `SeoConfig` — novos campos: `telephone`, `email`, `address: SeoAddress?`, `about: String?`
- `SeoAddress` — endereço físico (PostalAddress + GeoCoordinates para schema.org)
- `JsonLdGenerator` — emite `@type: LocalBusiness` (com endereço, telefone, geo) quando `address` está presente
- `LlmsTxtGenerator` e `LlmsFullGenerator` — injetam bloco de contato/endereço e `about` no topo do `/llms.txt` e `/llms-full.txt`

### Kit de e-commerce (loja estilo marketplace)
- **FlenxStoreShell** — raiz da loja: header (logo, CEP, busca, conta/desejos/carrinho), nav de categorias, promo e rodapé
- **FlenxHeroCarousel / FlenxHeroSlide** — hero em carrossel com fade automático, imagem de fundo e indicadores clicáveis
- **FlenxHeroBanner** — banner de destaque único (eyebrow, título, preço, CTA)
- **FlenxProductCard** — card de produto (foto/emoji, selo, marca, preços, parcelas, comprar)
- **FlenxProductShelf** — prateleira com contador regressivo ao vivo e carrossel horizontal com auto-avanço
- **FlenxProductGrid** — grade de catálogo
- **FlenxProductDetail** — página de detalhe (trilha, foto, preços, descrição, CTAs)
- **FlenxPricePills / FlenxBrandStrip / FlenxBenefitsBar** — faixas de preço, marcas e benefícios
- Modelos: `FlenxPricePill`, `FlenxBrandItem`, `FlenxBenefit`, `FlenxHeroSlide`

### Blocos de portal de notícias (estilo G1)
- **FlenxNewsHeader** — cabeçalho de portal com editorias e indicador AO VIVO
- **FlenxNewsHighlight** — manchete principal (imagem 16:9, chapéu, linha-fina, autor · data)
- **FlenxNewsCard** — cartão de notícia
- **FlenxNewsSectionTitle** — título de editoria
- **FlenxMostRead** — bloco "Mais lidas" numerado
- **FlenxSidebarLayout** — layout de duas colunas (conteúdo + sidebar)

## 0.1.1

- README reformulado: logo, badges, links (pub.dev, showcase, exemplos) e
  seção de **build e deploy** (servidor SSR, site estático e API PHP).
- Sem mudanças de código.

## 0.1.0

- Primeira versão pública do **Flenx**.
- SSR em Flutter/Dart (jaspr) com kit de UI em Dart (sem HTML/CSS).
- Blog com fontes em Markdown e/ou banco de dados, editor de posts estilo G1.
- SEO/GEO/AEO automáticos: sitemap, robots, llms.txt e JSON-LD.
- Admin reutilizável (ilha Flutter): CRUD genérico, permissões por papel,
  editor de conteúdo e edição da tela inicial.
- APIs declarativas (runtime Dart/shelf ou geração de PHP) e banco plugável
  (JSONL, MySQL, Supabase, Firebase, REST).
