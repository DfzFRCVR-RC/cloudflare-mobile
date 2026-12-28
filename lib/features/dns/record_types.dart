/// Field layout for every DNS record type Cloudflare accepts.
///
/// The prototype exposed `type` as a free-text field and offered one `content`
/// box, so creating an MX record without a priority, or an SRV record at all,
/// simply failed with a server-side error the user had to decode.
///
/// Cloudflare models the structured types with a `data` object rather than a
/// content string; this table says which fields go where. It is hand-written on
/// purpose: the spec expresses these as 21 sibling schemas with overlapping
/// field names, and a mechanical rendering of that produces a worse form than a
/// short table does.
library;

enum DnsFieldKind { text, number, multiline }

class DnsField {
  const DnsField({
    required this.key,
    required this.label,
    this.kind = DnsFieldKind.text,
    this.required = true,
    this.hint,
    this.min,
    this.max,
    this.decimal = false,
  });

  /// Key inside `data`, or `content` / `priority` at the top level.
  final String key;
  final String label;
  final DnsFieldKind kind;
  final bool required;
  final String? hint;
  final num? min;
  final num? max;

  /// Whether a fraction is allowed; otherwise only whole numbers are.
  final bool decimal;
}

class DnsRecordType {
  const DnsRecordType({
    required this.name,
    required this.description,
    this.usesContent = true,
    this.hasPriority = false,
    this.proxyable = false,
    this.dataFields = const [],
    this.contentHint,
  });

  final String name;
  final String description;

  /// Whether the value lives in the top-level `content` string.
  final bool usesContent;

  /// Whether a top-level `priority` applies (MX, URI).
  final bool hasPriority;

  /// Whether the orange cloud can be turned on for this type.
  final bool proxyable;

  /// Structured members of the `data` object.
  final List<DnsField> dataFields;

  final String? contentHint;
}

