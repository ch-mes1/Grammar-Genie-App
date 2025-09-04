import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
// We no longer need a direct import to LoginScreen from main.dart
import 'package:grammar_genie_app/auth_gate.dart'; // <-- 1. IMPORT THE NEW FILE
import 'package:grammar_genie_app/theme.dart';
import 'firebase_options.dart';

// Your async main() function is already perfect and does not need to change.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const GrammarGenieApp());
}

class GrammarGenieApp extends StatelessWidget {
  const GrammarGenieApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grammar Genie AI',
      theme: ThemeData(
        scaffoldBackgroundColor: kBackgroundColor,
        brightness: Brightness.dark,
      ),
      // --- 2. THIS IS THE CRITICAL CHANGE ---
      // We replace LoginScreen with AuthGate.
      // AuthGate will now decide whether to show the LoginScreen or the HomeScreen.
      home: const AuthGate(),
      debugShowCheckedModeBanner: false,
    );
  }
}
