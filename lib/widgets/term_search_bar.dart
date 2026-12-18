import 'package:anim_search_bar/anim_search_bar.dart';
import 'package:flutter/material.dart' as m;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as mu;
import 'package:multi_dropdown/multi_dropdown.dart';

import '../app_state.dart';

const Color kWisteria = Color(0xFFC9A0DC);
const Color kMediumAquamarine = Color(0xFF66CDAA);
const Color _ink = Color(0xFF1B1B1B);

class TermSearchBar extends StatefulWidget {
  final List<String> terms;
  final List<String> suggestions;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<List<String>> onTermsChanged;

  const TermSearchBar({
    super.key,
    required this.terms,
    required this.suggestions,
    required this.onQueryChanged,
    required this.onTermsChanged,
  });

  @override
  State<TermSearchBar> createState() => _TermSearchBarState();
}

class _TermSearchBarState extends State<TermSearchBar> {
  final _search = TextEditingController();
  final _terms = MultiSelectController<String>();
  String _lastText = '';
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(_onText);
  }

  void _onText() {
    final t = _search.text;
    if (t == _lastText) return; 
    _lastText = t;
    widget.onQueryChanged(t);
    setState(() => _open = t.trim().isNotEmpty);
  }

  @override
  void dispose() {
    _search.removeListener(_onText);
    _search.dispose();
    _terms.dispose();
    super.dispose();
  }

  List<String> _matches() {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final seen = <String>{};
    final out = <String>[];
    for (final s in widget.suggestions) {
      if (s.toLowerCase().contains(q) && s.toLowerCase() != q && seen.add(s)) out.add(s);
    }
    return out;
  }

  void _close() {
    if (_open) setState(() => _open = false);
  }

  void _pick(String word) {
    _search.value = TextEditingValue(text: word, selection: TextSelection.collapsed(offset: word.length));
    setState(() => _open = false);
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppState.dark.value;
    final bg = dark ? kMediumAquamarine : kWisteria;

    final marked = Color.lerp(bg, const Color(0xFF000000), 0.22)!;
    final matches = _open ? _matches() : const <String>[];

    return LayoutBuilder(
      builder: (context, c) {
        final barWidth = c.maxWidth.isFinite ? c.maxWidth.clamp(200.0, 520.0).toDouble() : 320.0;
        return TapRegion(
          onTapOutside: (_) => _close(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              m.Theme(
                data: m.ThemeData(brightness: Brightness.light),
                child: m.Material(
                  type: m.MaterialType.transparency,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimSearchBar(
                      width: barWidth,
                      textController: _search,
                      color: bg,
                      textFieldColor: bg,
                      searchIconColor: _ink,
                      textFieldIconColor: _ink,
                      helpText: 'Search products…',
                      style: const TextStyle(color: _ink),
                      closeSearchOnSuffixTap: true,
                      onSuffixTap: () {
                        _search.clear();
                        _close();
                      },
                      onSubmitted: (v) {
                        widget.onQueryChanged(v);
                        _close();
                      },
                    ),
                  ),
                ),
              ),
              if (matches.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: barWidth,
                    margin: const EdgeInsets.only(top: 6),
                    constraints: const BoxConstraints(maxHeight: 220),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 8, offset: Offset(0, 3))],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics: const ClampingScrollPhysics(),
                        itemCount: matches.length,
                        itemBuilder: (context, i) => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _pick(matches[i]),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                            child: Text(
                              matches[i].toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: _ink, fontSize: 14, decoration: TextDecoration.none),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
           
              mu.Theme(
                data: mu.ThemeData(brightness: Brightness.light),
                child: mu.Material(
                  type: mu.MaterialType.transparency,
                  child: MultiDropdown<String>(
                    controller: _terms,
                    items: [for (final t in widget.terms) DropdownItem(label: t, value: t)],
                    searchEnabled: true,
                    searchDecoration: SearchFieldDecoration(hintText: 'Search terms…'),
                    fieldDecoration: FieldDecoration(
                      hintText: 'Terms',
                      backgroundColor: bg,
                      suffixIcon: const Icon(mu.Icons.keyboard_arrow_down_rounded, color: _ink),
                    ),
                    chipDecoration: ChipDecoration(
                      backgroundColor: marked,
                      labelStyle: const TextStyle(color: _ink),
                      spacing: 6,
                      runSpacing: 6,
                    ),
                    dropdownDecoration: DropdownDecoration(backgroundColor: bg, maxHeight: 260, marginTop: 4),
                    dropdownItemDecoration: DropdownItemDecoration(
                      backgroundColor: bg,
                      selectedBackgroundColor: marked,
                      textColor: _ink,
                      selectedTextColor: _ink,
                      selectedIcon: const Icon(mu.Icons.check_circle, color: _ink),
                    ),
                    onSelectionChange: (selected) => widget.onTermsChanged(List<String>.of(selected)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