const List<DnsRecordType> kDnsRecordTypes = [
  DnsRecordType(
    name: 'A',
    description: 'IPv4 address',
    proxyable: true,
    contentHint: '192.0.2.1',
  ),
  DnsRecordType(
    name: 'AAAA',
    description: 'IPv6 address',
    proxyable: true,
    contentHint: '2001:db8::1',
  ),
  DnsRecordType(
    name: 'CNAME',
    description: 'Alias to another name',
    proxyable: true,
    contentHint: 'example.com',
  ),
  DnsRecordType(
    name: 'TXT',
    description: 'Free-form text, SPF, DKIM, verification',
    contentHint: 'v=spf1 include:_spf.example.com ~all',
  ),
  DnsRecordType(
    name: 'MX',
    description: 'Mail exchanger',
    hasPriority: true,
    contentHint: 'mail.example.com',
  ),
  DnsRecordType(
    name: 'NS',
    description: 'Delegation to another nameserver',
    contentHint: 'ns1.example.com',
  ),
  DnsRecordType(
    name: 'PTR',
    description: 'Reverse lookup',
    contentHint: 'example.com',
  ),
  DnsRecordType(
    name: 'SRV',
    description: 'Service location',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'priority',
        label: '优先级',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(
        key: 'weight',
        label: '权重',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(
        key: 'port',
        label: '端口',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(key: 'target', label: '目标', hint: 'server.example.com'),
    ],
  ),
  DnsRecordType(
    name: 'CAA',
    description: 'Which CAs may issue certificates',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'flags',
        label: '标志',
        kind: DnsFieldKind.number,
        min: 0,
        max: 255,
      ),
      DnsField(key: 'tag', label: '标签', hint: 'issue、issuewild 或 iodef'),
      DnsField(key: 'value', label: '值', hint: 'letsencrypt.org'),
    ],
  ),
  DnsRecordType(
    name: 'TLSA',
    description: 'TLS certificate association',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'usage',
        label: '用途',
        kind: DnsFieldKind.number,
        min: 0,
        max: 3,
      ),
      DnsField(
        key: 'selector',
        label: '选择器',
        kind: DnsFieldKind.number,
        min: 0,
        max: 1,
      ),
      DnsField(
        key: 'matching_type',
        label: '匹配类型',
        kind: DnsFieldKind.number,
        min: 0,
        max: 2,
      ),
      DnsField(
        key: 'certificate',
        label: '证书',
        kind: DnsFieldKind.multiline,
      ),
    ],
  ),
  DnsRecordType(
    name: 'SSHFP',
    description: 'SSH host key fingerprint',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'algorithm',
        label: '算法',
        kind: DnsFieldKind.number,
        min: 0,
        max: 4,
      ),
      DnsField(
        key: 'type',
        label: '类型',
        kind: DnsFieldKind.number,
        min: 0,
        max: 2,
      ),
      DnsField(
        key: 'fingerprint',
        label: '指纹',
        kind: DnsFieldKind.multiline,
      ),
    ],
  ),
  DnsRecordType(
    name: 'DS',
    description: 'DNSSEC delegation signer',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'key_tag',
        label: '密钥标签',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(
        key: 'algorithm',
        label: '算法',
        kind: DnsFieldKind.number,
        min: 0,
        max: 255,
      ),
      DnsField(
        key: 'digest_type',
        label: '摘要类型',
        kind: DnsFieldKind.number,
        min: 0,
        max: 255,
      ),
      DnsField(key: 'digest', label: '摘要', kind: DnsFieldKind.multiline),
    ],
  ),
  DnsRecordType(
    name: 'DNSKEY',
    description: 'DNSSEC public key',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'flags',
        label: '标志',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(
        key: 'protocol',
        label: '协议',
        kind: DnsFieldKind.number,
        min: 0,
        max: 255,
      ),
      DnsField(
        key: 'algorithm',
        label: '算法',
        kind: DnsFieldKind.number,
        min: 0,
        max: 255,
      ),
      DnsField(
        key: 'public_key',
        label: '公钥',
        kind: DnsFieldKind.multiline,
      ),
    ],
  ),
  DnsRecordType(
    name: 'NAPTR',
    description: 'Naming authority pointer',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'order',
        label: '顺序',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(
        key: 'preference',
        label: '偏好',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(key: 'flags', label: '标志', required: false),
      DnsField(key: 'service', label: '服务', required: false),
      DnsField(key: 'regex', label: '正则表达式', required: false),
      DnsField(key: 'replacement', label: '替换目标', required: false),
    ],
  ),
  DnsRecordType(
    name: 'CERT',
    description: 'Certificate',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'type',
        label: '类型',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(
        key: 'key_tag',
        label: '密钥标签',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(
        key: 'algorithm',
        label: '算法',
        kind: DnsFieldKind.number,
        min: 0,
        max: 255,
      ),
      DnsField(
        key: 'certificate',
        label: '证书',
        kind: DnsFieldKind.multiline,
      ),
    ],
  ),
  DnsRecordType(
    name: 'SMIMEA',
    description: 'S/MIME certificate association',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'usage',
        label: '用途',
        kind: DnsFieldKind.number,
        min: 0,
        max: 3,
      ),
      DnsField(
        key: 'selector',
        label: '选择器',
        kind: DnsFieldKind.number,
        min: 0,
        max: 1,
      ),
      DnsField(
        key: 'matching_type',
        label: '匹配类型',
        kind: DnsFieldKind.number,
        min: 0,
        max: 2,
      ),
      DnsField(
        key: 'certificate',
        label: '证书',
        kind: DnsFieldKind.multiline,
      ),
    ],
  ),
  DnsRecordType(
    name: 'URI',
    description: 'Redirect target with priority and weight',
    usesContent: false,
    hasPriority: true,
    dataFields: [
      DnsField(
        key: 'weight',
        label: '权重',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(key: 'target', label: '目标', hint: 'https://example.com'),
    ],
  ),
  DnsRecordType(
    name: 'SVCB',
    description: 'Service binding',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'priority',
        label: '优先级',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(key: 'target', label: '目标'),
      DnsField(
        key: 'value',
        label: '参数',
        required: false,
        hint: 'alpn="h2"',
      ),
    ],
  ),
  DnsRecordType(
    name: 'HTTPS',
    description: 'HTTPS service binding',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'priority',
        label: '优先级',
        kind: DnsFieldKind.number,
        min: 0,
        max: 65535,
      ),
      DnsField(key: 'target', label: '目标'),
      DnsField(
        key: 'value',
        label: '参数',
        required: false,
        hint: 'alpn="h2"',
      ),
    ],
  ),
  DnsRecordType(
    name: 'LOC',
    description: 'Geographic location',
    usesContent: false,
    dataFields: [
      DnsField(
        key: 'lat_degrees',
        label: '纬度（度）',
        kind: DnsFieldKind.number,
        min: 0,
        max: 90,
      ),
      DnsField(
        key: 'lat_minutes',
        label: '纬度（分）',
        kind: DnsFieldKind.number,
        min: 0,
        max: 59,
      ),
      DnsField(
        key: 'lat_seconds',
        label: '纬度（秒）',
        kind: DnsFieldKind.number,
        min: 0,
        max: 59.999,
        decimal: true,
      ),
      DnsField(
        key: 'lat_direction',
        label: '纬度方向',
        hint: 'N or S',
      ),
      DnsField(
        key: 'long_degrees',
        label: '经度（度）',
        kind: DnsFieldKind.number,
        min: 0,
        max: 180,
      ),
      DnsField(
        key: 'long_minutes',
        label: '经度（分）',
        kind: DnsFieldKind.number,
        min: 0,
        max: 59,
      ),
      DnsField(
        key: 'long_seconds',
        label: '经度（秒）',
        kind: DnsFieldKind.number,
        min: 0,
        max: 59.999,
        decimal: true,
      ),
      DnsField(
        key: 'long_direction',
        label: '经度方向',
        hint: 'E or W',
      ),
      DnsField(
        key: 'altitude',
        label: '海拔（米）',
        kind: DnsFieldKind.number,
        required: false,
        min: -100000,
        max: 42849672.95,
        decimal: true,
      ),
      DnsField(
        key: 'size',
        label: '大小（米）',
        kind: DnsFieldKind.number,
        required: false,
        min: 0,
        max: 90000000,
        decimal: true,
      ),
      DnsField(
        key: 'precision_horz',
        label: '水平精度',
        kind: DnsFieldKind.number,
        required: false,
        min: 0,
        max: 90000000,
        decimal: true,
      ),
      DnsField(
        key: 'precision_vert',
        label: '垂直精度',
        kind: DnsFieldKind.number,
        required: false,
        min: 0,
        max: 90000000,
        decimal: true,
      ),
    ],
  ),
  DnsRecordType(
    name: 'OPENPGPKEY',
    description: 'OpenPGP public key',
    contentHint: 'base64 key material',
  ),
];

