import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import '../widgets/form_fields.dart';
import 'coach_dashboard_screen.dart';
import 'login_screen.dart';
import 'player_shell.dart';

class SignUpScreen extends StatefulWidget {
  final String role;

  const SignUpScreen({super.key, required this.role});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late String _role = widget.role;
  String? _emailTaken;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    setState(() => _emailTaken = null);
    if (!_formKey.currentState!.validate()) return;

    // The email must not already be in the database
    if (await DBHelper.emailExists(_email.text)) {
      setState(() => _emailTaken = 'This email already has an account');
      _formKey.currentState!.validate();
      return;
    }

    final name = _name.text.trim();
    final isCoach = _role == 'Coach';
    final id = isCoach
        ? await DBHelper.insertCoach(name, _email.text, _phone.text.trim(), _password.text)
        : await DBHelper.insertPlayer(name, _email.text, _phone.text.trim(), _password.text);

    AppData.userName = name;
    AppData.role = _role;
    AppData.currentPlayerId = isCoach ? null : id;
    AppData.currentCoachId = isCoach ? id : null;
    await AppData.loadAll();

    if (!mounted) return;
    final Widget home = isCoach ? const CoachDashboardScreen() : const PlayerShell();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => home), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceField(
                label: "I'm signing up as",
                options: const ['Player', 'Coach'],
                initialValue: widget.role,
                onChanged: (value) => _role = value,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Full name', hintText: 'Sara Ahmed'),
                validator: Validators.name,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', hintText: 'you@example.com'),
                validator: (v) => Validators.email(v) ?? _emailTaken,
                onChanged: (_) => _emailTaken = null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number', hintText: '07XX XXX XXXX'),
                validator: Validators.phone,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  helperText: 'At least 8 characters and 1 number',
                ),
                validator: Validators.password,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _confirm,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirm password'),
                validator: (value) => Validators.confirmPassword(value, _password.text),
              ),
              const SizedBox(height: 8),
              FormField<bool>(
                initialValue: false,
                validator: (value) => value == true ? null : 'You must accept the terms to continue',
                builder: (state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: AppColors.ocean,
                      value: state.value ?? false,
                      onChanged: (value) => state.didChange(value),
                      title: const Text('I agree to the club rules and terms'),
                    ),
                    if (state.hasError) Text(state.errorText!, style: errorTextStyle),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _createAccount, child: const Text('Create account')),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => LoginScreen(role: _role)),
                ),
                child: const Text('Already a member? Log in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
