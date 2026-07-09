import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/qurban_provider.dart';
import '../utils/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscureText = true;
  bool _isLoading = false;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberedCredentials();
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIdentifier = prefs.getString('login_identifier');
    final savedPassword = prefs.getString('login_password');
    final rememberMe = prefs.getBool('login_remember_me') ?? false;

    if (!mounted) return;

    setState(() {
      _rememberMe = rememberMe;
      if (rememberMe && savedIdentifier != null && savedPassword != null) {
        _identifierController.text = savedIdentifier;
        _passwordController.text = savedPassword;
      }
    });
  }

  Future<void> _saveRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setString('login_identifier', _identifierController.text.trim());
      await prefs.setString('login_password', _passwordController.text.trim());
      await prefs.setBool('login_remember_me', true);
    } else {
      await prefs.remove('login_identifier');
      await prefs.remove('login_password');
      await prefs.setBool('login_remember_me', false);
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final provider = Provider.of<QurbanProvider>(context, listen: false);
      final identifier = _identifierController.text.trim();
      final password = _passwordController.text.trim();

      final response = await Supabase.instance.client
          .from('users')
          .select()
          .or('username.eq.$identifier,email.eq.$identifier,phone.eq.$identifier')
          .eq('password', password)
          .maybeSingle();

      if (response == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email/Username/No. HP atau password salah.'),
            backgroundColor: AppTheme.danger,
          ),
        );
        return;
      }

      final bool isActive = response['is_active'] ?? true;
      if (isActive == false) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Akun Anda tidak aktif. Hubungi admin masjid.'),
            backgroundColor: AppTheme.danger,
          ),
        );
        return;
      }

      await Supabase.instance.client
          .from('users')
          .update({'last_login': DateTime.now().toIso8601String()})
          .eq('id', response['id']);

      await _saveRememberedCredentials();

      // Fetch the latest data from Supabase before routing
      await provider.fetchAllFromSupabase();

      final role = (response['role'] ?? '').toString().toLowerCase();
      if (role == 'admin') {
        provider.loginAsAdmin();
      } else if (role == 'user') {
        final familyPhone = response['phone'] ?? identifier;
        final success = provider.loginAsFamily(familyPhone.toString());
        if (!success) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data keluarga Anda belum tersedia di sistem.'),
              backgroundColor: AppTheme.danger,
            ),
          );
          return;
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Role akun tidak dikenali.'),
            backgroundColor: AppTheme.danger,
          ),
        );
        return;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selamat datang, ${response['full_name'] ?? 'Pengguna'}!'),
          backgroundColor: AppTheme.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal login: $e'),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.secondary, AppTheme.background],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(
            top: -50,
            right: -50,
            child: Opacity(
              opacity: 0.15,
              child: CustomPaint(
                size: const Size(200, 200),
                painter: IslamicBackgroundPainter(),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment:
                        PointingDeviceCustomizer.crossAxisAlignment,
                    children: [
                      const Center(child: LogoHeaderWidget()),
                      const SizedBox(height: 28),
                      Container(
                        decoration: AppTheme.cardDecoration(
                          hasShadow: true,
                          radius: 24,
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Masuk ke Sistem',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: AppTheme.textDark,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Gunakan akun yang terdaftar di Supabase untuk mengakses dashboard yang sesuai.',
                              style: TextStyle(
                                color: AppTheme.textLight,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 24),
                            TextFormField(
                              controller: _identifierController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email / Username / No. HP',
                                prefixIcon: Icon(
                                  Icons.person_outline,
                                  color: AppTheme.primary,
                                ),
                                hintText: 'Contoh: admin, slamet, atau 08123456789',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Silakan masukkan email atau username';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscureText,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(
                                  Icons.lock_outline,
                                  color: AppTheme.primary,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureText
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppTheme.primaryLight,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureText = !_obscureText,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Silakan masukkan password';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  activeColor: AppTheme.primary,
                                  onChanged: (value) {
                                    setState(() => _rememberMe = value ?? false);
                                  },
                                ),
                                const Text('Ingat saya'),
                              ],
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _isLoading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                  : const Text('MASUK'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LogoHeaderWidget extends StatelessWidget {
  const LogoHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 80,
          width: 80,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            shape: BoxShape.rectangle,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(40),
              topRight: Radius.circular(40),
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
            border: Border.all(color: AppTheme.accent, width: 2),
          ),
          child: const Center(
            child: Icon(Icons.mosque, size: 40, color: AppTheme.accent),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Al-Falah Qurban',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            color: AppTheme.primary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(height: 1, width: 30, color: AppTheme.accent),
            const SizedBox(width: 8),
            const Text(
              'Sistem Tabungan Qurban Digital',
              style: TextStyle(
                color: AppTheme.accentDark,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(width: 8),
            Container(height: 1, width: 30, color: AppTheme.accent),
          ],
        ),
      ],
    );
  }
}

class PointingDeviceCustomizer {
  static const CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.stretch;
}

class IslamicBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primary.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final path1 = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.5),
          radius: size.width * 0.45,
        ),
      );
    final path2 = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width * 0.4, size.height * 0.45),
          radius: size.width * 0.45,
        ),
      );

    final crescentPath = Path.combine(PathOperation.difference, path1, path2);
    canvas.drawPath(crescentPath, paint);

    final starPaint = Paint()
      ..color = AppTheme.accent.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final starPath = Path();
    double centerX = size.width * 0.3;
    double centerY = size.height * 0.25;
    double radius = 15;

    for (int i = 0; i < 5; i++) {
      double angle = i * 4 * 3.14159 / 5;
      double x = centerX + radius * MathHelper.cos(angle);
      double y = centerY + radius * MathHelper.sin(angle);
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, starPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MathHelper {
  static double sin(double angle) => angle;
  static double cos(double angle) => angle;
}
