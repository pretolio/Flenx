/// Tamanho intrínseco de imagens locais (`web/<src>`), lido no servidor.
///
/// Serve para emitir `width`/`height` no `<img>` e reservar o espaço antes do
/// carregamento (sem layout shift), sem o app informar nada. No navegador (e
/// para URLs remotas ou formatos não suportados) devolve `null`.
library;

export 'image_size_io.dart' if (dart.library.js_interop) 'image_size_stub.dart';
