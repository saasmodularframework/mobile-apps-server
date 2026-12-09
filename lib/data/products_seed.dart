class SeedProduct {
  final String name, mark, version, tags, purpose;
  final int? startYear;
  const SeedProduct(this.name, this.mark, this.version, this.startYear, this.tags, this.purpose);

  String get slug => name.toLowerCase().replaceAll(' ', '-');
  List<String> get tagList => tags.split(' ');
}

const int kOriginalProducts = 14;
const List<SeedProduct> seedProducts = [
  SeedProduct('STICKY-TIMETABLE', '™', '2.6', null, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'pinned weekly schedule view for lectures, shifts and cron appointments'),
  SeedProduct('SERVERSIDE-UTILITY', '™', '1.0', 2026, 'REACT IOS ANDROID', 'server-side workers for batch jobs, message queues and scheduled tasks'),
  SeedProduct('SAAS-SUBSECTIONS', '™', '2.4', 2025, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'nested SaaS dashboard routes, each rendered as a lazy-loaded module'),
  SeedProduct('ANIMATED-STOCK', '™', '2.1', 2024, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'real-time market tickers, candlestick charts and portfolio sparklines'),
  SeedProduct('MULTISERVER-FICTION', '™', '2.5', 2022, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'distributed multi-node state engines sharing a single synchronized world state'),
  SeedProduct('METRICS-APPLIANCES', '™', '2.2', 2023, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'telemetry widgets: gauges, counters and sparkline components for dashboards'),
  SeedProduct('STATISTICS-ANALYZER', '™', '2.3', 2023, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'statistical compute engine for distributions, regressions and anomaly detection'),
  SeedProduct('PORTABLE-PULLS', '™', '2.3', 2022, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'on-demand data sync clients that pull and cache remote feeds across devices'),
  SeedProduct('GOODS-DELIVERY', '®', '2.3', 2021, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'shipment telemetry tracking payloads from warehouse pick to client endpoint'),
  SeedProduct('TRAVEL-NUGGETS', '™', '2.3', 2021, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'structured itinerary payloads and geolocation route snippets'),
  SeedProduct('REPAIRS-APPLICATION', '™', '1.0', 2022, 'IOS REACT ANDROID', 'issue tracking workflows, BOM parts manifests and field service logs'),
  SeedProduct('VR-REPAIR-APPLICATION', '™', '1.0', 2021, 'IOS ANDROID', 'step-by-step 3D virtual reality diagnostic and assembly guides'),
  SeedProduct('AR-REPAIR-APPLICATION', '™', '1.0', 2021, 'IOS ANDROID', 'real-time augmented reality hardware overlays and spatial annotations'),
  SeedProduct('API DEPLOYMENT', '', '2.7', 2021, 'IOS REACT FLUTTER ANDROID DOTNET SERVER SERVERLESS', 'automated API deployments across dedicated containers and serverless runtimes'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
  SeedProduct('TEMPLATE MODULE', '', '2.0', 2026, 'REACT FLUTTER ANDROID SWIFTUI DOTNET', 'template module description'),
];

String seedBody(SeedProduct p) {
  final tags = p.tagList.map((t) => t.toLowerCase()).join(', ');
  return '${p.name} is a SaaS building block for ${p.purpose}.\n\n'
      'It is part of the software and machine learning engineering family, with sample screens in 2D and 3D '
      'and a virtual & augmented reality preview. Version ${p.version}-pre ships for $tags.\n\n'
      'Everything on this page, the text you are reading, the hero picture (JPG), the fourteen animated '
      'GIFs in the stacked carousel and the MP4 reel, is read from the local SQLite database. '
      'Use the Database tab to edit this text and watch it persist.';
}

