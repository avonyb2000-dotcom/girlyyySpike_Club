import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import '../widgets/form_fields.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  // Start with the values saved in the database
  final _age = TextEditingController(text: '${AppData.currentPlayer?.age ?? ''}');
  final _height = TextEditingController(text: '${AppData.currentPlayer?.height ?? ''}');
  String? _position = AppData.positions.contains(AppData.currentPlayer?.position)
      ? AppData.currentPlayer!.position
      : null;
  String _skill = AppData.currentPlayer?.skill ?? 'Beginner';

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final id = AppData.currentPlayerId;
    if (id == null) return;
    await DBHelper.updatePlayerProfile(
      id,
      int.parse(_age.text.trim()),
      int.parse(_height.text.trim()),
      _position!,
      _skill,
    );
    await AppData.loadAll();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  void _logout() {
    AppData.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  Widget _stat(String value, String label, {Color color = Colors.white}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: AppColors.oceanDark, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: AppColors.lightText, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initials = initialsOf(AppData.userName);

    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: ListView(
        children: [
          Container(
            color: AppColors.ocean,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    Avatar(initials, size: 68),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppData.userName,
                              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                          Text('${_position ?? 'No position'} · $_skill · ${AppData.myTeam}',
                              style: const TextStyle(color: AppColors.lightText, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _stat('24', 'Matches'),
                    const SizedBox(width: 8),
                    _stat('17', 'Wins', color: AppColors.sand),
                    const SizedBox(width: 8),
                    _stat('31', 'Aces'),
                    const SizedBox(width: 8),
                    _stat('58', 'Kills'),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionTitle('Edit player info'),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _age,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Age'),
                          validator: (v) => Validators.intRange(v, 'Age', 10, 60),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _height,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Height (cm)'),
                          validator: (v) => Validators.intRange(v, 'Height', 140, 230),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _position,
                    decoration: const InputDecoration(labelText: 'Position'),
                    items: AppData.positions
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) => setState(() => _position = v),
                    validator: (v) => v == null ? 'Please choose your position' : null,
                  ),
                  const SizedBox(height: 16),
                  ChoiceField(
                    label: 'Skill level',
                    options: const ['Beginner', 'Intermediate', 'Pro'],
                    initialValue: _skill,
                    onChanged: (v) => setState(() => _skill = v),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(onPressed: _save, child: const Text('Save changes')),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFA3261B),
                      side: const BorderSide(color: Color(0xFFE2B4AE), width: 1.5),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _logout,
                    child: const Text('Log out'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
