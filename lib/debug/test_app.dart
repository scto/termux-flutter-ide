import 'package:flutter/material.dart';
import 'termux_test_runner.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

/// Standalone test app - runs the tests directly on the device
void main() {
  runApp(const TestApp());
}

class TestApp extends StatelessWidget {
  const TestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: l10n.termuxTests,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TermuxTestRunner(),
    );
  }
}
