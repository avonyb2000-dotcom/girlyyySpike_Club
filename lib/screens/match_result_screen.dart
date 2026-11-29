import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

/// Enter the score of a finished match.
/// Volleyball rules: sets to 25 (5th set to 15), win by 2, first to 3 sets.
class MatchResultScreen extends StatefulWidget {
  const MatchResultScreen({super.key});

  @override
  State<MatchResultScreen> createState() => _MatchResultScreenState();
}

class _MatchResultScreenState extends State<MatchResultScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<TextEditingController> _home = List.generate(5, (_) => TextEditingController());
  final List<TextEditingController> _away = List.generate(5, (_) => TextEditingController());
  List<String?> _setErrors = List.filled(5, null);
  int? _homeTeam; // team ids from the database
  int? _awayTeam;
  int _homeWins = 0;
  int _awayWins = 0;

  @override
  void dispose() {
    for (final c in [..._home, ..._away]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final teamsOk = _formKey.currentState!.validate();
    final errors = List<String?>.filled(5, null);
    int homeWins = 0;
    int awayWins = 0;
    bool decided = false;
    final sets = <List<int>>[];

    for (int i = 0; i < 5; i++) {
      final h = _home[i].text.trim();
      final a = _away[i].text.trim();
      final empty = h.isEmpty && a.isEmpty;

      if (decided) {
        if (!empty) errors[i] = 'The match was already won - leave this set empty';
        continue;
      }
      if (empty) {
        errors[i] = i < 3 ? 'Sets 1-3 are required' : 'Match not finished - enter this set';
        continue;
      }
      final error = Validators.volleyballSet(h, a, i == 4 ? 15 : 25);
      if (error != null) {
        errors[i] = error;
        continue;
      }
      sets.add([int.parse(h), int.parse(a)]);
      if (int.parse(h) > int.parse(a)) {
        homeWins++;
      } else {
        awayWins++;
      }
      if (homeWins == 3 || awayWins == 3) decided = true;
    }

    setState(() {
      _setErrors = errors;
      _homeWins = homeWins;
      _awayWins = awayWins;
    });

    if (!teamsOk || errors.any((e) => e != null) || !decided) return;

    // Save the match, its sets, and update wins/losses in the database
    await DBHelper.insertMatchResult(homeId: _homeTeam!, awayId: _awayTeam!, sets: sets);
    await AppData.loadAll();
    if (!mounted) return;
    final winnerId = homeWins > awayWins ? _homeTeam! : _awayTeam!;
    final winner = AppData.allTeams.firstWhere((t) => t.id == winnerId).name;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$winner win $homeWins-$awayWins. Result saved.')),
    );
    Navigator.pop(context);
  }

  InputDecoration _scoreDecoration(bool hasError) {
    final color = hasError ? AppColors.error : AppColors.border;
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: 1.5),
      ),
    );
  }

  Widget _teamDropdown(String label, int? value, ValueChanged<int?> onChanged, String? Function(int?) validator) {
    return DropdownButtonFormField<int>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: AppData.allTeams.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter result')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Sets go to 25 (the 5th set to 15) and must be won by 2 points.',
                  style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _teamDropdown('Home team', _homeTeam, (v) => setState(() => _homeTeam = v),
                        (v) => v == null ? 'Choose the home team' : null),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _teamDropdown('Away team', _awayTeam, (v) => setState(() => _awayTeam = v), (v) {
                      if (v == null) return 'Choose the away team';
                      if (v == _homeTeam) return 'A team cannot play itself';
                      return null;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              InfoCard(
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Expanded(child: Text('SET', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.muted))),
                        SizedBox(width: 64, child: Text('HOME', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.muted))),
                        SizedBox(width: 10),
                        SizedBox(width: 64, child: Text('AWAY', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.muted))),
                      ],
                    ),
                    for (int i = 0; i < 5; i++) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(i == 4 ? 'Set 5 (to 15)' : 'Set ${i + 1}',
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                          ),
                          SizedBox(
                            width: 64,
                            child: TextField(
                              controller: _home[i],
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: _scoreDecoration(_setErrors[i] != null),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 64,
                            child: TextField(
                              controller: _away[i],
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: _scoreDecoration(_setErrors[i] != null),
                            ),
                          ),
                        ],
                      ),
                      if (_setErrors[i] != null)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(_setErrors[i]!, style: errorTextStyle),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFE3EEF6), borderRadius: BorderRadius.circular(14)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Sets won', style: TextStyle(fontWeight: FontWeight.w600)),
                    Text('$_homeWins - $_awayWins', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _save, child: const Text('Save result')),
            ],
          ),
        ),
      ),
    );
  }
}
