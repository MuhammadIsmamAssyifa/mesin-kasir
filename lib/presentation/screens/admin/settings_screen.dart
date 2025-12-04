import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _kasirPinController = TextEditingController();
  final TextEditingController _adminPinController = TextEditingController();
  final TextEditingController _serviceChargeController =
      TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final kasirPin = prefs.getString('kasir_pin') ?? '1111';
    final adminPin = prefs.getString('admin_pin') ?? '9999';
    final serviceCharge = prefs.getString('service_charge') ?? '10';

    setState(() {
      _kasirPinController.text = kasirPin;
      _adminPinController.text = adminPin;
      _serviceChargeController.text = serviceCharge;
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('kasir_pin', _kasirPinController.text);
    await prefs.setString('admin_pin', _adminPinController.text);
    await prefs.setString('service_charge', _serviceChargeController.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan berhasil disimpan'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _resetData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Data'),
        content: const Text(
          'Yakin ingin menghapus semua data transaksi? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('RESET'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // TODO: Implement database reset
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data berhasil direset'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Security Settings
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Keamanan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _kasirPinController,
                            decoration: const InputDecoration(
                              labelText: 'PIN Kasir',
                              hintText: '4 digit',
                            ),
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                          ),

                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _adminPinController,
                            decoration: const InputDecoration(
                              labelText: 'PIN Admin',
                              hintText: '4 digit',
                            ),
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Business Settings
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Bisnis',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _serviceChargeController,
                            decoration: const InputDecoration(
                              labelText: 'Service Charge (%)',
                              hintText: 'Contoh: 10',
                              suffixIcon: Icon(Icons.percent),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Data Management
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Manajemen Data',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          ListTile(
                            leading: const Icon(Icons.backup),
                            title: const Text('Backup Data'),
                            subtitle: const Text('Ekspor data ke file'),
                            onTap: () {
                              // TODO: Implement backup
                            },
                          ),

                          ListTile(
                            leading: const Icon(Icons.restore),
                            title: const Text('Restore Data'),
                            subtitle: const Text('Import data dari file'),
                            onTap: () {
                              // TODO: Implement restore
                            },
                          ),

                          ListTile(
                            leading: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            title: const Text('Reset Data Transaksi'),
                            subtitle: const Text('Hapus semua data transaksi'),
                            onTap: _resetData,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveSettings,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'SIMPAN PENGATURAN',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _kasirPinController.dispose();
    _adminPinController.dispose();
    _serviceChargeController.dispose();
    super.dispose();
  }
}
