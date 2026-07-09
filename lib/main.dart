import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/qurban_provider.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/user_dashboard.dart';
import 'utils/theme.dart';

void main() async {
  // Ensure Flutter engine bindings are bootstrapped
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Indonesian locale formatting tables to avoid runtime exceptions
  await initializeDateFormatting('id_ID', null);

  // Initialize Supabase - with proper error handling
  try {
    await Supabase.initialize(
      url: 'https://jihucyprhzbitrrnkivx.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImppaHVjeXByaHpiaXRycm5raXZ4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODI3MjQxNTEsImV4cCI6MjA5ODMwMDE1MX0.ewnFeRssdpLWS8lXikYzOGQKZjEJARNtgdSD3VEdJgQ',
    );
    print('✅ Supabase initialized successfully');
  } catch (e) {
    print('❌ Supabase initialization error: $e');
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => QurbanProvider(),
      child: const QurbanApp(),
    ),
  );
}

class QurbanApp extends StatelessWidget {
  const QurbanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Al-Falah Qurban savings',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<QurbanProvider>(context);

    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }

    if (auth.isAdmin) {
      return const AdminDashboard();
    } else {
      return const UserDashboard();
    }
  }
}
