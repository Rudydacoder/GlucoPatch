import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/device/data/services/bluetooth_service.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class DeviceScanScreen extends ConsumerWidget {
  const DeviceScanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanResults = ref.watch(scanResultsProvider);
    final bluetoothService = ref.watch(glucoBluetoothProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Connect GlucoPatch'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              bluetoothService.startScan();
            },
          ),
        ],
      ),
      body: scanResults.when(
        data: (results) {
          if (results.isEmpty) {
            return const Center(
              child: Text('No devices found. Pull to refresh.'),
            );
          }
          return ListView.builder(
            itemCount: results.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final result = results[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NeumorphicCard(
                  child: ListTile(
                    title: Text(
                      result.device.platformName.isNotEmpty
                          ? result.device.platformName
                          : 'Unknown Device',
                    ),
                    subtitle: Text(result.device.remoteId.toString()),
                    trailing: ElevatedButton(
                      onPressed: () {
                        bluetoothService.connect(result.device);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Connecting to ${result.device.platformName}...',
                            ),
                          ),
                        );
                      },
                      child: const Text('Connect'),
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          bluetoothService.startScan();
        },
        child: const Icon(Icons.search),
      ),
    );
  }
}
