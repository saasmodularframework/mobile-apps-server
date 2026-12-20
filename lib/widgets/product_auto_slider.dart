import 'dart:async';

import 'package:flutter/widgets.dart';

import '../data/products_seed.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import 'liquid_snack.dart';

class ProductAutoSlider extends StatefulWidget {
  final Duration interval;
  const ProductAutoSlider({super.key, this.interval = const Duration(seconds: 4)});

  @override
  State<ProductAutoSlider> createState() => _ProductAutoSliderState();
}

class _ProductAutoSliderState extends State<ProductAutoSlider> {
  static final int _n = seedProducts.length;
  late final PageController _pc = PageController(initialPage: _n * 1000, viewportFraction: 0.84);
  Timer? _timer;
  int _page = _n * 1000;
  bool _hover = false, _touch = false;

  int get _index => _page % _n;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) {
      if (!mounted || _hover || _touch || !_pc.hasClients) return;
      _pc.nextPage(duration: const Duration(milliseconds: 700), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pc.dispose();
    super.dispose();
  }

  void _onPage(int page) {
    if (page == _page) return;
    setState(() => _page = page);
    final p = seedProducts[_index];
    showLiquidSuccess(
      context,
      title: '${p.name}${p.mark}',
      message: _short(p.purpose, MediaQuery.sizeOf(context).width < 420 ? 44 : 70),
    );
  }

  static String _short(String s, int max) => s.length <= max ? s : '${s.substring(0, max - 1).trimRight()}\u2026';

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MouseRegion(
            onEnter: (_) => _hover = true,
            onExit: (_) => _hover = false,
            child: Listener(
              onPointerDown: (_) => _touch = true,
              onPointerUp: (_) => _touch = false,
              onPointerCancel: (_) => _touch = false,
              child: SizedBox(
                height: 176,
                child: PageView.builder(
                  controller: _pc,
                  onPageChanged: _onPage,
                  itemBuilder: (context, page) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _Slide(product: seedProducts[page % _n]),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [
            txt('${_index + 1} / $_n', size: 11, spacing: 1.2, keepCase: true),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: AppColors.light.withValues(alpha: 0.25)),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (_index + 1) / _n,
                    child: DecoratedBox(decoration: BoxDecoration(color: AppColors.light)),
                  ),
                ),
              ),
            ),
          ]),
        ],
      );
}

class _Slide extends StatelessWidget {
  final SeedProduct product;
  const _Slide({required this.product});

  @override
  Widget build(BuildContext context) {
    final p = product;
    final tags = p.tagList.take(4).toList();
    return Semantics(
      button: true,
      label: '${p.name}${p.mark}',
      child: AppTap(
        onTap: () => navigate(context, Routes.page(p.slug)),
        child: AppFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(child: txt('${p.name}${p.mark}', size: 16, weight: FontWeight.w700, spacing: 1.5, color: AppColors.light, maxLines: 1)),
                txt('v${p.version}${p.startYear == null ? '' : ' \u00B7 ${p.startYear}'}', size: 11, keepCase: true),
              ]),
              const SizedBox(height: 8),
              Expanded(child: txt(p.purpose, size: 12, height: 1.4, keepCase: true, maxLines: 3)),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [for (final t in tags) AppTag(t)]),
            ],
          ),
        ),
      ),
    );
  }
}
