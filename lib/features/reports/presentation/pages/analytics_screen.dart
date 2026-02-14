import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/health_integration/presentation/pages/patterns_screen.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedRange = '7D';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent, // Allow ThemeScaffold gradient
      appBar: AppBar(
        title: Text(
          'Health Analytics',
          style: TextStyle(color: AppColors.getTextPrimary(isDark)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.getTextPrimary(isDark)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: DropdownButton<String>(
              value: _selectedRange,
              underline: const SizedBox(),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.primaryAccent,
              ),
              dropdownColor: isDark ? AppColors.darkCardSurface : Colors.white,
              style: TextStyle(
                color: AppColors.getTextPrimary(isDark),
                fontWeight: FontWeight.bold,
              ),
              items: ['7D', '14D', '30D', '90D'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedRange = newValue!;
                });
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildStatGrid(isDark),
            const SizedBox(height: 24),
            Text(
              'Glucose Trends',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.getTextPrimary(isDark),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: NeumorphicCard(
                padding: const EdgeInsets.all(16),
                child: LineChart(_buildChartData(isDark)),
              ),
            ),
            const SizedBox(height: 24),
            _buildSleepCorrelationCard(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildStatGrid(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Avg Glucose',
            '115',
            'mg/dL',
            Colors.green,
            isDark,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'GMI',
            '6.1',
            '%',
            AppColors.primaryAccent,
            isDark,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Variability',
            '18',
            '%',
            AppColors.warning,
            isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    String unit,
    Color color,
    bool isDark,
  ) {
    return NeumorphicCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.getTextSecondary(isDark),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.getTextSecondary(isDark),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSleepCorrelationCard(bool isDark) {
    return NeumorphicCard(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.deepPurple.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.auto_awesome, color: Colors.deepPurple),
        ),
        title: Text(
          'AI Patterns Insights',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.getTextPrimary(isDark),
          ),
        ),
        subtitle: Text(
          'View correlations between glucose, sleep, and activity.',
          style: TextStyle(color: AppColors.getTextSecondary(isDark)),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: AppColors.getTextSecondary(isDark),
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const PatternsScreen()),
          );
        },
      ),
    );
  }

  LineChartData _buildChartData(bool isDark) {
    return LineChartData(
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: const [
            FlSpot(0, 110),
            FlSpot(1, 130),
            FlSpot(2, 100),
            FlSpot(3, 150),
            FlSpot(4, 120),
            FlSpot(5, 90),
            FlSpot(6, 110),
          ],
          isCurved: true,
          gradient: LinearGradient(
            colors: isDark
                ? [AppColors.neonCyan, AppColors.primaryAccent]
                : [AppColors.primaryAccent, AppColors.primaryAccent],
          ),
          barWidth: 3,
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
                  : [
                      AppColors.primaryAccent.withOpacity(0.1),
                      AppColors.primaryAccent.withOpacity(0.05),
                    ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }
}
