import 'description_corpus.dart';

class DescSection {
  final String database;
  final String kind;
  final String title;
  final int start;
  final int end;
  const DescSection(this.database, this.kind, this.title, this.start, this.end);
}

class DescriptionDoc {
  final String text;
  final List<DescSection> sections;
  final int words; 
  const DescriptionDoc(this.text, this.sections, this.words);
}

const int kWordsPerBlock = 500; 
const List<String> _dbKeys = ['mysql', 'pg', 'cass', 'mongo'];
const List<String> _dbNames = ['MySQL', 'PostgreSQL', 'Apache Cassandra', 'MongoDB'];
const List<String> _entities = [
  'accounts', 'device_sessions', 'orders', 'event_log', 'sync_queue',
  'notifications', 'attachments', 'preferences', 'audit_trail', 'invoices',
];

final Map<String, DescriptionDoc> _cache = {};

DescriptionDoc buildDescription(String slug) => _cache.putIfAbsent(slug, () => _build(slug));

DescriptionDoc _build(String slug) {
  final entity = _entities[_hash(slug) % _entities.length];
  final buf = StringBuffer();
  final sections = <DescSection>[];
  var words = 0;
  for (var d = 0; d < _dbKeys.length; d++) {
    for (var k = 0; k < 2; k++) {
      final key = '${_dbKeys[d]}_${k == 0 ? 'std' : 'non'}';
      final kind = k == 0 ? 'STANDARD' : 'NONSTANDARD';
      final title = '${_dbNames[d].toUpperCase()} - $kind TECHNICAL ISSUES';
      if (buf.isNotEmpty) buf.write('\n\n');
      final start = buf.length;
      buf.write(title);
      final end = buf.length;
      buf.write('\n\n');
      final body = _body(slug, key, entity);
      words += _count(body);
      buf.write(body);
      sections.add(DescSection(_dbNames[d], kind, title, start, end));
    }
  }
  return DescriptionDoc(buf.toString(), sections, words);
}

String _body(String slug, String key, String entity) {
  final pool = [
    for (final s in kDescriptionCorpus[key]!) s.replaceAll('{app}', slug).replaceAll('{entity}', entity),
  ];
  final rng = _Rng(_hash('$slug/$key'));
  final order = List<int>.generate(pool.length, (i) => i);
  for (var i = order.length - 1; i > 0; i--) {
    final j = rng.next() % (i + 1);
    final t = order[i];
    order[i] = order[j];
    order[j] = t;
  }
  final lens = [for (final i in order) _count(pool[i])];
  final pick = _pick(lens, kWordsPerBlock);
  if (pick != null) return [for (final p in pick) pool[order[p]]].join(' ');
  // Fallback (cannot happen with the shipped corpus): fill and cut at exactly 500 words.
  final all = [for (final i in order) pool[i]].join(' ').split(RegExp(r'\s+'));
  final cut = all.take(kWordsPerBlock).toList();
  var last = cut.removeLast();
  last = last.replaceAll(RegExp(r'[.,;:]+$'), '');
  cut.add('$last.');
  return cut.join(' ');
}

List<int>? _pick(List<int> lens, int target) {
  final n = lens.length;
  final reach = List.generate(n + 1, (_) => List<bool>.filled(target + 1, false));
  reach[n][0] = true;
  for (var i = n - 1; i >= 0; i--) {
    for (var t = 0; t <= target; t++) {
      reach[i][t] = reach[i + 1][t] || (t >= lens[i] && reach[i + 1][t - lens[i]]);
    }
  }
  if (!reach[0][target]) return null;
  final out = <int>[];
  var t = target;
  for (var i = 0; i < n; i++) {
    if (t >= lens[i] && reach[i + 1][t - lens[i]]) {
      out.add(i);
      t -= lens[i];
    }
  }
  return out;
}

int _count(String s) => s.trim().isEmpty ? 0 : s.trim().split(RegExp(r'\s+')).length;

int _hash(String s) {
  var h = 7;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h == 0 ? 1 : h;
}

class _Rng {
  int _s;
  _Rng(int seed) : _s = seed == 0 ? 1 : seed;
  int next() {
    _s ^= (_s << 13) & 0xFFFFFFFF;
    _s ^= _s >> 17;
    _s ^= (_s << 5) & 0xFFFFFFFF;
    _s &= 0xFFFFFFFF;
    return _s;
  }
}
