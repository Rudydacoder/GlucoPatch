import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider for the service
final glucoBluetoothProvider = Provider<GlucoBluetoothService>((ref) {
  return GlucoBluetoothService();
});

// Provider for scan results
final scanResultsProvider = StreamProvider<List<ScanResult>>((ref) {
  return FlutterBluePlus.scanResults;
});

class GlucoBluetoothService {
  // UUIDs for GlucoPatch Service and Characteristics (Mock UUIDs for now)
  static const String serviceUuid =
      "00001808-0000-1000-8000-00805f9b34fb"; // Glucose Service
  static const String characteristicUuid =
      "00002a18-0000-1000-8000-00805f9b34fb"; // Glucose Measurement

  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _measurementCharacteristic;

  // Start scanning
  Future<void> startScan() async {
    // Check if Bluetooth is on
    if (await FlutterBluePlus.adapterState.first == BluetoothAdapterState.on) {
      // Start scanning for 15 seconds
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
    } else {
      throw Exception('Bluetooth is off');
    }
  }

  // Stop scanning
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  // Connect to device
  Future<void> connect(BluetoothDevice device) async {
    // Using License.free for personal/academic use as per flutter_blue_plus terms
    // ignore: deprecated_member_use
    await device.connect(autoConnect: false, license: License.free);
    _connectedDevice = device;
    await _discoverServices();
  }

  // Discover services and characteristics
  Future<void> _discoverServices() async {
    if (_connectedDevice == null) return;

    List<BluetoothService> services = await _connectedDevice!
        .discoverServices();
    for (var service in services) {
      if (service.uuid.toString() == serviceUuid) {
        for (var characteristic in service.characteristics) {
          if (characteristic.uuid.toString() == characteristicUuid) {
            _measurementCharacteristic = characteristic;
            // Subscribe to notifications
            await _measurementCharacteristic!.setNotifyValue(true);
            _measurementCharacteristic!.lastValueStream.listen((value) {
              // Handle incoming data
              _parseGlucoseData(value);
            });
          }
        }
      }
    }
  }

  void _parseGlucoseData(List<int> value) {
    // Parser logic for Glucose Measurement Characteristic (0x2A18)
    // This is complex bit manipulation, for now we will just log/stub
    // print("Received data: $value");
  }

  // Disconnect
  Future<void> disconnect() async {
    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
      _connectedDevice = null;
    }
  }
}
