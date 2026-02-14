import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';
import 'package:glucopatch/shared/widgets/primary_button.dart';
import 'package:intl/intl.dart';

class HardwareStatusScreen extends ConsumerStatefulWidget {
  const HardwareStatusScreen({super.key});

  @override
  ConsumerState<HardwareStatusScreen> createState() =>
      _HardwareStatusScreenState();
}

class _HardwareStatusScreenState extends ConsumerState<HardwareStatusScreen> {
  // Mock Data (matches user request)
  double pilocarpineLevel = 0.76; // 380/500
  int totalPilocarpineDoses = 500;

  bool isAmpuleUsed = true; // "Status: USED ✗" from request
  DateTime lastAmpuleTest = DateTime.now().subtract(const Duration(hours: 2));

  double wasteWickLevel = 0.24; // 12/50
  int totalWasteCapacity = 50;

  double batteryLevel = 0.92;
  int batteryEstimatedTests = 840;

  // Cost Mock
  int testsThisMonth = 112;
  final int ampuleCostPerTest = 15;
  final int fingerstickCostPerTest = 25;
  final int cgmMonthlyCost = 2400; // Estimated monthly cost for CGM comparison

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Hardware Status',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.textSecondary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Header
          const Text(
            'GlucoPatch Device Status',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Connected: GP-X400",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryAccent,
            ),
          ),
          const SizedBox(height: 24),

          // 1. Pilocarpine Reservoir
          _buildStatusCard(
            title: "Pilocarpine Reservoir",
            icon: Icons.water_drop,
            iconColor: Colors.blue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProgressBar(pilocarpineLevel, Colors.blue),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${(pilocarpineLevel * totalPilocarpineDoses).toInt()}/$totalPilocarpineDoses doses (${(pilocarpineLevel * 100).toInt()}%)",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      "Status: Good",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  "Estimated: 95 days left (4 tests/day)", // Mock logic match
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. GOx Enzyme Ampule
          _buildStatusCard(
            title: "GOx Enzyme Ampule",
            icon: Icons.science,
            iconColor: Colors.purple,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text("Status: "),
                    Text(
                      isAmpuleUsed ? "USED ✗" : "FRESH ✓",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isAmpuleUsed ? Colors.red : Colors.green,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "Last Test: ${_getTimeAgo(lastAmpuleTest)}",
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                if (isAmpuleUsed)
                  PrimaryButton(
                    text: "Replace Ampule (Order Now)",
                    color: Colors.orange,
                    onPressed: () {
                      // Mock Order Link
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Ordering Replacement Ampules..."),
                        ),
                      );
                    },
                    isLoading: false,
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 3. Waste Wick
          _buildStatusCard(
            title: "Waste Wick",
            icon: Icons.delete_outline,
            iconColor: Colors.brown,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProgressBar(wasteWickLevel, Colors.brown),
                const SizedBox(height: 8),
                Text(
                  "${(wasteWickLevel * totalWasteCapacity).toInt()}/$totalWasteCapacity capacity (${(wasteWickLevel * 100).toInt()}%)",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Replace in: 38 tests (~9 days)", // Mock matches request
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 4. Battery
          _buildStatusCard(
            title: "Battery",
            icon: Icons.battery_full,
            iconColor: Colors.green,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProgressBar(batteryLevel, Colors.green),
                const SizedBox(height: 8),
                Text(
                  "${(batteryLevel * 100).toInt()}% Charged",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "Estimated: $batteryEstimatedTests tests remaining",
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Cost Tracker
          _buildCostTrackerCard(),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text("Order Supplies"),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text("Usage History"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStatusCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return NeumorphicCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          child,
        ],
      ),
    );
  }

  Widget _buildProgressBar(double value, Color color) {
    return Container(
      height: 12,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [
          BoxShadow(color: Colors.white, offset: Offset(0, 1), blurRadius: 0),
          BoxShadow(
            color: Color(0x1F000000),
            offset: Offset(0, 2),
            blurRadius: 4,
            spreadRadius: 0,
            blurStyle: BlurStyle.inner,
          ),
        ],
      ),
      child: FractionallySizedBox(
        widthFactor: value,
        alignment: Alignment.centerLeft,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.7), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCostTrackerCard() {
    final myCost = testsThisMonth * ampuleCostPerTest;
    final fsCost = testsThisMonth * fingerstickCostPerTest;
    // For CGM simple logic: monthly cost vs my monthly cost
    // Or scale CGM cost to "tests"? CGM is continuous.
    // Let's use the explicit "Saved 720" from prompt:
    // If My Cost = 1680. If Saved 720, then CGM "equivalent" cost was 2400.
    final cgmCost = 2400;

    return NeumorphicCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.savings, color: Colors.green),
              SizedBox(width: 8),
              Text(
                "Cost Tracker (This Month)",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCostRow("Tests completed", "$testsThisMonth", isHeader: false),
          const Divider(),
          _buildCostRow(
            "Ampule Cost",
            "₹${NumberFormat('#,###').format(myCost)}",
            isHeader: true,
            color: AppColors.textPrimary,
          ),
          const SizedBox(height: 8),
          _buildCostRow(
            "vs Fingerstick",
            "Saved ₹${NumberFormat('#,###').format(fsCost - myCost)}",
            isHeader: false,
            color: Colors.green,
          ),
          _buildCostRow(
            "vs CGM",
            "Saved ₹${NumberFormat('#,###').format(cgmCost - myCost)}",
            isHeader: false,
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildCostRow(
    String label,
    String value, {
    bool isHeader = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              color: AppColors.textSecondary,
              fontSize: isHeader ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color ?? AppColors.textPrimary,
              fontSize: isHeader ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inHours < 1) return "${diff.inMinutes} mins ago";
    if (diff.inHours < 24) return "${diff.inHours} hours ago";
    return "${diff.inDays} days ago";
  }
}
