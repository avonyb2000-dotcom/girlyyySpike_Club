import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../theme.dart';
import '../utils/validators.dart';
import 'coach_dashboard_screen.dart';
import 'player_shell.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  final String role;

  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _loading = false;
  String? _loginError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _loginError = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    // Check the email and password in the database
    final isCoach = widget.role == 'Coach';
    final row = isCoach
        ? await DBHelper.loginCoach(_email.text, _password.text)
        : await DBHelper.loginPlayer(_email.text, _password.text);

    if (row == null) {
      setState(() {
        _loading = false;
        _loginError = 'Wrong email or password';
      });
      return;
    }

    AppData.role = widget.role;
    AppData.userName = row['name'] as String;
    AppData.currentPlayerId = isCoach ? null : row['id'] as int;
    AppData.currentCoachId = isCoach ? row['id'] as int : null;
    await AppData.loadAll();

    if (!mounted) return;
    final Widget home = isCoach ? const CoachDashboardScreen() : const PlayerShell();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => home), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Log in as ${widget.role.toLowerCase()}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Welcome back',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.navy)),
              const SizedBox(height: 6),
              const Text('Log in to see your matches and bookings.', style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', hintText: 'you@example.com'),
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: _hidePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    icon: Icon(_hidePassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Password is required';
                  if (value.length < 8) return 'Password must be at least 8 characters';
                  return null;
                },
              ),
              if (_loginError != null) ...[
                const SizedBox(height: 12),
                Text(_loginError!, style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _login,
                child: Text(_loading ? 'Checking...' : 'Log in'),
              ),
              const SizedBox(height: 8),
              Text(
                widget.role == 'Coach'
                    ? 'Sample coach: omar@spike.com / pass1234'
                    : 'Sample player: sara@spike.com / pass1234',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => SignUpScreen(role: widget.role)),
                ),
                child: const Text('New here? Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
