# SaaS Products (Flutter)

An "About SaaS Products" site built on the structure of the server application
(`lib/{data,models,pages,services,theme,widgets}`, SQLite through `sqflite`, `sqflite_common_ffi_web` for the web build).
It is the Flutter counterpart of `about_saas_products_en.html`: the same fourteen products, version and copyright
lines and platform tags (REACT, FLUTTER, ANDROID, SWIFTUI, DOTNET, IOS, SERVER, SERVERLESS), plus twenty-six more sample modules.

## Applications pages

Every product page (`/p/<slug>`) has a fourth tab, **Applications**, next to Overview, Video and Database. The four tabs
live in an `IndexedStack`, so each keeps its state while hidden. The Applications tab lists the product's pages:

* Regular products: Java, React, iOS, Flutter, Node.js, Augmented Reality, Webserver, Virtual Reality, Blazor Application and Application Extensions.
* `serverside-utility`: UTILITY SPECIFICATION, UTILITY SCHEME, UTILITY CHANGELOG, UTILITY COMPONENTS, UTILITY APPLICATION CASES.

Each entry is its own route, `/p/<product-slug>/<application-slug>` (for example `/p/sticky-timetable/java-application`),
and all of them are in the generated sitemap. Each page shows a `TetrahedronGeometry` (`three_js_geometry`) with the
application name as `TextGeometry` (`three_js_text`, font `assets/fonts/LiberationSans-Bold.ttf`), and an **OBSERVE**
action that redirects to `https://github.com/saasmodularframework/saas-server`.

## Compliance forms

Four forms share one page layout, one set of field widgets and one validation module:

| Route | Form | Purpose |
|-------|------|---------|
| `/inquiry-form` | `inquiry_form` | product, licensing and support questions |
| `/concern-form` | `concern_form` | compliance, security and ethics reports (anonymous option) |
| `/opt-out-form` | `opt_out_form` | opt-outs, consent withdrawal, erasure (GDPR, CCPA/CPRA) |
| `/gdpr-feedback` | `gdpr_feedback` | feedback on privacy notices, consent and rights handling |

* `lib/forms/form_models.dart`, `validation.dart`, `form_specs.dart` are pure Dart: field kinds, rules, the four specs.
* `lib/forms/form_widgets.dart` and `compliance_page.dart` render any spec, with focus handling, live-region errors and a receipt.
* Submissions are stored in the `submissions` table of the local SQLite database and answered with a reference such as `INQ-20261209-0K3F2`. Set `kComplianceEmail` in `lib/forms/compliance_config.dart` to also offer "Send by email".
* Direct links and reloads work through the `/*  /index.html  200` rule in `web/_redirects`.
* `test/forms_validation_test.dart` covers the validation rules.

## Sitemap

```
dart run tool/make_sitemap.dart                 # writes web/sitemap.xml
dart run tool/make_sitemap.dart --lastmod       # adds today's date to every URL
dart run tool/make_sitemap.dart --base-url URL  # different host
dart run tool/make_sitemap.dart --check         # exit code 1 if web/sitemap.xml is stale (for CI)
```

It covers the home, about, library, services and case study lists, the nine document pages, every product page,
every product application page and all service / case study instances.

## Project Structure

