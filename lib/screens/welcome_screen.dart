import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String _role = 'Player';

  Widget _roleCard(String value, IconData icon, String subtitle) {
    final selected = _role == value;
    final textColor = selected ? AppColors.navy : Colors.white;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _role = value),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? AppColors.sand : AppColors.oceanDark,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? AppColors.sand : const Color(0xFF3F84B8), width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: textColor, size: 28),
              const SizedBox(height: 8),
              Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(fontSize: 12, color: textColor)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ocean,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(color: AppColors.sand, shape: BoxShape.circle),
                    child: const Icon(Icons.sports_volleyball, color: AppColors.navy),
                  ),
                  const SizedBox(width: 12),
                  const Text('Spike Club',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 48),
              const Text('Train. Play.',
                  style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(12)),
                child: const Text('Win together.',
                    style: TextStyle(color: AppColors.navy, fontSize: 40, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 14),
              const Text(
                'Book courts, build your team, learn plays and train with real coaches - all in one app.',
                style: TextStyle(color: AppColors.lightText, fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 28),
              const Text('I AM A...',
                  style: TextStyle(color: AppColors.lightText, fontWeight: FontWeight.w600, letterSpacing: 1)),
              const SizedBox(height: 10),
              Row(
                children: [
                  _roleCard('Player', Icons.sports_volleyball, 'Join teams & book courts'),
                  const SizedBox(width: 12),
                  _roleCard('Coach', Icons.assignment_outlined, 'Run sessions & plays'),
                ],
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.sand, foregroundColor: AppColors.navy),
                onPressed: () => goTo(context, SignUpScreen(role: _role)),
                child: const Text('Create account'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF8DB7D6), width: 1.5),
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => goTo(context, LoginScreen(role: _role)),
                child: const Text('I already have an account', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
