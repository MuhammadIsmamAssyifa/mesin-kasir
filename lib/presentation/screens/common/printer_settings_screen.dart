import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/presentation/providers/printer_provider.dart';

class PrinterSettingsScreen extends StatelessWidget {
  const PrinterSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Printer Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.print, size: 100, color: Colors.grey),
            const SizedBox(height: 20),
            const Text(
              'Printer Mode: DUMMY',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Untuk testing tanpa printer fisik',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                Provider.of<PrinterProvider>(
                  context,
                  listen: false,
                ).testPrint();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Test print di console/log'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              icon: const Icon(Icons.print),
              label: const Text('TEST PRINT (Console)'),
            ),
          ],
        ),
      ),
    );
  }
}
