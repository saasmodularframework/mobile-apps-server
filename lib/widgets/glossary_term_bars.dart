import 'package:flutter/widgets.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

const List<String> kGlossaryTerms = ['React Native', 'Flutter', 'Android', 'iOS', 'Blazor'];

const List<Color> kGlossaryTermColors = [
  Color(0xFFDBEEFF), 
  Color(0xFFBED8F0), 
  Color(0xFFA5BED5), 
  Color(0xFF89A2B8), 
  Color(0xFF6C8399), 
];

const double kDispersionPercent = 0.0002;

double glossaryPercent(int index, int term) =>
    index == 15 ? kDispersionPercent : (55 + ((index * 7 + term * 13 + index * term * 3) % 41)) / 100;

String glossaryPercentLabel(double p) => p < 0.01 ? '${(p * 100).toStringAsFixed(2)}%' : '${(p * 100).round()}%';

class GlossaryTermBars extends StatelessWidget {
  final int index;
  const GlossaryTermBars({super.key, required this.index});

  @override
  Widget build(BuildContext context) => Table(
        columnWidths: const {
          0: FixedColumnWidth(112),
          1: FlexColumnWidth(),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (var t = 0; t < kGlossaryTerms.length; t++)
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    kGlossaryTerms[t],
                    style: TextStyle(
                      color: kGlossaryTermColors[t],
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: LinearPercentIndicator(
                    percent: glossaryPercent(index, t),
                    lineHeight: 10,
                    padding: EdgeInsets.zero,
                    barRadius: const Radius.circular(5),
                    progressColor: kGlossaryTermColors[t],
                    backgroundColor: kGlossaryTermColors[t].withValues(alpha: 0.18),
                    animation: true,
                    animationDuration: 700,
                    trailing: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        glossaryPercentLabel(glossaryPercent(index, t)),
                        style: TextStyle(
                          color: kGlossaryTermColors[t],
                          fontSize: 12,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      );
}
