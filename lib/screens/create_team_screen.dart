import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../utils/validators.dart';
import '../widgets/form_fields.dart';

class CreateTeamScreen extends StatefulWidget {
  const CreateTeamScreen({super.key});

  @override
  State<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends State<CreateTeamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _players = TextEditingController();
  String? _category;
  String _court = 'Indoor';
  int? _coachId;

  @override
  void dispose() {
    _name.dispose();
    _players.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _name.text.trim();
    await DBHelper.insertTeam(
      name: name,
      category: _category!,
      courtType: _court,
      size: int.parse(_players.text.trim()),
      coachId: _coachId,
      playerIds: [if (AppData.currentPlayerId != null) AppData.currentPlayerId!],
    );
    await AppData.loadAll();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Team "$name" created')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create team')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                maxLength: 20,
                decoration: const InputDecoration(labelText: 'Team name', hintText: 'AUK'),
                validator: (v) => Validators.textLength(v, 'Team name', 3, 20),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _players,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of players',
                  helperText: 'A team needs at least 6 players on court',
                ),
                validator: (v) => Validators.intRange(v, 'Number of players', 6, 12),
              ),
              const SizedBox(height: 16),
              ChoiceField(
                label: 'Category',
                options: const ['Men', 'Women', 'Mixed'],
                validator: (v) => v == null ? 'Please choose a category' : null,
                onChanged: (v) => _category = v,
              ),
              const SizedBox(height: 16),
              ChoiceField(
                label: 'Plays on',
                options: const ['Indoor', 'Beach'],
                initialValue: _court,
                onChanged: (v) => _court = v,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int?>(
                value: _coachId,
                decoration: const InputDecoration(labelText: 'Coach (optional)'),
                items: [
                  const DropdownMenuItem<int?>(value: null, child: Text('No coach yet')),
                  for (final c in AppData.coaches)
                    DropdownMenuItem<int?>(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _coachId = v),
              ),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _create, child: const Text('Create team')),
            ],
          ),
        ),
      ),
    );
  }
}
