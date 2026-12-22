
import 'data/applications.dart';
import 'data/instances.dart';
import 'data/products_seed.dart';

const baseUrl = 'https://mobile-apps-server.vercel.app';
const siteName = 'Mobile Application Services - Saas Products';

class Routes {
  static const home = '/';
  static const about = '/about-saas-products';
  static const library = '/library';
  static const geometry = '/geometry';
  static const services = '/services';
  static const caseStudies = '/case-studies';
  static const browserFiles = '/browser-files';
  static const codingFragments = '/coding-fragments';
  static const codingVariations = '/coding-variations';
  static const componentsInventory = '/components-inventory';
  static const componentsSpecification = '/components-specification';
  static const gdprCompliance = '/gdpr-compliance';
  static const microservicesPeculiarities = '/microservices-peculiarities';
  static const applicationsSequence = '/applications-sequence';
  static const termsOfUse = '/terms-of-use';
  static const thirdPartyAds = '/third-party-ads';
  static const inquiryForm = '/inquiry-form';
  static const concernForm = '/concern-form';
  static const optOutForm = '/opt-out-form';
  static const gdprFeedback = '/gdpr-feedback';
  static const specificationBase = '/history';
  static const imageGlossary = '/image-glossary';
  static String specification(String slug) => '$specificationBase/$slug';
  static String versionSpec(String slug, String version) => '/p/$slug/spec/$version';

  static const List<(String, String)> documents = [
    ('Browser Files', browserFiles),
    ('Coding Fragments', codingFragments),
    ('Coding Variations', codingVariations),
    ('Components Inventory', componentsInventory),
    ('Components Specification', componentsSpecification),
    ('GDPR Compliance', gdprCompliance),
    ('Microservices Peculiarities', microservicesPeculiarities),
    ('Sequence of Applications', applicationsSequence),
    ('Terms of Use', termsOfUse),
    ('Third-Party Ads', thirdPartyAds),
    ('Image Glossary', imageGlossary),
  ];

  static const List<(String, String)> forms = [
    ('Inquiry Form', inquiryForm),
    ('Concern Form', concernForm),
    ('Opt-Out Form', optOutForm),
    ('GDPR Feedback', gdprFeedback),
  ];

  static String page(String slug) => '/p/$slug';
  /// Description page of an application: /p/<slug>/description
  static String description(String slug) => '/p/$slug/description';
  static String application(String slug, String appSlug) => '/p/$slug/$appSlug';
  static String instance(Section s, int number) => '${s.path}/${instanceSlug(number)}';
}

List<String> allRoutePaths() => [
      Routes.home,
      Routes.about,
      Routes.library,
      Routes.geometry,
      Routes.services,
      Routes.caseStudies,
      for (final d in Routes.documents) d.$2,
      for (final s in seedProducts) Routes.page(s.slug),
      for (final s in seedProducts)
        for (final a in applicationsFor(s.slug)) Routes.application(s.slug, a.slug),
      for (final section in Section.values)
        for (var n = 1; n <= kInstanceCount; n++) Routes.instance(section, n),
    ];

String sitemapXml({String base = baseUrl, String? lastmod}) {
  final b = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
  final body = allRoutePaths().map((p) {
    final priority = p == Routes.home ? '1.0' : '0.7';
    return '  <url>\n    <loc>$b$p</loc>\n'
        '${lastmod == null ? '' : '    <lastmod>$lastmod</lastmod>\n'}'
        '    <changefreq>weekly</changefreq>\n    <priority>$priority</priority>\n  </url>';
  }).join('\n');
  return '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n$body\n</urlset>\n';
}