```
saas-products/
├── assets/
│   ├── brand/             # favicon.png, shown inside every square of the loading spinner
│   ├── fonts/             # LiberationSans-Bold.ttf, typeface for TextGeometry (three_js_text)
│   ├── gifs/              # 01.gif ... 14.gif, stored once in SQLite and shared by all pages
│   ├── images/            # 01.jpg ... 14.jpg, hero pictures and main page JPG carousel
│   └── videos/            # reel.mp4, it-office.mp4
├── lib/
│   ├── data/
│   │   ├── docs/
│   │   │   ├── browser_files_doc.dart             # Typed content blocks for /browser-files
│   │   │   ├── coding_fragments_doc.dart          # Accordions with SQL, TypeScript, Java, JS, SAS, C#, Swift samples
│   │   │   ├── coding_variations_doc.dart         # Feature cards for /coding-variations
│   │   │   ├── components_inventory_doc.dart      # SBOM / VEX reference with tables
│   │   │   ├── components_specification_doc.dart  # Weighted card rows for /components-specification
│   │   │   ├── gdpr_compliance_doc.dart           # Data processing agreement clauses
│   │   │   ├── microservices_peculiarities_doc.dart # Per-language cards with documentation links
│   │   │   ├── terms_of_use_doc.dart              # Developer agreement text
│   │   │   └── third_party_ads_doc.dart           # Third-party advertising statement
│   │   ├── applications.dart   # Per-product application list (10 entries; 5 UTILITY pages for serverside-utility), Observe URL
│   │   └── instances.dart      # Services / Case Studies sections, 50 instance pages each
│   ├── forms/
│   │   ├── compliance_config.dart  # Controller name, optional mailbox, regulator links
│   │   ├── compliance_page.dart    # One page for all four forms: states, validation, receipt
│   │   ├── form_models.dart        # FieldSpec, ConsentSpec, FormSpec (pure Dart)
│   │   ├── form_specs.dart         # inquiry_form, concern_form, opt_out_form, gdpr_feedback
│   │   ├── form_widgets.dart       # Shared field, choice, consent and link widgets
│   │   └── validation.dart         # Validation rules, payload, reference numbers
│   ├── models/
│   │   ├── doc_block.dart      # Span and DocBlock model: heading, paragraph, bullets, table, code, cards, accordion
│   │   └── product.dart        # Product, MediaRef and DbStats models
│   ├── pages/
│   │   ├── application_page.dart           # /p/<product>/<application>: TetrahedronGeometry + TextGeometry stage, Observe button
│   │   ├── about_saas_products.dart        # Product rows with sample module list
│   │   ├── browser_files_page.dart         # /browser-files
│   │   ├── coding_fragments_page.dart      # /coding-fragments
│   │   ├── coding_variations_page.dart     # /coding-variations
│   │   ├── components_inventory_page.dart  # /components-inventory
│   │   ├── components_specification_page.dart # /components-specification
│   │   ├── doc_pages.dart                  # Registry mapping document routes to pages
│   │   ├── gdpr_compliance_page.dart       # /gdpr-compliance
│   │   ├── home_page.dart                  # Main page with the JPG carousel and product cards
│   │   ├── instance_page.dart              # One service or case study instance
│   │   ├── library_page.dart               # Archive: database contents, palette and window style settings
│   │   ├── microservices_peculiarities_page.dart # /microservices-peculiarities
│   │   ├── not_found_page.dart             # 404 page
│   │   ├── sample_page.dart                # /p/<slug> with Overview, Video, Database and Applications tabs (IndexedStack)
│   │   ├── section_page.dart               # Services and Case Studies lists
│   │   ├── terms_of_use_page.dart          # /terms-of-use
│   │   └── third_party_ads_page.dart       # /third-party-ads
│   ├── services/
│   │   ├── db_service.dart         # SQLite: pages, tags, media BLOBs, first-start seeding from assets
│   │   ├── video_source.dart       # Conditional export for MP4 playback
│   │   ├── video_source_io.dart    # Mobile / desktop: bytes written to a temp file
│   │   ├── video_source_stub.dart  # Fallback implementation
│   │   └── video_source_web.dart   # Web: Blob URL wrapper
│   ├── theme/
│   │   ├── app_background.dart # bokeh_lava_gradient page background: purple (light) / dark3 with wheat (dark)
│   │   ├── app_theme.dart      # Palette, light / dark colors, retro_desktop_ui theme builder, text helpers
│   │   └── app_widgets.dart    # AppFrame, AppDivider, AppHeading, AppTag, AppTap, square light / dark switcher
│   ├── utils/
│   │   └── roman.dart          # Roman numeral helper for card counters
│   ├── widgets/
│   │   ├── async_body.dart         # Loading and error wrapper for futures
│   │   ├── breadcrumb.dart         # Breadcrumb trail
│   │   ├── db_image.dart           # Image read from SQLite with in-memory cache
│   │   ├── db_video.dart           # MP4 player fed from SQLite
│   │   ├── doc_view.dart           # Renderer for doc blocks: text, links, tables, code with copy, cards, accordions
│   │   ├── geometry_3d.dart        # GeometryStage: rotating TetrahedronGeometry + extruded TextGeometry (three_js / three_js_geometry / three_js_text, textura frame)
│   │   ├── page_finder.dart        # Search page titles with scroll_highlight_text, open the matched page
│   │   ├── tilt_product_card.dart  # flutter_tilt card with TiltParallax layers, right of the main carousel
│   │   ├── metal_form.dart         # MetalAction / MetalField: metal_shader_fx buttons and text fields for all forms
│   │   ├── observe_action.dart     # Volumetric OBSERVE action with notification badge, redirects to https://github.com/saasmodularframework/saas-server
│   │   ├── footer.dart             # Burlywood liquid_glass_floating_nav bar, document links, copyright
│   │   ├── gif_stack_carousel.dart # Left-aligned stacked GIF card carousel, changes every 4 s
│   │   ├── jpg_carousel.dart       # Main page JPG carousel
│   │   └── page_shell.dart         # Shared page frame: app bar, breadcrumb, switcher, footer
│   ├── app_state.dart          # Palette, light / dark and window style notifiers
│   ├── main.dart               # App entry point, SQLite factory setup, route generation
│   ├── route_paths.dart        # Dart route constants, all route paths, sitemap XML builder
│   └── routes.dart             # Re-exports route_paths.dart, adds the navigation helper
├── web/
│   ├── index.html              # Web host template
│   ├── sitemap.xml             # All routes, generated
│   ├── sqlite3.wasm            # SQLite for the web build
│   └── sqflite_sw.js           # SQLite web worker
├── schema.sql                  # pages, page_tags, media and page_media table definitions
├── pubspec.yaml                # Project dependencies and asset declarations
└── README.md
```


