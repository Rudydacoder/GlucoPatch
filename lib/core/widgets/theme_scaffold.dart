import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/settings/presentation/providers/settings_provider.dart';

class ThemeScaffold extends ConsumerStatefulWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;

  const ThemeScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
  });

  @override
  ConsumerState<ThemeScaffold> createState() => _ThemeScaffoldState();
}

class _ThemeScaffoldState extends ConsumerState<ThemeScaffold>
    with SingleTickerProviderStateMixin {
  late AnimationController _scanLineController;
  late Animation<double> _scanLineAnimation;
  bool _wasDark = false;

  @override
  void initState() {
    super.initState();
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scanLineAnimation = Tween<double>(begin: -0.2, end: 1.2).animate(
      CurvedAnimation(parent: _scanLineController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(settingsProvider).isDarkMode;

    // Trigger animation on theme switch to Dark Mode
    if (isDark && !_wasDark) {
      _scanLineController.forward(from: 0.0);
    }
    _wasDark = isDark;

    return Scaffold(
      extendBodyBehindAppBar:
          true, // Allow body to show through transparent app bar
      appBar: widget.appBar,
      body: Stack(
        children: [
          // Background
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            decoration: BoxDecoration(
              gradient: isDark
                  ? const RadialGradient(
                      center: Alignment.center,
                      radius: 1.5,
                      colors: [
                        AppColors.darkBackgroundCenter,
                        AppColors.darkBackgroundOuter,
                      ],
                      stops: [0.0, 1.0],
                    )
                  : null, // Default light theme background (usually white/gray)
              color: isDark ? null : AppColors.background,
            ),
            child: SizedBox.expand(child: widget.body),
          ),

          // Scan-line Overlay
          AnimatedBuilder(
            animation: _scanLineController,
            builder: (context, child) {
              if (!_scanLineController.isAnimating)
                return const SizedBox.shrink();
              return Positioned(
                top:
                    MediaQuery.of(context).size.height *
                    _scanLineAnimation.value,
                left: 0,
                right: 0,
                height: 20, // Height of the scan line
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.neonCyan.withOpacity(0.0),
                        AppColors.neonCyan.withOpacity(0.5),
                        AppColors.neonCyan.withOpacity(0.0),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neonCyan.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: widget.bottomNavigationBar,
      floatingActionButton: widget.floatingActionButton,
    );
  }
}
