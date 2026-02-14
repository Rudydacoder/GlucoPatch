import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/gamification/presentation/providers/gamification_provider.dart';
import 'package:glucopatch/features/gamification/presentation/pages/achievements_screen.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class HealthScoreCard extends ConsumerWidget {
  const HealthScoreCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gamificationProvider);
    final score = gameState.healthScore;
    final data = gameState.dailyData;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AchievementsScreen()),
        );
      },
      child: NeumorphicCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🏆 Your Health Score',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getTextPrimary(isDark),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rank: Top 12% of users',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.getTextSecondary(isDark),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$score',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                    const Text('⭐⭐⭐⭐⭐', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Text(
                  'Streak: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${data.streakDays} days above 800 🔥',
                  style: const TextStyle(color: Colors.orange),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Score Breakdown:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.getTextSecondary(isDark),
              ),
            ),
            const SizedBox(height: 8),
            _buildScoreItem(
              "+ ${((data.tirPercent - 70) * 2).toInt()}",
              "Time in Range (${data.tirPercent.toInt()}%)",
              AppColors.success,
            ),
            _buildScoreItem("+ 50", "All tests completed", AppColors.success),
            _buildScoreItem(
              "+ ${data.mealsLogged * 10}",
              "Meals logged (${data.mealsLogged})",
              AppColors.primaryAccent,
            ),
            if (data.spikesOver50 > 0)
              _buildScoreItem(
                "- ${data.spikesOver50 * 15}",
                "${data.spikesOver50} spike event(s)",
                AppColors.danger,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreItem(String points, String description, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  points,
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  textAlign: TextAlign.right,
                ),
              ),
              const SizedBox(width: 12),
              Text(description),
            ],
          ),
        ],
      ),
    );
  }
}
