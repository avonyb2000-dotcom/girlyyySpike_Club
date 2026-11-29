import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import '../widgets/form_fields.dart';

/// A player books a session with a coach: to improve skills
/// or to prepare for a specific match.
class CoachProfileScreen extends StatefulWidget {
  final Coach coach;

  const CoachProfileScreen({super.key, required this.coach});

  @override
  State<CoachProfileScreen> createState() => _CoachProfileScreenState();
}

class _CoachProfileScreenState extends State<CoachProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _note = TextEditingController();
  String? _type;
  String? _goal;
  MatchGame? _match;
  DateTime? _date;
  String? _time;
  bool _sent = false;

  bool get _forMatch => _goal == 'Prepare for a match';

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String? _validateDate(DateTime? date) {
    final error = Validators.notPast(date);
    if (error != null) return error;
    if (_forMatch && _match != null && !date!.isBefore(_match!.date)) {
      return 'Training must be before the match day';
    }
    return null;
  }

  Future<void> _send() async {
    setState(() => _sent = false);
    if (!_formKey.currentState!.validate()) return;
    final playerId = AppData.currentPlayerId;
    if (playerId == null) return;
    await DBHelper.insertRequest(
      playerId: playerId,
      coachId: widget.coach.id,
      matchId: _forMatch ? _match!.id : null,
      type: _type!,
      goal: _goal!,
      date: _date!,
      time: _time!,
      note: _note.text.trim(),
    );
    if (mounted) setState(() => _sent = true);
  }

  String _opponent(MatchGame m) => m.home == AppData.myTeam ? m.away : m.home;

  @override
  Widget build(BuildContext context) {
    final coach = widget.coach;
    final upcoming = AppData.matches.where((m) => !m.finished).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return Scaffold(
      appBar: AppBar(title: Text(coach.name)),
      body: ListView(
        children: [
          Container(
            color: AppColors.ocean,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Avatar(coach.initials, size: 72),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text('${coach.specialty} · ${coach.years} years',
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(coach.bio, style: const TextStyle(color: AppColors.lightText, height: 1.5)),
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
                  const SectionTitle('Book a session'),
                  ChoiceField(
                    label: 'Session type',
                    options: const ['Private', 'Group'],
                    validator: (v) => v == null ? 'Choose private or group session' : null,
                    onChanged: (v) => _type = v,
                  ),
                  const SizedBox(height: 16),
                  ChoiceField(
                    label: 'Training goal',
                    options: const ['Improve skills', 'Prepare for a match'],
                    validator: (v) => v == null ? 'Choose a training goal' : null,
                    onChanged: (v) => setState(() => _goal = v),
                  ),
                  if (_forMatch) ...[
                    const SizedBox(height: 16),
                    DropdownButtonFormField<MatchGame>(
                      value: _match,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Which match are you preparing for?'),
                      items: [
                        for (final m in upcoming)
                          DropdownMenuItem(value: m, child: Text('vs ${_opponent(m)} · ${formatDate(m.date)}')),
                      ],
                      onChanged: (v) => setState(() => _match = v),
                      validator: (v) => v == null ? 'Choose the match you are preparing for' : null,
                    ),
                  ],
                  const SizedBox(height: 16),
                  DateField(
                    label: 'Date',
                    validator: _validateDate,
                    onChanged: (d) => _date = d,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _time,
                    decoration: const InputDecoration(labelText: 'Time'),
                    items: const ['4:00 PM', '5:00 PM', '6:00 PM', '7:00 PM']
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) => setState(() => _time = v),
                    validator: (v) => v == null ? 'Please choose a time' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _note,
                    maxLines: 3,
                    maxLength: 150,
                    decoration: const InputDecoration(
                      labelText: 'What do you want to improve? (optional)',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) => (v ?? '').length > 150 ? 'Keep it under 150 characters' : null,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.sand, foregroundColor: AppColors.navy),
                    onPressed: _send,
                    child: const Text('Request session'),
                  ),
                  if (_sent) ...[
                    const SizedBox(height: 16),
                    SuccessBox(message: 'Request sent to ${coach.name}'),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
