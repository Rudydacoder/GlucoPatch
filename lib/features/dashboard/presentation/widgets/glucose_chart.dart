import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class GlucoseChart extends StatefulWidget {
  const GlucoseChart({super.key});

  @override
  State<GlucoseChart> createState() => _GlucoseChartState();
}

class _GlucoseChartState extends State<GlucoseChart> {
  String _selectedRange = '1H';

  @override
  Widget build(BuildContext context) {
    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Glucose Trend',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              _buildRangeSelector(),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(height: 200, child: LineChart(_mainData())),
        ],
      ),
    );
  }

  Widget _buildRangeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: ['1H', '24H', '7D', '30D'].map((range) {
          final isSelected = _selectedRange == range;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedRange = range;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                range,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.primaryAccent
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  LineChartData _mainData() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 40,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.grey.withOpacity(0.1),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: (value, meta) =>
                bottomTitleWidgets(value, meta, isDark),
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 40,
            reservedSize: 42,
            getTitlesWidget: (value, meta) =>
                leftTitleWidgets(value, meta, isDark),
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: 11,
      minY: 40,
      maxY: 200,
      lineBarsData: [
        LineChartBarData(
          spots: const [
            FlSpot(0, 90),
            FlSpot(1, 95),
            FlSpot(2, 110),
            FlSpot(3, 135),
            FlSpot(4, 120),
            FlSpot(5, 100),
            FlSpot(6, 90),
            FlSpot(7, 85),
            FlSpot(8, 105),
            FlSpot(9, 130),
            FlSpot(10, 145),
            FlSpot(11, 125),
          ],
          isCurved: true,
          gradient: LinearGradient(
            colors: isDark
                ? [AppColors.neonCyan, AppColors.primaryAccent]
                : AppColors.chartGradient,
          ),
          barWidth: 4,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: isDark
                  ? [
                      AppColors.neonCyan.withOpacity(0.3),
                      AppColors.neonCyan.withOpacity(0.0),
                    ]
                  : AppColors.chartGradient
                        .map((color) => color.withOpacity(0.1))
                        .toList(),
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }

  Widget bottomTitleWidgets(double value, TitleMeta meta, bool isDark) {
    final style = TextStyle(
      color: AppColors.getTextSecondary(isDark),
      fontWeight: FontWeight.bold,
      fontSize: 10,
    );
    Widget text;
    switch (value.toInt()) {
      case 0:
        text = Text('12AM', style: style);
        break;
      case 5:
        text = Text('6AM', style: style);
        break;
      case 10:
        text = Text('12PM', style: style);
        break;
      default:
        text = Text('', style: style);
        break;
    }
    return SideTitleWidget(meta: meta, child: text);
  }

  Widget leftTitleWidgets(double value, TitleMeta meta, bool isDark) {
    final style = TextStyle(
      color: AppColors.getTextSecondary(isDark),
      fontWeight: FontWeight.bold,
      fontSize: 10,
    );
    return Text('${value.toInt()}', style: style, textAlign: TextAlign.left);
  }
}
