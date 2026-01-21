import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'screens/login_screen.dart';
import 'services/api_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(CoffeeApp());
}

class CoffeeApp extends StatelessWidget {
  CoffeeApp({super.key, ApiService? api, this.enableVideoBackground = true})
    : api = api ?? ApiService();

  final ApiService api;
  final bool enableVideoBackground;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Abyssinia Coffee',
      theme: AppTheme.light(),
      routes: {
        '/login': (_) => LoginScreen(api: api, enableVideoBackground: false),
        '/app': (_) =>
            AppShell(api: api, enableVideoBackground: enableVideoBackground),
        // Backwards-compat: older builds used `/products`.
        // Route it into the main shell so cart/custom orders are available.
        '/products': (_) =>
            AppShell(api: api, enableVideoBackground: enableVideoBackground),
      },
      home: AppShell(api: api, enableVideoBackground: enableVideoBackground),
    );
  }
}
