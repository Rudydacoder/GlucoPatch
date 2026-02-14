import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/scan/domain/models/scan_state.dart';
import 'package:glucopatch/features/scan/presentation/providers/scan_provider.dart';
import 'package:glucopatch/features/device/presentation/widgets/ampule_cross_section.dart';

class DeviceScreen extends ConsumerStatefulWidget {
  const DeviceScreen({super.key});

  @override
  ConsumerState<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends ConsumerState<DeviceScreen>
    with TickerProviderStateMixin {
  // Inventory State (Mock)
  int pilocarpineDoses = 76;
  int wasteWickCapacity = 24;
  String ampuleStatus = 'FRESH';
  double batteryLevel = 0.92;

  late AnimationController _pulseController;
  late Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _loadState();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    // Basic mock persistence for demo
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanProvider);
    final notifier = ref.read(scanProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent, // Allow ThemeScaffold gradient
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: _buildHeader(isDark),
            ),

            // KPI Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildKPIRow(isDark),
            ),

            const SizedBox(height: 16), // Spacing
            // Central 3D Area (Expanded to fill space)
            Expanded(child: _buildCenterStage(scanState, isDark)),

            // Action Button Area
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: _buildActionArea(scanState, notifier, isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'GlucoPatch Device',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.getTextPrimary(isDark),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.green),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: const Row(
            children: [
              Icon(Icons.bluetooth_connected, size: 16, color: Colors.green),
              SizedBox(width: 4),
              Text(
                'CONNECTED',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKPIRow(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildGlassKPICard(
          'Battery',
          '${(batteryLevel * 100).toInt()}%',
          Icons.battery_full,
          Colors.green,
          isDark,
        ),
        _buildGlassKPICard(
          'Pilocarpine',
          '$pilocarpineDoses%',
          Icons.water_drop,
          Colors.blue,
          isDark,
        ),
        _buildGlassKPICard(
          'Waste Wick',
          '$wasteWickCapacity%',
          Icons.delete_outline,
          Colors.orange,
          isDark,
        ),
        _buildGlassKPICard(
          'Ampule',
          ampuleStatus,
          Icons.science,
          Colors.purple,
          isDark,
        ),
      ],
    );
  }

  Widget _buildGlassKPICard(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      width: 80, // Fixed width for uniformity
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withOpacity(0.3)
            : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.1)
              : Colors.grey.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(4, 4),
            blurRadius: 10,
          ),
          if (!isDark)
            BoxShadow(
              color: Colors.white.withOpacity(0.8),
              offset: const Offset(-4, -4),
              blurRadius: 10,
            ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14, // Adjusted for space
              color: AppColors.getTextPrimary(isDark),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 9, // Smaller font for label
              color: AppColors.getTextSecondary(isDark),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCenterStage(ScanState state, bool isDark) {
    if (state.phase == ScanPhase.idle) {
      return Center(
        child: FittedBox(
          fit: BoxFit.contain, // Ensure it scales correctly without overflow
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 500, maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height:
                      300, // Explicit height for AspectRatio to work against
                  child: const AmpuleCrossSection(
                    scanState: ScanState(
                      phase: ScanPhase.idle,
                      statusMessage: 'Ready',
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "Ready to Scan",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.getTextPrimary(isDark),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else if (state.phase == ScanPhase.completed) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: _buildResultView(state, isDark),
      );
    }

    // Active Scan View
    return Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 300, child: AmpuleCrossSection(scanState: state)),
            const SizedBox(height: 24),
            // Phase Name
            Text(
              _getPhaseName(state.phase).toUpperCase(),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: AppColors.getTextSecondary(isDark),
              ),
            ),
            const SizedBox(height: 8),
            // Progress Bar
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                value: state.progress,
                backgroundColor: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getPhaseColor(state.phase),
                ),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            // Time Remaining
            Text(
              '${state.timeRemaining}s remaining',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.getTextSecondary(isDark),
              ),
            ),
            const SizedBox(height: 16),
            // Status Message
            Text(
              state.statusMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _getPhaseColor(state.phase),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultView(ScanState state, bool isDark) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const Text(
            "✅ Test Complete",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 16),
          // Large Glucose Value
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                state.resultValue?.toInt().toString() ?? "--",
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getTextPrimary(isDark),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  Text(
                    "mg/dL",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getTextSecondary(isDark),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_upward,
                    color: Colors.orange,
                    size: 24,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Technical Stats
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Colors.black.withOpacity(0.3) : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  "Raw Signal",
                  "${state.rawSignal?.toStringAsFixed(1)} µA",
                  isDark,
                ),
                _buildStatItem(
                  "Calibrated",
                  "${state.resultValue?.toInt()}",
                  isDark,
                ),
                _buildStatItem(
                  "Correction",
                  "${state.calibrationCorrection != null && state.calibrationCorrection! > 0 ? '+' : ''}${state.calibrationCorrection ?? 0} mg/dL",
                  isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Smart Detective
          _buildInsightCard(
            "🔍 Smart Detective Says:",
            state.smartDetectiveInsight ?? "No insights available.",
            Colors.blue.shade50,
            Colors.blue.shade800,
            isDark,
          ),
          const SizedBox(height: 12),
          // Recommendation
          _buildInsightCard(
            "💡 Recommendation:",
            state.recommendation ?? "No data.",
            Colors.orange.shade50,
            Colors.orange.shade800,
            isDark,
          ),
          const SizedBox(height: 16),
          // Ampule Warning
          if (ampuleStatus == 'USED')
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50.withOpacity(isDark ? 0.2 : 1.0),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Ampule Status: USED",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        Text(
                          "Replace before next test",
                          style: TextStyle(fontSize: 12, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, bool isDark) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.getTextPrimary(isDark),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: AppColors.getTextSecondary(isDark),
          ),
        ),
      ],
    );
  }

  Widget _buildInsightCard(
    String title,
    String content,
    Color bg,
    Color text,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? bg.withOpacity(0.15) : bg,
        borderRadius: BorderRadius.circular(12),
        border: isDark ? Border.all(color: bg.withOpacity(0.3)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            content,
            style: TextStyle(
              color: (isDark ? Colors.white : text).withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  String _getPhaseName(ScanPhase phase) {
    switch (phase) {
      case ScanPhase.bioimpedance:
        return "Bioimpedance Check";
      case ScanPhase.sweatInduction:
        return "Sweat Induction";
      case ScanPhase.collection:
        return "Sample Collection";
      case ScanPhase.reaction:
        return "Ampule Reaction";
      case ScanPhase.processing:
        return "Signal Processing";
      case ScanPhase.calibration:
        return "Calibration";
      default:
        return "";
    }
  }

  Color _getPhaseColor(ScanPhase phase) {
    switch (phase) {
      case ScanPhase.bioimpedance:
        return Colors.orange;
      case ScanPhase.sweatInduction:
        return Colors.blue;
      case ScanPhase.collection:
        return Colors.blueAccent;
      case ScanPhase.reaction:
        return Colors.purple;
      case ScanPhase.processing:
        return Colors.green;
      case ScanPhase.calibration:
        return Colors.teal;
      case ScanPhase.completed:
        return Colors.green;
      default:
        return AppColors.primaryAccent;
    }
  }

  Widget _buildActionArea(ScanState state, ScanNotifier notifier, bool isDark) {
    // Only show big button when actionable
    if (state.phase == ScanPhase.idle || state.phase == ScanPhase.completed) {
      bool isAmpuleUsed = ampuleStatus == 'USED';

      if (isAmpuleUsed) {
        return _buildGradientButton(
          text: 'Replace Ampule (₹15)',
          colors: [Colors.orange.shade400, Colors.orange.shade700],
          onPressed: () {
            setState(() {
              ampuleStatus = 'FRESH';
              wasteWickCapacity = 0;
            });
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Ampule Replaced!')));
          },
          shouldPulse: true, // Pulse to draw attention
        );
      }

      final isRunning =
          state.phase != ScanPhase.idle && state.phase != ScanPhase.completed;
      if (isRunning)
        return const SizedBox.shrink(); // Hide button scanning logic handled elsewhere by cancel button below? No, wait.
      // Wait, original logic had Cancel button outside. Let's stick to the prompt structure.
      // Prompt says: "Place the 'Run Test' button at the bottom... do not let it overlap."
      // The current block is for Idle/Completed. If running, we show Cancel.

      return _buildGradientButton(
        text: state.phase == ScanPhase.completed
            ? 'Run Another Test'
            : 'Run Test',
        // InsightHub Blue Gradient
        colors: [const Color(0xFF2D60FF), const Color(0xFF4A90E2)],
        onPressed: () {
          notifier.startScan();
          if (state.phase == ScanPhase.completed) {
            setState(() {
              pilocarpineDoses--;
              wasteWickCapacity += 2;
              if (wasteWickCapacity > 30) ampuleStatus = 'USED';
            });
          }
        },
        shouldPulse: ampuleStatus == 'FRESH' && state.phase == ScanPhase.idle,
      );
    }

    // Cancel Button for Active State
    return _buildGradientButton(
      text: 'Cancel Test',
      colors: [Colors.red.shade400, Colors.red.shade700],
      onPressed: () {
        notifier.reset();
      },
      shouldPulse: false,
    );
  }

  Widget _buildGradientButton({
    required String text,
    required List<Color> colors,
    required VoidCallback onPressed,
    bool shouldPulse = false,
  }) {
    return Center(
      // Center horizontally
      child: ScaleTransition(
        scale: shouldPulse ? _pulseScale : const AlwaysStoppedAnimation(1.0),
        child: Container(
          width: 320, // Fixed Width
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.first.withOpacity(0.4),
                offset: const Offset(0, 8),
                blurRadius: 20,
                spreadRadius: -5,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onPressed,
              child: Center(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
