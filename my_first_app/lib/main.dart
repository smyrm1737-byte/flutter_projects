import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'create_account_screen.dart';
import 'login_screen.dart';
import 'forgot_password_screen.dart';
import 'sales_screen.dart';
import 'purchases_screen.dart';
import 'todays_report_screen.dart';
import 'customers_suppliers_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cashier',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F6FB3)),
        useMaterial3: true,
      ),
      home: const CustomersSuppliersScreen(),
    );
  }
}
