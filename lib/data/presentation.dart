import 'applications_sequence.dart';

const List<String> kVersions = [
  '1.1', '1.2', '1.3', '1.4',
  '2.1', '2.2', '2.3', '2.4',
  '3.1', '3.2',
  '4.1', '4.2',
  '5.1', '5.2',
  '6.1', '6.2',
];

const int kMaxMajor = 6;
const String kPanoramaAsset = 'assets/images/16.jpg';

class PresentationTemplate {
  final String name;
  final String screens;
  const PresentationTemplate(this.name, this.screens);
}

const List<PresentationTemplate> kTemplates = [
  PresentationTemplate('Sign in', 'Login form, e-mail and password fields, social sign-in'),
  PresentationTemplate('Home feed', 'Scrolling card feed with media header and author line'),
  PresentationTemplate('Dashboard', 'KPI tiles, trend chart and activity list'),
  PresentationTemplate('Messages', 'Chat bubbles, composer bar and online status'),
  PresentationTemplate('Profile', 'Avatar, counters, media grid and edit action'),
  PresentationTemplate('Settings', 'Toggle list for notifications, theme, security and language'),
  PresentationTemplate('Map', 'Map canvas, route line, pins and bottom sheet'),
  PresentationTemplate('Checkout', 'Order lines, totals, card selector and pay action'),
  PresentationTemplate('Calendar', 'Month grid, selected day and event list'),
  PresentationTemplate('Analytics', 'Bar chart, donut chart and data table'),
  PresentationTemplate('Onboarding', 'Illustration, headline, page dots and next action'),
];

const List<String> kPlatforms = ['React Native', 'Flutter', 'Android', 'iOS', 'Blazor'];

String templateAsset(int index) => 'assets/images/${(index + 1).toString().padLeft(3, '0')}.jpg';

int _seed(String slug) {
  var h = 7;
  for (final c in slug.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

AppSequenceEntry? _entry(String slug) {
  for (final a in kApplicationsSequence) {
    if (a.name.replaceAll(RegExp(r'[\u2122\u00AE]'), '').trim() == slug) return a;
  }
  return null;
}

int yearsFor(String slug) => (_entry(slug)?.years ?? 2).clamp(1, kMaxMajor).toInt();

int firstYearFor(String slug) => _entry(slug)?.from ?? kSequenceFirstYear;

int majorOf(String version) => int.tryParse(version.split('.').first) ?? 1;

int minorOf(String version) => int.tryParse(version.split('.').last) ?? 1;

List<String> versionsFor(String slug) {
  final y = yearsFor(slug);
  return [for (final v in kVersions) if (majorOf(v) <= y) v];
}

List<String> yearVersionsFor(String slug) => [for (var m = 1; m <= yearsFor(slug); m++) '$m.1'];

bool isValidVersion(String slug, String version) => versionsFor(slug).contains(version);

int templateIndexFor(String slug, String version) =>
    (_seed(slug) + kVersions.indexOf(version) * 3) % kTemplates.length;

String assetFor(String slug, String version) => templateAsset(templateIndexFor(slug, version));

int yearOf(String slug, String version) => firstYearFor(slug) + majorOf(version) - 1;


final Map<String, String> _lastVersion = {};
final Set<String> _returnToPresentation = {};

/// The version the user looked at last for [slug] (set by the specification page).
String? lastVersionOf(String slug) => _lastVersion[slug];

void rememberVersion(String slug, String version) => _lastVersion[slug] = version;

void markReturnToPresentation(String slug) => _returnToPresentation.add(slug);

bool takeReturnToPresentation(String slug) => _returnToPresentation.remove(slug);
