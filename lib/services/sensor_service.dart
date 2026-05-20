import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class SensorService {
  static BluetoothDevice? _connectedDevice;
  static BluetoothCharacteristic? _dataCharacteristic;
  static StreamSubscription<List<int>>? _dataSubscription;

  static final StreamController<Map<String, double>> _sensorController =
      StreamController<Map<String, double>>.broadcast();

  static Stream<Map<String, double>> get sensorDataStream =>
      _sensorController.stream;

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static bool get isConnected => _connectedDevice != null;

  // =========================
  // BLUETOOTH STATE
  // =========================

  static Future<bool> isBluetoothEnabled() async {
    if (!isSupported) return false;

    try {
      final state = await FlutterBluePlus.adapterState.first;
      return state == BluetoothAdapterState.on;
    } catch (e) {
      debugPrint("Bluetooth state error: $e");
      return false;
    }
  }

  // =========================
  // SCAN DEVICES
  // =========================

  static Future<Stream<List<ScanResult>>> startScan({Duration timeout = const Duration(seconds: 4)}) async {
    if (!isSupported) return;

    try {
      await FlutterBluePlus.stopScan();

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 5),
      );
    } catch (e) {
      debugPrint("Scan error: $e");
    }
  }

  static Stream<List<ScanResult>> get scanResults =>
      FlutterBluePlus.scanResults;

  static Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
    } catch (e) {
      debugPrint("Stop scan error: $e");
    }
  }

  // =========================
  // CONNECT
  // =========================

  static Future<bool> connect(BluetoothDevice device) async {
    if (!isSupported) return false;

    try {
      await disconnect();

      debugPrint("Connecting to ${device.platformName}");

      await device.connect(
        timeout: const Duration(seconds: 10),
      );

      _connectedDevice = device;

      List<BluetoothService> services =
          await device.discoverServices();

      for (final service in services) {
        for (final characteristic in service.characteristics) {
          if (characteristic.properties.notify) {
            _dataCharacteristic = characteristic;

            await characteristic.setNotifyValue(true);

            _dataSubscription =
                characteristic.lastValueStream.listen(
              _handleIncomingData,
              onError: (e) {
                debugPrint("Data stream error: $e");
              },
            );

            debugPrint(
              "Connected to characteristic ${characteristic.uuid}",
            );

            return true;
          }
        }
      }

      debugPrint("No compatible characteristic found");
      return false;
    } catch (e) {
      debugPrint("Connection error: $e");
      return false;
    }
  }

  // =========================
  // HANDLE SENSOR DATA
  // =========================

  static void _handleIncomingData(List<int> value) {
    try {
      if (value.isEmpty) return;

      final jsonString = utf8.decode(value);

      debugPrint("Sensor data: $jsonString");

      final data = jsonDecode(jsonString);

      _sensorController.add({
        'moisture': (data['moisture'] ?? 0).toDouble(),
        'ph': (data['ph'] ?? 7).toDouble(),
        'nitrogen': (data['nitrogen'] ?? 0).toDouble(),
        'phosphorus': (data['phosphorus'] ?? 0).toDouble(),
        'potassium': (data['potassium'] ?? 0).toDouble(),
      });
    } catch (e) {
      debugPrint("JSON parse error: $e");
    }
  }

  // =========================
  // SEND COMMAND
  // =========================

  static Future<void> sendCommand(String command) async {
    try {
      if (_dataCharacteristic == null) return;

      await _dataCharacteristic!.write(
        utf8.encode(command),
      );

      debugPrint("Command sent: $command");
    } catch (e) {
      debugPrint("Command error: $e");
    }
  }

  static Future<void> requestReading() async {
    await sendCommand("READ");
  }

  // =========================
  // DISCONNECT
  // =========================

  static Future<void> disconnect() async {
    try {
      await _dataSubscription?.cancel();
      _dataSubscription = null;

      if (_connectedDevice != null) {
        await _connectedDevice!.disconnect();
      }

      _connectedDevice = null;
      _dataCharacteristic = null;

      debugPrint("Disconnected");
    } catch (e) {
      debugPrint("Disconnect error: $e");
    }
  }

  // =========================
  // DISPOSE
  // =========================

  static Future<void> dispose() async {
    await disconnect();

    if (!_sensorController.isClosed) {
      await _sensorController.close();
    }
  }
}