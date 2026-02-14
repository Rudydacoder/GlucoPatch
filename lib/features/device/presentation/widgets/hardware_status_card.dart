import 'package:flutter/material.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class HardwareStatusCard extends StatelessWidget {
  const HardwareStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildStatusItem(
          icon: Icons.water_drop,
          label: 'Pilocarpine Reservoir',
          value: '482/500',
          color: AppColors.primaryAccent,
          percent: 482 / 500,
        ),
        const SizedBox(height: 16),
        _buildStatusItem(
          icon: Icons.delete_outline,
          label: 'Waste Wick Capacity',
          value: '12/50',
          color: AppColors.warning,
          percent: 12 / 50,
        ),
        const SizedBox(height: 16),
        _buildStatusItem(
          icon: Icons.science,
          label: 'Ampule Status',
          value: 'Fresh',
          color: AppColors.success,
          percent: 1.0,
        ),
      ],
    );
  }

  Widget _buildStatusItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required double percent,
  }) {
    return NeumorphicCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    backgroundColor: Colors.grey.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
