import 'dart:async';

import 'package:flutter/material.dart' show Scaffold;
import 'package:flutter/widgets.dart';
import 'package:line_icons/line_icons.dart';
import 'package:navigation_panel/navigation_panel.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../app_state.dart';
import '../routes.dart';
import '../theme/app_background.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import 'breadcrumb.dart';
import 'core_spiral.dart';
import 'footer.dart';

class PageShell extends StatefulWidget {
  final String title;
  final List<Crumb> crumbs;
  final Widget child;

  const PageShell({super.key, required this.title, required this.crumbs, required this.child});

  @override
  State<PageShell> createState() => _PageShellState();
}

class _PageShellState extends State<PageShell> {
  final GlobalKey<EndDockedAnimatedNavState> _navKey = GlobalKey();

  bool _ready = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0x00000000),
        floatingActionButton: EndDockedAnimatedNav(
          key: _navKey,
          menuBgColor: AppColors.navy,
          menuOpenIcon: Icon(LineIcons.bars, color: AppColors.light),
          menuCloseIcon: Icon(LineIcons.times, color: AppColors.light),
          navItems: [
            MenuNavItem(onTap: () => navigate(context, Routes.home), icon: LineIcons.home),
            MenuNavItem(onTap: () => navigate(context, Routes.about), icon: LineIcons.infoCircle),
            MenuNavItem(onTap: () => navigate(context, Routes.services), icon: LineIcons.cogs),
            MenuNavItem(onTap: () => navigate(context, Routes.caseStudies), icon: LineIcons.briefcase),
            MenuNavItem(onTap: () => navigate(context, Routes.library), icon: LineIcons.archive),
            MenuNavItem(onTap: () => navigate(context, Routes.history), icon: LineIcons.history),
            MenuNavItem(onTap: () => navigate(context, Routes.geometry), icon: LineIcons.cube),
            MenuNavItem(onTap: () => navigate(context, Routes.documents.first.$2), icon: LineIcons.fileAlt),
            MenuNavItem(onTap: () => AppState.dark.value = !AppState.dark.value, icon: LineIcons.adjust),
          ],
        ),
        body: Stack(
          children: [
            const Positioned.fill(child: AppBackground(child: SizedBox.expand())),
            Positioned.fill(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TitleBar(title: widget.title),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 96),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1100),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: AppBreadcrumb(crumbs: widget.crumbs)),
                                  const SizedBox(width: 12),
                                  const SquareSwitcher(),
                                ],
                              ),
                              widget.child,
                              const AppFooter(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: _ready,
                child: AnimatedOpacity(
                  opacity: _ready ? 0 : 1,
                  duration: const Duration(milliseconds: 350),
                  child: const AppBackground(child: Center(child: PageLoader())),
                ),
              ),
            ),
          ],
        ),
      );
}


class _TitleBar extends StatelessWidget {
  final String title;
  const _TitleBar({required this.title});

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(
            color: AppColors.navy,
            border: Border(bottom: BorderSide(color: AppColors.light, width: 2)),
          ),
          child: txt(title.toUpperCase(), size: 13, weight: FontWeight.w700, spacing: 3, maxLines: 1),
        ),
      );
}