/// Reads what was typed into a number field, or null if it is not a number.
///
/// Stricter than [num.tryParse], which also takes `0x1F`, `1e3` and `NaN`;
/// Cloudflare rejects those, and NaN would pass any range check. A comma counts
/// as the decimal point, since that is what the keypad shows in most locales.
num? parseDnsNumber(String raw, {bool decimal = false}) {
  final text = raw.trim().replaceFirst(',', '.');
  final pattern = decimal ? RegExp(r'^-?\d+(\.\d+)?$') : RegExp(r'^-?\d+$');
  return pattern.hasMatch(text) ? num.parse(text) : null;
}

DnsRecordType dnsTypeByName(String? name) {
  for (final t in kDnsRecordTypes) {
    if (t.name == name) return t;
  }
  return kDnsRecordTypes.first;
}

/// TTL choices: the same set the Cloudflare dashboard offers. 1 is Cloudflare's
/// sentinel for "automatic".
const List<int> kTtlChoices = [
  1,
  60,
  120,
  300,
  600,
  900,
  1800,
  3600,
  7200,
  18000,
  43200,
  86400,
];

/// [kTtlChoices] plus [current] when the record already carries a TTL the
/// list does not have, so an edit form shows the value that is really set
/// instead of passing it off as "Auto".
List<int> ttlChoicesFor(int current) => kTtlChoices.contains(current)
    ? kTtlChoices
    : ([...kTtlChoices, current]..sort());

/// Only rounds to a unit the TTL fills exactly: 90 is "90 s", not "1 min".
String ttlLabel(int ttl) => ttl == 1
    ? 'Auto'
    : ttl >= 3600 && ttl % 3600 == 0
    ? '${ttl ~/ 3600} h'
    : ttl >= 60 && ttl % 60 == 0
    ? '${ttl ~/ 60} min'
    : '$ttl s';
