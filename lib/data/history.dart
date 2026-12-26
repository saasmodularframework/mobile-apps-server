import 'glossary_images.dart';
import 'products_seed.dart';


class HistoryEntry {
  final String name, mark, version, summary;
  final List<String> tags;
  final int startYear;

  final int? endYear;

  final String? productSlug;

  const HistoryEntry({
    required this.name,
    required this.mark,
    required this.version,
    required this.summary,
    required this.tags,
    required this.startYear,
    this.endYear,
    this.productSlug,
  });

  String get slug => name;

  String get display => '$name$mark';

  int get lastYear => endYear ?? DateTime.now().year;

  int get durationYears => lastYear - startYear + 1;

  bool get isActive => endYear == null;

  String get period => startYear == lastYear ? '$startYear' : '$startYear \u2013 ${isActive ? 'NOW' : lastYear}';

  bool activeIn(int year) => year >= startYear && year <= lastYear;

  String get markLabel => mark == '\u00AE' ? 'Registered trademark' : 'Trademark';
}

SeedProduct _seed(String slug) => seedProducts.firstWhere((p) => p.slug == slug);

HistoryEntry _fromSeed(String name, String productSlug, {int? fallbackYear}) {
  final s = _seed(productSlug);
  return HistoryEntry(
    name: name,
    mark: s.mark,
    version: s.version,
    summary: s.purpose,
    tags: s.tagList,
    startYear: s.startYear ?? fallbackYear!,
    productSlug: s.slug,
  );
}

final List<HistoryEntry> kHistory = [
  _fromSeed('server-utility', 'serverside-utility'),
  _fromSeed('sticky-timetable', 'sticky-timetable', fallbackYear: 2021),
  _fromSeed('animated-stock', 'animated-stock'),
  _fromSeed('metrics-appliances', 'metrics-appliances'),
  _fromSeed('goods-delivery', 'goods-delivery'),
  _fromSeed('saas-subsections', 'saas-subsections'),
  _fromSeed('statistics-analyzer', 'statistics-analyzer'),
  _fromSeed('multiserver-fiction', 'multiserver-fiction'),
  _fromSeed('portable-pulls', 'portable-pulls'),
  _fromSeed('travel-nuggets', 'travel-nuggets'),
  const HistoryEntry(
    name: 'repairs-catalogue',
    mark: '\u2122',
    version: '1.0',
    summary: 'searchable catalogue of repairable items, spare parts and service procedures',
    tags: ['IOS', 'REACT', 'ANDROID'],
    startYear: 2022,
  ),
  const HistoryEntry(
    name: 'repairs-env',
    mark: '\u2122',
    version: '1.0',
    summary: 'shared runtime environment and configuration for the repair application family',
    tags: ['IOS', 'REACT', 'ANDROID'],
    startYear: 2022,
  ),
  _fromSeed('repairs-application', 'repairs-application'),
  _fromSeed('vr-repair-application', 'vr-repair-application'),
  _fromSeed('ar-repair-application', 'ar-repair-application'),
  _fromSeed('terrain-blueprints', 'terrain-blueprints'),
];

int get historyFirstYear => kHistory.map((e) => e.startYear).reduce((a, b) => a < b ? a : b);

int get historyLastYear => kHistory.map((e) => e.lastYear).reduce((a, b) => a > b ? a : b);

List<int> get historyYears => [for (var y = historyFirstYear; y <= historyLastYear; y++) y];

List<HistoryEntry> historyStartedIn(int year) => kHistory.where((e) => e.startYear == year).toList();

List<HistoryEntry> get historyByStart {
  final indexed = [for (var i = 0; i < kHistory.length; i++) (i, kHistory[i])];
  indexed.sort((a, b) {
    final c = a.$2.startYear.compareTo(b.$2.startYear);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}

HistoryEntry? historyEntryFor(String slug) => kHistory.where((e) => e.slug == slug).firstOrNull;

const String kSpecificationSuffix = '-specification';

HistoryEntry? historyEntryForPath(String path, String base) {
  final prefix = '$base/';
  if (!path.startsWith(prefix) || !path.endsWith(kSpecificationSuffix)) return null;
  final slug = path.substring(prefix.length, path.length - kSpecificationSuffix.length);
  return historyEntryFor(slug);
}

double historyTitleSize(HistoryEntry e, {double min = 15, double max = 24}) {
  final span = (historyLastYear - historyFirstYear).clamp(1, 100);
  final t = ((e.durationYears - 1) / span).clamp(0.0, 1.0);
  return min + (max - min) * t;
}


String historyImageAsset(HistoryEntry e) {
  final slug = e.productSlug;
  final seed = slug == null ? -1 : seedProducts.indexWhere((p) => p.slug == slug);
  final i = seed >= 0 ? seed : kHistory.indexOf(e);
  return glossaryImagePath((i % kOriginalProducts) + 1);
}
