import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:ikan_bakar_pos/presentation/providers/printer_provider.dart';

class PrinterSettingsScreen extends StatefulWidget {
  const PrinterSettingsScreen({super.key});

  @override
  State<PrinterSettingsScreen> createState() => _PrinterSettingsScreenState();
}

class _PrinterSettingsScreenState extends State<PrinterSettingsScreen> {
  List<BluetoothDevice> _devices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    final provider = Provider.of<PrinterProvider>(context, listen: false);
    _devices = await provider.discoverDevices();
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final printerProvider = Provider.of<PrinterProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Printer Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connection Status
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      printerProvider.isConnected
                          ? Icons.check_circle
                          : Icons.error,
                      color: printerProvider.isConnected
                          ? Colors.green
                          : Colors.orange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            printerProvider.isConnected
                                ? 'TERHUBUNG'
                                : 'TIDAK TERHUBUNG',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: printerProvider.isConnected
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                          Text(
                            printerProvider.connectionStatus,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    if (printerProvider.isConnected)
                      IconButton(
                        icon: const Icon(Icons.usb_off),
                        onPressed: () => printerProvider.disconnect(),
                        tooltip: 'Disconnect',
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Available Devices
            Text(
              'Printer Tersedia',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _devices.isEmpty
                  ? const Center(child: Text('Tidak ada printer terdeteksi'))
                  : ListView.builder(
                      itemCount: _devices.length,
                      itemBuilder: (context, index) {
                        final device = _devices[index];
                        final isConnected =
                            printerProvider.connectedDevice?.address ==
                            device.address;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              Icons.print,
                              color: isConnected ? Colors.green : Colors.grey,
                            ),
                            title: Text(device.name ?? 'Unknown Device'),
                            subtitle: Text(device.address),
                            trailing:
                                printerProvider.isConnecting && isConnected
                                ? const CircularProgressIndicator()
                                : ElevatedButton(
                                    onPressed: printerProvider.isConnecting
                                        ? null
                                        : () => _connectToDevice(device),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isConnected
                                          ? Colors.green
                                          : Theme.of(context).primaryColor,
                                    ),
                                    child: Text(
                                      isConnected ? 'TERHUBUNG' : 'HUBUNGKAN',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 20),

            // Test Print Button
            if (printerProvider.isConnected)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    try {
                      await printerProvider.testPrint();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Test print berhasil dikirim'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Test print gagal: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.print),
                  label: const Text('TEST PRINT'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    try {
      await Provider.of<PrinterProvider>(
        context,
        listen: false,
      ).connectToDevice(device);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Koneksi gagal: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