## Overall

| Feature | Where |
|---|---|
| UI kit `retro_desktop_ui ^0.4.1` (UI interface, tabs, lists, selects, text fields) | `lib/main.dart`, `lib/pages/*` |
| Look: light double rules, stepped corners, fan divider, spaced capitals; **light / dark layout** with a square switcher (top right of every page) | `lib/theme/*`, `lib/app_state.dart` |
| **Main page**: JPG carousel with `flutter_carousel_widget ^4.0.1` | `lib/widgets/jpg_carousel.dart`, `lib/pages/home_page.dart` |
| **All other pages**: stacked card carousel (`stacked_card_carousel ^0.0.4`), aligned left | `lib/widgets/gif_stack_carousel.dart` |
| `/services` and `/case-studies`, each with **50 pages** `instance-01` ... `instance-40` (`/services/instance-01`, ...) | `lib/data/instances.dart`, `lib/pages/section_page.dart`, `lib/pages/instance_page.dart` |
| Breadcrumb (Home > About SaaS Products > PRODUCT) | `lib/widgets/breadcrumb.dart` |
| Footer with links and copyright | `lib/widgets/footer.dart` |
| **template modules** (`/p/<slug>`), 14 from the HTML page + 26 extra | `lib/data/products_seed.dart`, `lib/pages/sample_page.dart` |
| Stacked card carousel of **14 GIFs** on every page except the main page, changing every 4 s (`stacked_card_carousel ^0.0.4`) | `lib/widgets/gif_stack_carousel.dart` |
| About SaaS Products page | `lib/pages/about_saas_products.dart` (`/about-saas-products`) |
| Archive: database contents + palette/window style settings | `lib/pages/library_page.dart` (`/library`) |
| **Nine document pages**, each with the left-aligned stacked GIF carousel: `/browser-files`, `/coding-fragments`, `/coding-variations`, `/components-inventory`, `/components-specification`, `/gdpr-compliance`, `/microservices-peculiarities`, `/terms-of-use`, `/third-party-ads` | `lib/pages/*_page.dart`, `lib/data/docs/*_doc.dart`, `lib/widgets/doc_view.dart`, registry in `lib/pages/doc_pages.dart` |

## SQLite storage (`schema.sql`)

* **text**: `pages` (title, version, summary, long `body`), `page_tags`. Editable on each page, *Database* tab.
* **jpg / gif / mp4**: `media(kind, name, mime, bytes BLOB)`, placed on pages through `page_media(slug, media_id, position)`.
  14 JPG, 14 GIF and 2 MP4 are stored once and shared by all software engineering and computer science; page *i* starts its GIF stack with GIF *i*.
* The first start creates the schema and fills it from `assets/` (`Db._seedIfEmpty`). Afterwards the UI reads only from the database.
  `Db.addMedia(kind, name, bytes, slug: ...)` stores further files.
* MP4 playback: bytes are written to a temp file (mobile/desktop) or wrapped in a Blob URL (web), see `lib/services/video_source_*.dart`.

## Run

```
flutter pub get
flutter run -d chrome          # or windows / macos / linux / an emulator
```

Web needs `web/sqlite3.wasm` and `web/sqflite_sw.js` (already in `web/`; refresh with `dart run sqflite_common_ffi_web:setup`).
Flutter 3.47+ / Dart 3.13+ is required by retro_desktop_ui.

## Notes

* Pages use `WidgetsApp` (supported by retro_desktop_ui) so no Material dependency is needed; pages change in place, as the look prescribes.
* The breadcrumb is drawn with `RetroDesktopButton.text` links instead of `flutter_breadcrumb`, whose `InkWell` needs a Material ancestor.
* The 6 MB `saas-subsections.gif` of the old project is not included; `it-office.mp4` is kept and stored in the database.






