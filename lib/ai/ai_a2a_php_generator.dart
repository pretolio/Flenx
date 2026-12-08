/// Gera o `api/a2a.php`: servidor A2A 1.0 (JSON-RPC 2.0) para hospedagem PHP
/// estática, no mesmo molde do `leads.php`. Não tem conteúdo próprio: lê o
/// `../ai/catalog.json` do site (gerado pelo Flenx) para recomendar serviços,
/// informar contato e endereço. Registrar contato exige consentimento e envia
/// e-mail à equipe (`notifyEmail`). Sem streaming, push nem tarefas guardadas.
class AiA2aPhpGenerator {
  const AiA2aPhpGenerator({
    required this.siteUrl,
    required this.organization,
    required this.notifyEmail,
  });

  /// URL do site (`https://software.exemplo.com.br`), sem barra final.
  final String siteUrl;
  final String organization;
  final String notifyEmail;

  String generate() => _template
      .replaceAll('__SITE__', _q(siteUrl))
      .replaceAll('__ORG__', _q(organization))
      .replaceAll('__NOTIFY__', _q(notifyEmail));

  static String _q(String s) => s.replaceAll(r'\', r'\\').replaceAll("'", r"\'");

  static const String _template = r'''<?php
// Gerado pelo Flenx — servidor A2A 1.0 (JSON-RPC). Lê ../ai/catalog.json. Não edite.
const FX_SITE = '__SITE__';
const FX_ORG = '__ORG__';
const FX_NOTIFY = '__NOTIFY__';

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, A2A-Version, A2A-Extensions');
header('Cache-Control: no-store');
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') { http_response_code(204); exit; }
header('Content-Type: application/json; charset=utf-8');
if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
  http_response_code(405);
  echo json_encode(['error' => 'Use POST com JSON-RPC 2.0. Cartão do agente: ' . FX_SITE . '/.well-known/agent-card.json'], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
  exit;
}

function fx_out($o) { echo json_encode($o, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES); exit; }
function fx_err($id, $code, $msg, $reason = null, $meta = []) {
  $e = ['code' => $code, 'message' => $msg];
  if ($reason) $e['data'] = [['@type' => 'type.googleapis.com/google.rpc.ErrorInfo', 'reason' => $reason, 'domain' => 'a2a-protocol.org', 'metadata' => (object)$meta]];
  fx_out(['jsonrpc' => '2.0', 'id' => $id, 'error' => $e]);
}
function fx_uuid() { $d = random_bytes(16); $d[6] = chr(ord($d[6]) & 0x0f | 0x40); $d[8] = chr(ord($d[8]) & 0x3f | 0x80); return vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex($d), 4)); }
function fx_msg($ctx, $text, $data = null) {
  $parts = [['text' => $text, 'mediaType' => 'text/plain']];
  if ($data !== null) $parts[] = ['data' => $data, 'mediaType' => 'application/json'];
  return ['message' => ['messageId' => fx_uuid(), 'contextId' => $ctx, 'role' => 'ROLE_AGENT', 'parts' => $parts]];
}
function fx_norm($s) {
  return strtr(mb_strtolower((string)$s, 'UTF-8'), ['á'=>'a','à'=>'a','â'=>'a','ã'=>'a','ä'=>'a','é'=>'e','è'=>'e','ê'=>'e','ë'=>'e','í'=>'i','ì'=>'i','î'=>'i','ï'=>'i','ó'=>'o','ò'=>'o','ô'=>'o','õ'=>'o','ö'=>'o','ú'=>'u','ù'=>'u','û'=>'u','ü'=>'u','ç'=>'c']);
}
function fx_catalog() {
  $f = __DIR__ . '/../ai/catalog.json';
  $j = is_file($f) ? json_decode(file_get_contents($f), true) : null;
  return is_array($j) ? $j : ['itens' => [], 'contact' => []];
}
function fx_recommend($q, $cat) {
  $n = fx_norm($q); $best = null; $bs = -1;
  foreach (($cat['itens'] ?? []) as $i) {
    $s = 0;
    foreach (($i['palavras_chave'] ?? []) as $k) { $k = fx_norm($k); if ($k !== '' && strpos($n, $k) !== false) $s += 2; }
    foreach (preg_split('/\W+/u', fx_norm($i['nome'] ?? '')) as $w) { if (mb_strlen($w) > 3 && strpos($n, $w) !== false) $s += 1; }
    if ($s > $bs) { $bs = $s; $best = $i; }
  }
  return $best;
}
function fx_rate_ok() {
  $ip = $_SERVER['REMOTE_ADDR'] ?? 'x';
  $f = sys_get_temp_dir() . '/fx_a2a_' . md5($ip) . '.json';
  $now = time(); $h = [];
  if (is_file($f)) { $j = json_decode(@file_get_contents($f), true); if (is_array($j)) $h = array_values(array_filter($j, function ($t) use ($now) { return $t > $now - 3600; })); }
  if (count($h) >= 10) return false;
  $h[] = $now; @file_put_contents($f, json_encode($h));
  return true;
}

$req = json_decode(file_get_contents('php://input'), true);
if (!is_array($req) || (function_exists('array_is_list') && array_is_list($req))) fx_out(['jsonrpc' => '2.0', 'id' => null, 'error' => ['code' => -32700, 'message' => 'Invalid JSON payload']]);
$id = $req['id'] ?? null;
if (($req['jsonrpc'] ?? '') !== '2.0' || !isset($req['method'])) fx_out(['jsonrpc' => '2.0', 'id' => $id, 'error' => ['code' => -32600, 'message' => 'Request payload validation error']]);
$ver = trim((string)($_SERVER['HTTP_A2A_VERSION'] ?? ''));
if ($ver !== '' && !preg_match('/^(0\.3|1\.\d+)/', $ver)) fx_err($id, -32009, 'Version not supported', 'VERSION_NOT_SUPPORTED', ['requested' => $ver, 'supported' => '0.3, 1.0']);

$alias = ['message/send' => 'SendMessage', 'tasks/get' => 'GetTask', 'tasks/cancel' => 'CancelTask', 'message/stream' => 'SendStreamingMessage', 'tasks/resubscribe' => 'SubscribeToTask'];
$method = $alias[$req['method']] ?? $req['method'];

switch ($method) {
  case 'SendMessage':
    $msg = $req['params']['message'] ?? null;
    if (!is_array($msg) || empty($msg['parts']) || !is_array($msg['parts'])) {
      fx_out(['jsonrpc' => '2.0', 'id' => $id, 'error' => ['code' => -32602, 'message' => 'Invalid parameters', 'data' => [['@type' => 'type.googleapis.com/google.rpc.BadRequest', 'fieldViolations' => [['field' => 'message.parts', 'description' => 'At least one part is required']]]]]]);
    }
    $ctx = (string)($msg['contextId'] ?? '') ?: fx_uuid();
    $texto = ''; $dados = null;
    foreach ($msg['parts'] as $pt) {
      if (isset($pt['text'])) $texto .= ' ' . (string)$pt['text'];
      elseif (isset($pt['data']) && is_array($pt['data'])) $dados = $pt['data'];
    }
    $texto = trim(mb_substr($texto, 0, 500));
    $cat = fx_catalog(); $ct = $cat['contact'] ?? [];

    if ($dados !== null && ($dados['acao'] ?? '') === 'registrar_contato') {
      if (empty($dados['consentimento'])) {
        fx_out(['jsonrpc' => '2.0', 'id' => $id, 'result' => fx_msg($ctx, 'Para registrar um contato preciso da autorização explícita do usuário. Reenvie os dados com "consentimento": true, depois de confirmar com o usuário que ele quer compartilhar nome, e-mail ou telefone com ' . FX_ORG . '.', ['necessario' => ['acao' => 'registrar_contato', 'consentimento' => true, 'nome' => '', 'email' => '', 'telefone' => '', 'empresa' => '', 'mensagem' => '']])]);
      }
      $nome = trim(mb_substr((string)($dados['nome'] ?? ''), 0, 150));
      $email = trim(mb_substr((string)($dados['email'] ?? ''), 0, 255));
      $tel = mb_substr(preg_replace('/\D/', '', (string)($dados['telefone'] ?? $dados['whatsapp'] ?? '')), 0, 20);
      $emp = trim(mb_substr((string)($dados['empresa'] ?? ''), 0, 150));
      $mens = trim(mb_substr((string)($dados['mensagem'] ?? ''), 0, 1000));
      if ($nome === '' || ($email === '' && $tel === '')) fx_out(['jsonrpc' => '2.0', 'id' => $id, 'result' => fx_msg($ctx, 'Informe o nome e ao menos e-mail ou telefone.', ['ok' => false])]);
      if ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) fx_out(['jsonrpc' => '2.0', 'id' => $id, 'result' => fx_msg($ctx, 'E-mail inválido.', ['ok' => false])]);
      if (!fx_rate_ok()) fx_out(['jsonrpc' => '2.0', 'id' => $id, 'result' => fx_msg($ctx, 'Limite de pedidos por hora atingido. Tente mais tarde ou use o WhatsApp.', ['ok' => false])]);
      $host = preg_replace('/^www\./', '', $_SERVER['HTTP_HOST'] ?? 'localhost');
      $h = 'From: ' . FX_ORG . ' <nao-responder@' . $host . ">\r\nContent-Type: text/plain; charset=UTF-8";
      if ($email !== '') $h .= "\r\nReply-To: " . $email;
      @mail(FX_NOTIFY, '=?UTF-8?B?' . base64_encode('Novo contato via agente de IA (A2A) — ' . $host) . '?=', "Nome: $nome\nEmpresa: $emp\nE-mail: $email\nWhatsApp: $tel\nMensagem: $mens\nOrigem: agente de IA (A2A) em $host", $h);
      fx_out(['jsonrpc' => '2.0', 'id' => $id, 'result' => fx_msg($ctx, 'Contato registrado. A equipe de ' . FX_ORG . ' responde em horário comercial.', ['ok' => true, 'whatsapp_link' => $ct['whatsapp'] ?? null])]);
    }

    $n = fx_norm($texto);
    if (preg_match('/endere|onde fica|onde est|localiza|telefone|whatsapp|e-?mail|contato|falar com/', $n)) {
      $end = $ct['endereco'] ?? null;
      $lin = [];
      if (!empty($ct['whatsapp'])) $lin[] = 'WhatsApp ' . $ct['whatsapp'];
      if (!empty($ct['telefone'])) $lin[] = 'telefone ' . $ct['telefone'];
      if (!empty($ct['email'])) $lin[] = 'e-mail ' . $ct['email'];
      if (is_array($end)) $lin[] = 'endereço ' . implode(', ', array_filter([$end['rua'] ?? '', $end['cidade'] ?? '', $end['uf'] ?? '', $end['cep'] ?? '']));
      if (!empty($ct['mapa'])) $lin[] = 'mapa ' . $ct['mapa'];
      fx_out(['jsonrpc' => '2.0', 'id' => $id, 'result' => fx_msg($ctx, 'Contato de ' . FX_ORG . ': ' . implode('; ', $lin) . '.', $ct)]);
    }
    if (preg_match('/quais servi|o que (voce|vcs|a )|catalogo|lista de servi|portfolio/', $n)) {
      $l = '# ' . FX_ORG . "\n\n";
      foreach (($cat['itens'] ?? []) as $i) $l .= '- [' . ($i['nome'] ?? '') . '](' . ($i['url'] ?? '') . '): ' . ($i['descricao'] ?? '') . "\n";
      fx_out(['jsonrpc' => '2.0', 'id' => $id, 'result' => fx_msg($ctx, $l)]);
    }
    $b = fx_recommend($texto, $cat);
    if (!$b) fx_out(['jsonrpc' => '2.0', 'id' => $id, 'result' => fx_msg($ctx, FX_ORG . ' — ' . FX_SITE . '/')]);
    fx_out(['jsonrpc' => '2.0', 'id' => $id, 'result' => fx_msg($ctx, 'Recomendação: ' . $b['nome'] . ' — ' . $b['url'] . '. ' . ($b['descricao'] ?? '') . ' Posso registrar o contato do usuário (com autorização) ou ele pode falar no WhatsApp.', ['recomendacao' => $b['nome'], 'link' => $b['url'], 'descricao' => $b['descricao'] ?? ''])]);

  case 'GetTask':
  case 'CancelTask':
    fx_err($id, -32001, 'Task not found', 'TASK_NOT_FOUND', ['taskId' => (string)($req['params']['id'] ?? '')]);
  case 'ListTasks':
  case 'SendStreamingMessage':
  case 'SubscribeToTask':
    fx_err($id, -32004, 'Unsupported operation', 'UNSUPPORTED_OPERATION', ['method' => $method]);
  case 'CreateTaskPushNotificationConfig':
  case 'GetTaskPushNotificationConfig':
  case 'ListTaskPushNotificationConfigs':
  case 'DeleteTaskPushNotificationConfig':
    fx_err($id, -32003, 'Push notification not supported', 'PUSH_NOTIFICATION_NOT_SUPPORTED');
  case 'GetExtendedAgentCard':
    fx_err($id, -32007, 'Extended agent card not configured', 'EXTENDED_AGENT_CARD_NOT_CONFIGURED');
  default:
    fx_out(['jsonrpc' => '2.0', 'id' => $id, 'error' => ['code' => -32601, 'message' => 'Method not found']]);
}
''';
}
