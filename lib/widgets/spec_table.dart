import 'package:flutter/material.dart' show Material, MaterialType;
import 'package:flutter/widgets.dart';
import 'package:flutter_advanced_table/flutter_advanced_table.dart' show AdvancedTableWidget;
import 'package:flutter_advanced_table/params.dart' show HeaderBuilder, RowBuilderParams;

import '../theme/app_theme.dart';

/// One row of a [SpecTable]: a field name and its value.
class SpecRow {
  final String field, value;

  /// Keep the value's own letter case (identifiers) instead of upper-casing it.
  final bool keepCase;
  const SpecRow(this.field, this.value, {this.keepCase = false});
}

/// Two-column specification table built with `flutter_advanced_table`.
///
/// `AdvancedTableWidget` fills the height it is given (it contains an `Expanded`
/// list), but the pages scroll vertically and give no height. Every row has a fixed
/// height here, so the table's own height is computed from the number of rows.
class SpecTable extends StatefulWidget {
  final List<String> head;
  final List<SpecRow> rows;

  /// Relative width of the two columns.
  final List<int> flex;

  const SpecTable({super.key, required this.head, required this.rows, this.flex = const [1, 2]});

  @override
  State<SpecTable> createState() => _SpecTableState();
}

class _SpecTableState extends State<SpecTable> {
  static const double _headHeight = 36;
  static const double _rowHeight = 38;

  // The table adds 10 above the header and 10 between header and rows; paddings
  // that it would add itself are zeroed below, so this is the exact total.
  static const double _chrome = 20;

  // Each row's decoration draws a 0.5 border on every side, which adds 1 to its height.
  static const double _rowBorder = 1;

  final ValueNotifier<bool> _loading = ValueNotifier(false);

  @override
  void dispose() {
    _loading.dispose();
    super.dispose();
  }

  Widget _cell(int column, String text, {bool bold = false, bool keepCase = false, Color? color}) => Expanded(
        flex: widget.flex[column],
        child: SizedBox(
          height: _rowHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: txt(
                text,
                size: 12,
                weight: bold ? FontWeight.w700 : FontWeight.w400,
                spacing: bold ? 1.5 : 0.3,
                color: color,
                keepCase: keepCase,
                maxLines: 1,
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final border = AppColors.light.withValues(alpha: 0.55);
    final height = _chrome + _headHeight + widget.rows.length * (_rowHeight + _rowBorder) + 2;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SizedBox(
        height: height,
        // The table's inner list must not pick up the page's scroll controller.
        child: PrimaryScrollController.none(
          child: Material(
            type: MaterialType.transparency,
            child: AdvancedTableWidget(
              items: widget.rows,
              headerItems: widget.head,
              isLoadingAll: _loading,
              fullLoadingPlaceHolder: const SizedBox.shrink(),
              addSpacerToActions: false,
              elementsPadding: EdgeInsets.zero,
              outterHeaderPadding: EdgeInsets.zero,
              outterRowsPadding: EdgeInsets.zero,
              headerDecoration: BoxDecoration(color: AppColors.burgundy),
              rowDecorationBuilder: (index, hover) => BoxDecoration(
                color: hover ? AppColors.burgundy.withValues(alpha: 0.45) : (index.isEven ? AppColors.navy : AppColors.ink),
                border: Border.all(color: border, width: 0.5),
                borderRadius: BorderRadius.zero,
              ),
              headerBuilder: (context, HeaderBuilder h) => Expanded(
                flex: widget.flex[h.index],
                child: SizedBox(
                  height: _headHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: txt(
                        '${h.value}',
                        size: 11.5,
                        weight: FontWeight.w700,
                        spacing: 1.5,
                        color: AppColors.paper,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ),
              rowElementsBuilder: (context, RowBuilderParams r) {
                final row = widget.rows[r.index];
                return [
                  _cell(0, row.field, bold: true, color: AppColors.light),
                  _cell(1, row.value, keepCase: row.keepCase, color: AppColors.cream),
                ];
              },
            ),
          ),
        ),
      ),
    );
  }
}
