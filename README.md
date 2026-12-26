# Mobile Application Server - Saas Products

An "About Mobile Application Server - Saas Products" site built on the structure of the server application
(`lib/{data,models,pages,services,theme,widgets}`, SQLite through `sqflite`, `sqflite_common_ffi_web` for the web build).
It is the Flutter counterpart of `about_saas_products_en.html`: the same fourteen products, version and copyright
lines and platform tags (react, flutter, android, swiftui, dotnet, ios, server, serverless), plus twenty-six more sample modules.

## Applications pages
÷
Every product page (`/p/<slug>`) has a fourth tab, **Applications**, next to Overview, Video and Database. The four tabs
live in an `IndexedStack`, so each keeps its state while hidden. The Applications tab lists the product's pages:

* Regular products: Java, React, iOS, Flutter, Node.js, Augmented Reality, Webserver, Virtual Reality, Blazor Application and Application Extensions.
* `serverside-utility`: utility specification, utility scheme, utility changelog, utility components, utility application cases.

Each entry is its own route, `/p/<product-slug>/<application-slug>` (for example `/p/sticky-timetable/java-application`),
and all of them are in the generated sitemap. Each page shows a `TetrahedronGeometry` (`three_js_geometry`) with the
application name as `TextGeometry` (`three_js_text`, font `assets/fonts/LiberationSans-Bold.ttf`), and an **observe**
action that redirects to `https://github.com/saasmodularframework/mobile-apps-server`.

## threejs (lib/three/)

The 3d view (`GeometryStage`) is used on the sample, application and geometry pages.
| File | Role |
|------|------|
| `stage_view.dart` | `GeometryStage` widget: measures its box and gives it to `ThreeJS` as `size:` (otherwise the canvas is window-sized), starts the scene, verifies the output, switches to the 2d stand-in when 3d does not work, stacks the floating tiles and the title on top. `kStage3DDebug` prints a status line (phase, frames, draw calls, `bg:` panorama source, size); set it to `false` when everything works. |
| `stage_lock.dart` | One WebGL stage at a time; a newer stage preempts the older one, which shows the 2d stand-in. |
| `stage_scene.dart` | The three_js scene: camera, lights, panorama sky sphere, glass mosaic tetrahedron (square glass tiles in several colours and designs, "Brochure" extruded inside), mouse tilt, animation. |
| `panorama.dart` | `assetAsPanoramaPng()`: reads an image asset through Flutter's asset bundle, shrinks it to 2048 px and re-encodes it as png for `TextureLoader().fromBytes`. |
| `floating_tiles.dart` | Overlay of glass mosaic link tiles (`kTileLinks`): they glide along the screen diagonal while the mouse moves, grow 2x on hover and `navigate()` to their route on click; each has a brown square `badges.Badge`. A click in the middle of the stage (on the tetrahedron) opens full screen. |
| `stage_fullscreen.dart` | `openStageFullscreen()`: the stage over the whole window, closed by the close button, Esc or back. |
| `stage_title.dart` | `StageTitle`: the page name under the object, with a line break after every `-` sign (`stageTitleLines()`). |
| `fallback_stage.dart` | Plain-Flutter tetrahedron, shown whenever WebGL is unavailable or another stage owns the gpu. |


## Compliance forms

Four forms share one page layout, one set of field widgets and one validation module:

| Route | Form | Purpose |
|-------|------|---------|
| `/inquiry-form` | `inquiry_form` | product, licensing and support questions |
| `/concern-form` | `concern_form` | compliance, security and ethics reports (anonymous option) |
| `/opt-out-form` | `opt_out_form` | opt-outs, consent withdrawal, erasure (gdpr, ccpa/cpra) |
| `/gdpr-feedback` | `gdpr_feedback` | feedback on privacy notices, consent and rights handling |

* `lib/forms/form_models.dart`, `validation.dart`, `form_specs.dart` are pure Dart: field kinds, rules, the four specs.
* `lib/forms/form_widgets.dart` and `compliance_page.dart` render any spec, with focus handling, live-region errors and a receipt.
* Submissions are stored in the `submissions` table of the local SQLite database and answered with a reference such as `INQ-20261209-0K3F2`. Set `kComplianceEmail` in `lib/forms/compliance_config.dart` to also offer "Send by email".
* Direct links and reloads work through the `/*  /index.html  200` rule in `web/_redirects`.
* `test/forms_validation_test.dart` covers the validation rules.

