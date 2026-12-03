import 'package:flutter/material.dart';

import 'app/explain_shell.dart';
import 'theme/explain_theme.dart';

void main() {
  runApp(const ExplainApp());
}

class ExplainApp extends StatefulWidget {
  const ExplainApp({super.key});

  @override
  State<ExplainApp> createState() => _ExplainAppState();
}

class _ExplainAppState extends State<ExplainApp> {
  // Dark Theme enabled by default!
  bool _isDarkMode = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EXPLāiN — AI from scratch with Tlatoāni & Mācron',
      debugShowCheckedModeBanner: false,
      theme: buildExplainTheme(isDark: _isDarkMode),
      home: ExplainShell(
        isDarkMode: _isDarkMode,
        onToggleTheme: () => setState(() => _isDarkMode = !_isDarkMode),
      ),
    );
  }
}
