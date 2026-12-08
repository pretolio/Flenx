import 'dart:io';

final Map<String, ({int width, int height})?> _cache = {};

/// Lê largura × altura de `web/<src>` (JPEG, PNG, GIF, WebP e SVG). Sem
/// arquivo local ou formato desconhecido → `null`.
({int width, int height})? intrinsicImageSize(String src) {
  if (src.startsWith('http') || src.startsWith('//') || src.startsWith('data:')) {
    return null;
  }
  final path = src.split(RegExp(r'[?#]')).first;
  return _cache.putIfAbsent(path, () => _read(path));
}

({int width, int height})? _read(String path) {
  try {
    final rel = path.startsWith('/') ? path.substring(1) : path;
    for (final root in const ['web', 'build/jaspr', '.']) {
      final f = File('$root/$rel');
      if (!f.existsSync()) continue;
      final lower = rel.toLowerCase();
      if (lower.endsWith('.svg')) return _svg(f.readAsStringSync());
      final b = f.openSync();
      try {
        final head = b.readSync(65536);
        if (lower.endsWith('.png')) return _png(head);
        if (lower.endsWith('.gif')) return _gif(head);
        if (lower.endsWith('.webp')) return _webp(head);
        if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return _jpeg(head);
      } finally {
        b.closeSync();
      }
    }
  } catch (_) {}
  return null;
}

int _u16be(List<int> b, int i) => (b[i] << 8) | b[i + 1];
int _u16le(List<int> b, int i) => b[i] | (b[i + 1] << 8);
int _u32be(List<int> b, int i) =>
    (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3];

({int width, int height})? _png(List<int> b) {
  if (b.length < 24 || b[0] != 0x89 || b[1] != 0x50) return null;
  return (width: _u32be(b, 16), height: _u32be(b, 20));
}

({int width, int height})? _gif(List<int> b) {
  if (b.length < 10 || b[0] != 0x47) return null;
  return (width: _u16le(b, 6), height: _u16le(b, 8));
}

({int width, int height})? _jpeg(List<int> b) {
  if (b.length < 4 || b[0] != 0xFF || b[1] != 0xD8) return null;
  var i = 2;
  while (i + 9 < b.length) {
    if (b[i] != 0xFF) {
      i++;
      continue;
    }
    final m = b[i + 1];
    if (m == 0xFF) {
      i++;
      continue;
    }
    if (m >= 0xC0 && m <= 0xCF && m != 0xC4 && m != 0xC8 && m != 0xCC) {
      return (width: _u16be(b, i + 7), height: _u16be(b, i + 5));
    }
    i += 2 + _u16be(b, i + 2);
  }
  return null;
}

({int width, int height})? _webp(List<int> b) {
  if (b.length < 30 || b[0] != 0x52 || b[8] != 0x57) return null;
  final t = String.fromCharCodes(b.sublist(12, 16));
  if (t == 'VP8 ') return (width: _u16le(b, 26) & 0x3FFF, height: _u16le(b, 28) & 0x3FFF);
  if (t == 'VP8L') {
    final v = b[21] | (b[22] << 8) | (b[23] << 16) | (b[24] << 24);
    return (width: (v & 0x3FFF) + 1, height: ((v >> 14) & 0x3FFF) + 1);
  }
  if (t == 'VP8X') {
    return (
      width: (b[24] | (b[25] << 8) | (b[26] << 16)) + 1,
      height: (b[27] | (b[28] << 8) | (b[29] << 16)) + 1,
    );
  }
  return null;
}

({int width, int height})? _svg(String s) {
  final tag = RegExp(r'<svg\b[^>]*>', caseSensitive: false).firstMatch(s)?.group(0);
  if (tag == null) return null;
  double? attr(String n) {
    final m = RegExp('\\b$n\\s*=\\s*"([0-9.]+)(?:px)?"').firstMatch(tag);
    return m == null ? null : double.tryParse(m.group(1)!);
  }
  var w = attr('width');
  var h = attr('height');
  if (w == null || h == null) {
    final vb = RegExp(r'viewBox\s*=\s*"[^"]*?([0-9.]+)[\s,]+([0-9.]+)\s*"').firstMatch(tag);
    if (vb != null) {
      w = double.tryParse(vb.group(1)!);
      h = double.tryParse(vb.group(2)!);
    }
  }
  if (w == null || h == null || w <= 0 || h <= 0) return null;
  return (width: w.round(), height: h.round());
}