## Sitemap

```
dart run tool/make_sitemap.dart                 # writes web/sitemap.xml
dart run tool/make_sitemap.dart --lastmod       # adds today's date to every url
dart run tool/make_sitemap.dart --base-url url  # different host
dart run tool/make_sitemap.dart --check         # exit code 1 if web/sitemap.xml is stale (for ci)
```

It covers the home, about, library, services and case study lists, the nine document pages, every product page,
every product application page and all service / case study instances.

## Project Structure

```
mobile-apps-server/
├── assets/
│   ├── brand/                 # favicon.png, shown inside every square of the loading spinner
│   ├── fonts/                 # LiberationSans-Bold.ttf, typeface for TextGeometry (three_js_text)
│   ├── gifs/                  # gifs, stored once in SQLite and shared by all pages
│   ├── images/                # jpg pictures and carousel
│   │   ├── 01.jpg … 15.jpg    # glossary / carousel pictures (two-digit names, see data/glossary_images.dart)
│   │   ├── 001.jpg … 011.jpg  # NEW: the 11 mobile application templates (Figma exports) used by the Presentation tab
│   │   └── 16.jpg             # NEW: panorama behind the 3D presentation stage
│   └── videos/                # mp4
├── lib/
│   ├── data/
│   │   ├── docs/
│   │   │   ├── browser_files_doc.dart                # typed content blocks for /browser-files
│   │   │   ├── coding_fragments_doc.dart             # accordions with sql, typescript, java, js, sas, c#, swift samples
│   │   │   ├── coding_variations_doc.dart            # feature cards for /coding-variations
│   │   │   ├── components_inventory_doc.dart         # sbom / vex reference with tables
│   │   │   ├── components_specification_doc.dart     # weighted card rows for /components-specification
│   │   │   ├── gdpr_compliance_doc.dart              # data processing agreement clauses
│   │   │   ├── microservices_peculiarities_doc.dart  # per-language cards with documentation links
│   │   │   ├── terms_of_use_doc.dart                 # developer agreement text
│   │   │   └── third_party_ads_doc.dart              # third-party advertising statement
│   │   ├── applications.dart            # per-product application list (10 entries; 5 utility pages for serverside-utility), observe url
│   │   ├── applications_sequence.dart   # the 15 applications with first and last year (2021 to 2026) for /applications-sequence
│   │   ├── description_corpus.dart      # sentence corpus per database (mysql, pg, cass, mongo) with an {app} placeholder
│   │   ├── description_text.dart        # builds the description document: one section per database, about 500 words per block, jump targets
│   │   ├── glossary_images.dart         # glossary picture paths (assets/images/01.jpg … 15.jpg) and the IDE note
│   │   ├── history.dart                 # HistoryEntry list: application name, version, start / end year, tags, specification route suffix, image asset
│   │   ├── instances.dart               # services / case studies sections, 50 instance pages each
│   │   ├── presentation.dart            # NEW: versions 1.1 … 6.2, 11 templates, years of development, picture per version, last-version memory
│   │   └── products_seed.dart           # initial seed data for products, media references and catalog entries
│   ├── forms/
│   │   ├── compliance_config.dart       # controller name, optional mailbox, regulator links
│   │   ├── compliance_page.dart         # one page for all four forms: states, validation, receipt
│   │   ├── form_models.dart             # FieldSpec, ConsentSpec, FormSpec (pure dart)
│   │   ├── form_specs.dart              # inquiry_form, concern_form, opt_out_form, gdpr_feedback
│   │   ├── form_widgets.dart            # shared field, choice, consent and link widgets
│   │   └── validation.dart              # validation rules, payload, reference numbers
│   ├── models/
│   │   ├── doc_block.dart               # Span and DocBlock model: heading, paragraph, bullets, table, code, cards, accordion
│   │   └── product.dart                 # Product, MediaRef and DbStats models
│   ├── pages/
│   │   ├── about_saas_products.dart              # product rows with sample module list
│   │   ├── application_page.dart                 # /p/<product>/<application>: TetrahedronGeometry + TextGeometry stage, observe button
│   │   ├── applications_sequence_page.dart       # /applications-sequence: scale chart, flutter_timeline_plus years, vertical_timeline_widget applications
│   │   ├── breadcrumb.dart                       # copy of widgets/breadcrumb.dart
│   │   ├── browser_files_page.dart               # /browser-files
│   │   ├── coding_fragments_page.dart            # /coding-fragments
│   │   ├── coding_variations_page.dart           # /coding-variations
│   │   ├── components_inventory_page.dart        # /components-inventory
│   │   ├── components_specification_page.dart    # /components-specification
│   │   ├── db_video.dart                         # copy of widgets/db_video.dart
│   │   ├── description_page.dart                 # /p/<product>/description: scroll_to_word text with jump buttons per database
│   │   ├── doc_pages.dart                        # registry mapping document routes to pages
│   │   ├── doc_view.dart                         # copy of widgets/doc_view.dart
│   │   ├── footer.dart                           # copy of widgets/footer.dart
│   │   ├── gdpr_compliance_page.dart             # /gdpr-compliance, with the curved colour inserts behind the document
│   │   ├── geometry_page.dart                    # dedicated 3d geometry stage page
│   │   ├── history_page.dart                     # /history: Sequence of Applications, title gallery and year timeline
│   │   ├── home_page.dart                        # main page: jpg carousel, product auto slider, product cards
│   │   ├── image_glossary_page.dart              # /image-glossary: staggered glossary pictures with term bars
│   │   ├── instance_page.dart                    # one service or case study instance
│   │   ├── library_page.dart                     # archive: database contents, palette and window style settings
│   │   ├── microservices_peculiarities_page.dart # /microservices-peculiarities, with the button to the applications sequence
│   │   ├── not_found_page.dart                   # 404 page
│   │   ├── sample_page.dart                      # /p/<slug> with overview, presentation, video, database (read-only) and applications tabs, reopens on Presentation when coming back from a specification
│   │   ├── section_page.dart                     # services and case studies lists
│   │   ├── specification_page.dart               # /history/<application>-specification: specification table of one history entry
│   │   ├── terms_of_use_page.dart                # /terms-of-use
│   │   ├── third_party_ads_page.dart             # /third-party-ads
│   │   └── version_spec_page.dart                # NEW: /p/<slug>/spec/<version>: picture and specification of one version, scrollable strip of all versions
│   ├── services/
│   │   ├── db_service.dart              # sqlite: pages, tags, media blobs, first-start seeding from assets
│   │   ├── video_source.dart            # conditional export for mp4 playback
│   │   ├── video_source_io.dart         # mobile / desktop: bytes written to a temp file
│   │   ├── video_source_stub.dart       # fallback implementation
│   │   └── video_source_web.dart        # web: blob url wrapper
│   ├── theme/
│   │   ├── app_background.dart          # bokeh_lava_gradient page background: purple (light) / dark3 with wheat (dark), kaleidoscope pattern on top
│   │   ├── app_theme.dart               # palette, light / dark colors, retro_desktop_ui theme builder, text helpers
│   │   ├── app_widgets.dart             # AppFrame, AppDivider, AppHeading, AppTag, AppTap, square light / dark switcher
│   │   ├── kaleidoscope_pattern.dart    # pattern_box KaleidoscopePainter mirrored into a rosette that turns, zooms and shifts with the mouse
│   │   └── web_pattern.dart             # pattern_box web pattern layer for backgrounds
│   ├── three/
│   │   ├── fallback_stage.dart          # plain-flutter tetrahedron, shown when webgl is unavailable or another stage owns the gpu
│   │   ├── floating_tiles.dart          # glass mosaic link tiles that glide along the screen diagonal
│   │   ├── panorama.dart                # image asset to 2048 px png for the panorama sky sphere
│   │   ├── stage_fullscreen.dart        # fullscreen mode of the 3d stage
│   │   ├── stage_lock.dart              # one webgl stage at a time
│   │   ├── stage_scene.dart             # scene: camera, lights, panorama, glass mosaic tetrahedron, animation
│   │   ├── stage_title.dart             # page name under the object, line break after every "-"
│   │   └── stage_view.dart              # GeometryStage container widget
│   ├── utils/
│   │   └── roman.dart                   # roman numeral helper for card counters
│   ├── widgets/
│   │   ├── async_body.dart              # loading and error wrapper for futures
│   │   ├── breadcrumb.dart              # breadcrumb trail
│   │   ├── core_spiral.dart             # loading spinner (flutter_spinkit)
│   │   ├── curved_card_backdrop.dart    # lower half of the cards on /microservices-peculiarities: uneven curved edge, chain of 10+ small yin-yang circles, navigation label
│   │   ├── curved_color_inserts.dart    # vivid curved colour inserts (curved_navigation_bar) behind a document, revealed while scrolling
│   │   ├── db_image.dart                # image read from sqlite with in-memory cache
│   │   ├── db_video.dart                # mp4 player fed from sqlite
│   │   ├── doc_view.dart                # renderer for doc blocks: text, links, tables, code with copy, cards, accordions
│   │   ├── duration_scale.dart          # scale chart of application durations (years) for the sequence pages
│   │   ├── footer.dart                  # liquid_glass_floating_nav bar, document links, copyright
│   │   ├── geometry_3d.dart             # GeometryStage: rotating TetrahedronGeometry + extruded TextGeometry (three_js / three_js_geometry / three_js_text)
│   │   ├── gif_stack_carousel.dart      # left-aligned stacked gif card carousel, changes every 4 s, calendar timeline underneath
│   │   ├── glossary_images.dart         # glossary picture paths and IDE note (widget-side copy of data/glossary_images.dart)
│   │   ├── glossary_term_bars.dart      # coloured bars for the terms React Native, Flutter, Android, iOS, Blazor
│   │   ├── jpg_carousel.dart            # main page jpg carousel, calendar timeline underneath
│   │   ├── liquid_snack.dart            # floating_snackbar success toast at the top, in a liquid glass texture
│   │   ├── metal_form.dart              # MetalAction / MetalField: metal_shader_fx buttons and text fields for all forms
│   │   ├── models/
│   │   │   ├── doc_block.dart           # copy of models/doc_block.dart
│   │   │   └── product.dart             # copy of models/product.dart
│   │   ├── observe_action.dart          # observe action with notification badge and the overview / video / database / application cloud buttons
│   │   ├── page_shell.dart              # shared page frame: app bar, breadcrumb, switcher, footer
│   │   ├── parallax_frame.dart          # frame whose content shifts with a parallax effect
│   │   ├── presentation_tab.dart        # NEW: Presentation tab: advanced_graphview version graph with template pictures in the circles, 3D ring of year cards on the 16.jpg panorama, hover button panel (grey frame, closes with ×), enlarged viewer
│   │   ├── product_auto_slider.dart     # auto slider over all saas products, announced by the top snackbar
│   │   ├── sequence_image_cards.dart    # image cards for the applications sequence
│   │   ├── spec_table.dart              # two-column specification table (flutter_advanced_table) with fixed row heights
│   │   ├── switch_steps.dart            # 10-step step_progress_indicator under each of the five switch buttons
│   │   ├── switch_toast.dart            # flutter_toast_message_bar toast that names the button just switched to
│   │   ├── term_search_bar.dart         # term search input / filter widget
│   │   ├── today_calendar_timeline.dart # calendar_timeline locked to the current date and month
│   │   └── uneven_curved_nav_bar.dart   # uneven curved navigation bar (from curved_navigation_bar / curved_labeled_navigation_bar), edge path function
│   ├── app_state.dart                   # palette, light / dark and window style notifiers
│   ├── main.dart                        # app entry point, sqlite factory setup, route generation (incl. /p/<slug>/spec/<version>)
│   ├── route_paths.dart                 # route constants (history, image glossary, description, versionSpec), all route paths, sitemap xml builder
│   └── routes.dart                      # re-exports route_paths.dart, adds the navigation helper
├── packages/
│   └── scroll_to_word/
│       ├── lib/scroll_to_word.dart      # local scroll_to_word package: text that scrolls to and highlights a word range
│       └── pubspec.yaml                 # package manifest (path dependency)
├── third_party_licenses/
│   ├── curved_labeled_navigation_bar_LICENSE.txt  # bsd-2-clause, curved_labeled_navigation_bar
│   └── curved_navigation_bar_LICENSE.txt          # bsd-2-clause, curved_navigation_bar
├── tool/
│   └── make_sitemap.dart                # writes and checks web/sitemap.xml
├── web/
│   ├── icons/                           # web app icons (192 / 512, maskable)
│   ├── 403.html                         # forbidden error page
│   ├── 404.html                         # not found error page
│   ├── _redirects                       # hosting redirect / spa fallback rules
│   ├── favicon.png                      # browser tab icon
│   ├── gles_bindings.js                 # webgl / gles js bindings for web graphics
│   ├── index.html                       # web host template
│   ├── manifest.json                    # web app manifest metadata
│   ├── sitemap.xml                      # all routes, generated
│   ├── sqflite_sw.js                    # sqlite web worker
│   └── sqlite3.wasm                     # sqlite for the web build
├── windows/                             # Windows desktop runner (CMake project, runner, generated plugin registrant)
├── analysis_options.yaml                # dart / flutter lint and static analysis rules
├── LICENSE                              # repository license
├── pubspec.lock                         # locked dependency resolution graph
├── pubspec.yaml                         # project dependencies (incl. advanced_graphview, scroll_to_word) and asset declarations
├── README.md                            # project documentation
├── schema.sql                           # pages, page_tags, media and page_media table definitions
└── vercel.json                          # vercel rewrite of every path to /index.html
```

