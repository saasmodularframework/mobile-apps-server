const String kObserveUrl = 'https://github.com/saasmodularframework/mobile-apps-server';

class AppEntry {
  final String name, slug, blurb;
  const AppEntry(this.name, this.slug, this.blurb);
}

String _slugify(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');

AppEntry _e(String name, String blurb) => AppEntry(name, _slugify(name), blurb);

final List<AppEntry> kApplicationEntries = [
  _e('Java Application', 'JVM service and desktop client built on the shared SaaS module contract.'),
  _e('React Application', 'Single-digits web client rendering the module with component-based views.'),
  _e('iOS Application', 'Native iPhone and iPad client with offline cache and push notifications.'),
  _e('Flutter Application', 'One Dart codebase for web, mobile and desktop using the same SQLite schema.'),
  _e('Node.js Application', 'Event-driven API and worker runtime exposing the module over HTTP and queues.'),
  _e('Augmented Reality Application', 'Spatial overlays that anchor module data onto real-world objects.'),
  _e('Webserver Application', 'Static and dynamic hosting layer that serves the module behind a reverse proxy.'),
  _e('Virtual Reality Application', 'Immersive 3D walkthrough of the module data and workflows.'),
  _e('Blazor Application', '.NET component client running on WebAssembly or the services.'),
  _e('Application Extensions', 'Plug-in points, hooks and add-ons that extend the module without forking it.'),
];

final List<AppEntry> kUtilityEntries = [
  _e('UTILITY SPECIFICATION', 'Formal specification of the utility: inputs, outputs, limits and guarantees.'),
  _e('UTILITY SCHEME', 'Architecture scheme of workers, queues and schedulers.'),
  _e('UTILITY CHANGELOG', 'Release sequence with breaking changes and migration notes.'),
  _e('UTILITY COMPONENTS', 'Inventory of the components the utility is assembled from.'),
  _e('UTILITY APPLICATION CASES', 'Reference cases showing the utility in production use.'),
];

bool isUtilityProduct(String slug) => slug == 'serverside-utility' || slug == 'server-utility';

List<AppEntry> applicationsFor(String productSlug) =>
    isUtilityProduct(productSlug) ? kUtilityEntries : kApplicationEntries;

AppEntry? applicationFor(String productSlug, String appSlug) =>
    applicationsFor(productSlug).where((a) => a.slug == appSlug).firstOrNull;
