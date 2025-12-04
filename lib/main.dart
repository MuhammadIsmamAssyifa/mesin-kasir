import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/core/themes/app_theme.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/presentation/providers/menu_provider.dart';
import 'package:ikan_bakar_pos/presentation/providers/printer_provider.dart';
import 'package:ikan_bakar_pos/presentation/screens/common/login_pin_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/kasir/kasir_home_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/admin/admin_home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => PrinterProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
      ],
      child: MaterialApp(
        title: 'Ikan Bakar POS',
        theme: getAppTheme(),
        home: const LoginPinScreen(),
        debugShowCheckedModeBanner: false,
        builder: (context, child) {
          return MediaQuery(
            // LIMIT TEXT SCALING MAX 1.3x (optional)
            data: MediaQuery.of(context).copyWith(
              textScaleFactor: MediaQuery.of(
                context,
              ).textScaleFactor.clamp(0.7, 1.0),
            ),
            child: child!,
          );
        },
      ),
    );
  }
}