## Overall

| Feature | Where |
|---|---|
| ui kit `retro_desktop_ui ^0.4.1` (ui interface, tabs, lists, selects, text fields) | `lib/main.dart`, `lib/pages/*` |
| Look: light double rules, stepped corners, fan divider, spaced capitals; **light / dark layout** with a square switcher (top right of every page) | `lib/theme/*`, `lib/app_state.dart` |
| **Main page**: jpg carousel with `flutter_carousel_widget ^4.0.1` | `lib/widgets/jpg_carousel.dart`, `lib/pages/home_page.dart` |
| **All other pages**: stacked card carousel (`stacked_card_carousel ^0.0.4`), aligned left | `lib/widgets/gif_stack_carousel.dart` |
| `/services` and `/case-studies`, each with **50 pages** `instance-01` ... `instance-40` (`/services/instance-01`, ...) | `lib/data/instances.dart`, `lib/pages/section_page.dart`, `lib/pages/instance_page.dart` |
| Breadcrumb (Home > About Mobile Application Server - Saas Products > product) | `lib/widgets/breadcrumb.dart` |
| Footer with links and copyright | `lib/widgets/footer.dart` |
| **template modules** (`/p/<slug>`), 14 from the html page + 26 extra | `lib/data/products_seed.dart`, `lib/pages/sample_page.dart` |
| Stacked card carousel of **14 GIFs** on every page except the main page, changing every 4 s (`stacked_card_carousel ^0.0.4`) | `lib/widgets/gif_stack_carousel.dart` |
| About Mobile Application Server - Saas Products page | `lib/pages/about_saas_products.dart` (`/about-saas-products`) |
| Archive: database contents + palette/window style settings | `lib/pages/library_page.dart` (`/library`) |
| **Nine document pages**, each with the left-aligned stacked gif carousel: `/browser-files`, `/coding-fragments`, `/coding-variations`, `/components-inventory`, `/components-specification`, `/gdpr-compliance`, `/microservices-peculiarities`, `/terms-of-use`, `/third-party-ads` | `lib/pages/*_page.dart`, `lib/data/docs/*_doc.dart`, `lib/widgets/doc_view.dart`, registry in `lib/pages/doc_pages.dart` |

## SQLite storage (`schema.sql`)

* **text**: `pages` (title, version, summary, long `body`), `page_tags`. Shown read-only on each page, *Database* tab (no editing and no save from the web).
* **jpg / gif / mp4**: `media(kind, name, mime, bytes blob)`, placed on pages through `page_media(slug, media_id, position)`.
  14 jpg, 14 gif and 2 mp4 are stored once and shared by all software engineering and computer science; page *i* starts its gif stack with gif *i*.
* The first start creates the schema and fills it from `assets/` (`Db._seedIfEmpty`). Afterwards the ui reads only from the database.
  `Db.addMedia(kind, name, bytes, slug: ...)` stores further files.
* mp4 playback: bytes are written to a temp file (mobile/desktop) or wrapped in a Blob url (web), see `lib/services/video_source_*.dart`.

## Execute

```
flutter pub get
flutter run -d chrome          # or windows / macos / linux / an emulator
```











