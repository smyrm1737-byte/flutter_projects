import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'login_screen.dart';
import 'forgot_password_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

StreamSubscription<AuthState>? authSubscription;

bool passwordRecoveryPending = false;
bool passwordRecoveryRouteOpening = false;

void openPasswordRecoveryScreen() {
  if (passwordRecoveryRouteOpening) return;

  final navigator = navigatorKey.currentState;

  if (navigator == null) {
    passwordRecoveryPending = true;
    return;
  }

  passwordRecoveryPending = false;
  passwordRecoveryRouteOpening = true;

  navigator
      .pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const ForgotPasswordScreen(isResetMode: true),
        ),
        (route) => route.isFirst,
      )
      .whenComplete(() {
        passwordRecoveryRouteOpening = false;
      });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://zvihhwwcaiwhurogcxzn.supabase.co',
    publishableKey: 'sb_publishable_5Chc-I8J_v3YuCWrFBtQLA_ebTdyJjR',
  );

  authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen(
    (data) {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        openPasswordRecoveryScreen();
      }
    },
    onError: (error, stackTrace) {
      debugPrint('Auth error: $error');
    },
  );

  runApp(const MyApp());

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (passwordRecoveryPending) {
      openPasswordRecoveryScreen();
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Cashier',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F6FB3)),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
