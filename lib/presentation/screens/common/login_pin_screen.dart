import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ikan_bakar_pos/presentation/screens/kasir/kasir_home_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/admin/admin_home_screen.dart';
import 'package:ikan_bakar_pos/presentation/widgets/common/responsive_container.dart';

class LoginPinScreen extends StatefulWidget {
  const LoginPinScreen({super.key});

  @override
  State<LoginPinScreen> createState() => _LoginPinScreenState();
}

class _LoginPinScreenState extends State<LoginPinScreen> {
  final TextEditingController _pinController = TextEditingController();
  String _enteredPin = '';
  bool _isLoading = false;
  bool _rememberMe = false;
  String _selectedMode = 'kasir';

  // Default PINs
  final String _defaultKasirPin = '1111';
  final String _defaultAdminPin = '9999';

  @override
  void initState() {
    super.initState();
    _checkRememberedLogin();
  }

  Future<void> _checkRememberedLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberedMode = prefs.getString('remembered_mode');
    final rememberedPin = prefs.getString('remembered_pin');

    if (rememberedMode != null && rememberedPin != null) {
      setState(() {
        _selectedMode = rememberedMode;
        _enteredPin = rememberedPin;
        _rememberMe = true;
      });

      // Auto-login after delay
      Future.delayed(const Duration(milliseconds: 500), () {
        _verifyPin();
      });
    }
  }

  void _onNumberPressed(String number) {
    if (_enteredPin.length < 4) {
      setState(() {
        _enteredPin += number;
        _pinController.text = '•' * _enteredPin.length;
      });

      if (_enteredPin.length == 4) {
        _verifyPin();
      }
    }
  }

  void _onBackspacePressed() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        _pinController.text = '•' * _enteredPin.length;
      });
    }
  }

  Future<void> _verifyPin() async {
    if (_enteredPin.length != 4) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate verification delay
    await Future.delayed(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    final savedKasirPin = prefs.getString('kasir_pin') ?? _defaultKasirPin;
    final savedAdminPin = prefs.getString('admin_pin') ?? _defaultAdminPin;

    String requiredPin = _selectedMode == 'kasir'
        ? savedKasirPin
        : savedAdminPin;

    // Emergency reset PIN
    if (_enteredPin == '0000') {
      await prefs.remove('kasir_pin');
      await prefs.remove('admin_pin');
      await prefs.remove('remembered_mode');
      await prefs.remove('remembered_pin');

      setState(() {
        _enteredPin = '';
        _pinController.clear();
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN reset ke default'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    if (_enteredPin == requiredPin) {
      // Save remember me preference
      if (_rememberMe) {
        await prefs.setString('remembered_mode', _selectedMode);
        await prefs.setString('remembered_pin', _enteredPin);
      } else {
        await prefs.remove('remembered_mode');
        await prefs.remove('remembered_pin');
      }

      // Navigate to appropriate screen
      if (_selectedMode == 'kasir') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const KasirHomeScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminHomeScreen()),
        );
      }
    } else {
      setState(() {
        _enteredPin = '';
        _pinController.clear();
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN salah, coba lagi'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveContainer(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo/Title
            const SizedBox(height: 16),
            const Icon(Icons.restaurant, size: 80, color: Colors.green),
            const SizedBox(height: 16),
            const Text(
              'RUMAH MAKAN IKAN BAKAR',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'POS System',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),

            const SizedBox(height: 10),

            // Mode Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Pilih Mode',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Kasir'),
                            selected: _selectedMode == 'kasir',
                            onSelected: (selected) {
                              setState(() {
                                _selectedMode = 'kasir';
                                _enteredPin = '';
                                _pinController.clear();
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Admin'),
                            selected: _selectedMode == 'admin',
                            onSelected: (selected) {
                              setState(() {
                                _selectedMode = 'admin';
                                _enteredPin = '';
                                _pinController.clear();
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            // PIN Display
            TextField(
              controller: _pinController,
              textAlign: TextAlign.center,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Masukkan PIN 4 digit',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 20,
                ),
              ),
              style: const TextStyle(fontSize: 24, letterSpacing: 10),
            ),

            const SizedBox(height: 20),

            // Number Pad
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                for (int i = 1; i <= 9; i++) _buildNumberButton(i.toString()),
                const SizedBox(), // Empty space
                _buildNumberButton('0'),
                _buildBackspaceButton(),
              ],
            ),

            const SizedBox(height: 10),

            // Loading Indicator or Emergency Reset
            if (_isLoading)
              const CircularProgressIndicator()
            else
              TextButton(
                onPressed: () {
                  _enteredPin = '0000';
                  _verifyPin();
                },
                child: const Text(
                  'Reset PIN ke default',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return ElevatedButton(
      onPressed: () => _onNumberPressed(number),
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.all(16),
      ),
      child: Text(number, style: const TextStyle(fontSize: 24)),
    );
  }

  Widget _buildBackspaceButton() {
    return ElevatedButton(
      onPressed: _onBackspacePressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey.shade200,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.all(16),
      ),
      child: const Icon(Icons.backspace, color: Colors.black),
    );
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }
}
