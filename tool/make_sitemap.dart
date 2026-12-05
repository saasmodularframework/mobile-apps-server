// Generates web/sitemap.xml for every page of the site.
//
//   dart run tool/make_sitemap.dart
//   dart run tool/make_sitemap.dart --base-url https://example.com --lastmod
//   dart run tool/make_sitemap.dart --out build/sitemap.xml
//   dart run tool/make_sitemap.dart --check      # exit 1 if web/sitemap.xml is stale
import 'dart:io';

import 'package:saas_products/route_paths.dart';

void main(List<String> args) {
  var out = 'web/sitemap.xml';
  var base = baseUrl;
  var withLastmod = false;
  var check = false;

  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--out':
        out = _value(args, ++i, '--out');
      case '--base-url':
        base = _value(args, ++i, '--base-url');
      case '--lastmod':
        withLastmod = true;
      case '--check':
        check = true;
      case '-h' || '--help':
        stdout.writeln('Usage: dart run tool/make_sitemap.dart '
            '[--out FILE] [--base-url URL] [--lastmod] [--check]');
        return;
      default:
        stderr.writeln('Unknown argument: ${args[i]}');
        exitCode = 64;
        return;
    }
  }

  final lastmod = withLastmod ? DateTime.now().toUtc().toIso8601String().substring(0, 10) : null;
  final xml = sitemapXml(base: base, lastmod: lastmod);
  final count = allRoutePaths().length;
  final file = File(out);

  if (check) {
    final current = file.existsSync() ? file.readAsStringSync() : '';
    if (current == xml) {
      stdout.writeln('$out is up to date ($count URLs).');
    } else {
      stderr.writeln('$out is stale. Run: dart run tool/make_sitemap.dart');
      exitCode = 1;
    }
    return;
  }

  file.parent.createSync(recursive: true);
  file.writeAsStringSync(xml);
  stdout.writeln('Wrote $out with $count URLs.');
}

String _value(List<String> args, int i, String flag) {
  if (i >= args.length) {
    stderr.writeln('$flag needs a value');
    exit(64);
  }
  return args[i];
}
