// Dosya: lib/main.dart
// Amaç: Luvinya mobil uygulamasının ana giriş noktası ve ProviderScope başlatıcısı.
// Backend bağı: AuthGate üzerinden oturum denetimi ve yönlendirme.
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/screens/auth_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // NEDEN: Riverpod durum yönetiminin tüm widget ağacına erişebilmesi için ProviderScope ile sarmalanır.
    const ProviderScope(
      child: LuvinyaApp(),
    ),
  );
}

/// Luvinya ana uygulama kök widget'ı.
class LuvinyaApp extends StatelessWidget {
  const LuvinyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luvinya',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}
