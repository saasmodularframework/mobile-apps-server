class AppSequenceEntry {
  final String name;
  final int from, to;
  const AppSequenceEntry(this.name, this.from, this.to);

  int get years => to - from + 1;

  String get slug => name.replaceAll(RegExp(r'[\u2122\u00AE]'), '').trim();
}

const int kSequenceFirstYear = 2021;
const int kSequenceLastYear = 2026;

const List<AppSequenceEntry> kApplicationsSequence = [
  AppSequenceEntry('server-utility™', 2025, 2026),
  AppSequenceEntry('sticky-timetable™', 2026, 2026),
  AppSequenceEntry('animated-stock™', 2024, 2026),
  AppSequenceEntry('metrics-appliances™', 2023, 2026),
  AppSequenceEntry('goods-delivery®', 2021, 2026),
  AppSequenceEntry('saas-subsections™', 2025, 2026),
  AppSequenceEntry('statistics-analyzer™', 2023, 2026),
  AppSequenceEntry('multiserver-fiction™', 2022, 2026),
  AppSequenceEntry('portable-pulls™', 2021, 2026),
  AppSequenceEntry('travel-nuggets™', 2022, 2026),
  AppSequenceEntry('repairs-catalogue™', 2021, 2026),
  AppSequenceEntry('repairs-env™', 2021, 2026),
  AppSequenceEntry('repairs-application™', 2021, 2026),
  AppSequenceEntry('vr-repair-application™', 2021, 2026),
  AppSequenceEntry('ar-repair-application™', 2021, 2026),
  AppSequenceEntry('terrain-blueprints™', 2026, 2026),
];

List<AppSequenceEntry> startedIn(int year) => [for (final a in kApplicationsSequence) if (a.from == year) a];

int activeIn(int year) => kApplicationsSequence.where((a) => a.from <= year && year <= a.to).length;
