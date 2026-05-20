import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../services/sensor_service.dart';
import '../languages/app_localizations.dart';

class SensorConnectionScreen extends StatefulWidget {
  @override
  _SensorConnectionScreenState createState() => _SensorConnectionScreenState();
}

class _SensorConnectionScreenState extends State<SensorConnectionScreen> {
  List<BluetoothDevice> bondedDevices = [];
  List<ScanResult> scanResults = [];
  bool isScanning = false;
  bool isConnecting = false;
  BluetoothDevice? connectedDevice;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && SensorService.isSupported) {
      _checkBluetoothAndLoadDevices();
    }
  }

  Future<void> _checkBluetoothAndLoadDevices() async {
    final isEnabled = await SensorService.isBluetoothEnabled();
    if (!isEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enable Bluetooth in system settings')),
      );
      return;
    }
    _loadBondedDevices();
  }

  Future<void> _loadBondedDevices() async {
    setState(() => isScanning = true);
    final devices = await [] ;
    setState(() {
      bondedDevices = devices;
      isScanning = false;
    });
  }

  Future<void> _startScan() async {
    setState(() {
      isScanning = true;
      scanResults = [];
    });

    try {
      final scanStream = await SensorService.startScan());
      scanStream.listen((results) {
        setState(() {
          scanResults = results;
        });
      });

      await Future.delayed(Duration(seconds: 4));
      await SensorService.stopScan();
    } catch (e) {
      print('Scan error: $e');
    }

    setState(() => isScanning = false);
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    setState(() => isConnecting = true);
    final success = await SensorService.connect(device);
    setState(() => isConnecting = false);

    if (success) {
      setState(() => connectedDevice = device);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connected to ${device.platformName}'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to connect to ${device.platformName}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _disconnect() async {
    await SensorService.disconnect();
    setState(() => connectedDevice = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Disconnected'), backgroundColor: Colors.orange),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    // Show message if Bluetooth is not supported
    if (kIsWeb || !SensorService.isSupported) {
      return Scaffold(
        appBar: AppBar(
          title: Text('ESP32 Sensor Connection'),
          backgroundColor: Color(0xFF2E7D32),
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bluetooth_disabled, size: 80, color: Colors.grey[400]),
                SizedBox(height: 24),
                Text(
                  'Bluetooth Not Supported',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Text(
                  'Bluetooth connectivity is not available on this platform. Please use manual input mode for soil testing.',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF2E7D32),
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                  child: Text('GO BACK'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final allDevices = [...bondedDevices, ...scanResults.map((r) => r.device)];
    final uniqueDevices = allDevices.toSet().toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('ESP32 Sensor Connection'),
        backgroundColor: Color(0xFF2E7D32),
        actions: [
          if (SensorService.isConnected)
            IconButton(
              icon: Icon(Icons.bluetooth_connected),
              onPressed: _disconnect,
              tooltip: 'Disconnect',
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            color: SensorService.isConnected ? Colors.green[50] : Colors.orange[50],
            child: Row(
              children: [
                Icon(
                  SensorService.isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                  color: SensorService.isConnected ? Colors.green : Colors.orange,
                  size: 28,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        SensorService.isConnected ? 'Connected' : 'Not Connected',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: SensorService.isConnected ? Colors.green[800] : Colors.orange[800],
                        ),
                      ),
                      if (SensorService.isConnected)
                        Text(
                          'Receiving sensor data',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Available Devices',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: Icon(isScanning ? Icons.stop : Icons.search),
                  onPressed: isScanning ? null : _startScan,
                  tooltip: isScanning ? 'Scanning...' : 'Scan for devices',
                ),
              ],
            ),
          ),
          Expanded(
            child: isScanning && uniqueDevices.isEmpty
                ? Center(child: CircularProgressIndicator())
                : uniqueDevices.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.bluetooth_searching, size: 80, color: Colors.grey[300]),
                            SizedBox(height: 16),
                            Text(
                              'No devices found',
                              style: TextStyle(fontSize: 16, color: Colors.grey[400]),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Tap the search icon to scan',
                              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        itemCount: uniqueDevices.length,
                        itemBuilder: (context, index) {
                          final device = uniqueDevices[index];
                          final isConnected = connectedDevice?.remoteId == device.remoteId;
                          final deviceName = device.platformName.isEmpty ? 'Unknown Device' : device.platformName;

                          return Card(
                            margin: EdgeInsets.only(bottom: 12),
                            elevation: isConnected ? 4 : 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: isConnected
                                  ? BorderSide(color: Colors.green, width: 2)
                                  : BorderSide.none,
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.all(16),
                              leading: CircleAvatar(
                                backgroundColor: isConnected ? Colors.green : Color(0xFF2E7D32).withOpacity(0.1),
                                child: Icon(
                                  isConnected ? Icons.bluetooth_connected : Icons.bluetooth,
                                  color: isConnected ? Colors.white : Color(0xFF2E7D32),
                                ),
                              ),
                              title: Text(
                                deviceName,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 4),
                                  Text(device.remoteId.toString(), style: TextStyle(fontSize: 12)),
                                  if (isConnected)
                                    Padding(
                                      padding: EdgeInsets.only(top: 4),
                                      child: Text(
                                        'CONNECTED',
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              trailing: isConnecting
                                  ? SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : isConnected
                                      ? IconButton(
                                          icon: Icon(Icons.close, color: Colors.red),
                                          onPressed: _disconnect,
                                        )
                                      : ElevatedButton(
                                          onPressed: () => _connectToDevice(device),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Color(0xFF2E7D32),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: Text('CONNECT'),
                                        ),
                            ),
                          );
                        },
                      ),
          ),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
                    SizedBox(width: 8),
                    Text(
                      'ESP32 Setup Instructions',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  '1. Power on your ESP32 soil sensor\n'
                  '2. Pair it in your phone\'s Bluetooth settings\n'
                  '3. Return here and tap SCAN or CONNECT\n'
                  '4. Sensor data will stream automatically',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700], height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    SensorService.stopScan();
    super.dispose();
  }
}
