import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class TianshanApp extends StatelessWidget {
  const TianshanApp({
    super.key,
    required this.storage,
  });

  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '天山 AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: HomeScreen(
        storage: storage,
      ),
    );
  }
}
