import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import '../widgets/form_fields.dart';
import 'find_players_screen.dart';
import 'playbook_screen.dart';
import 'teams_screen.dart';
import 'training_screen.dart';
import 'welcome_screen.dart';

class CoachDashboardScreen extends StatefulWidget {
  const CoachDashboardScreen({super.key});

  @override
  State<CoachDashboardScreen> createState() => _CoachDashboardScreenState();
}

class _CoachDashboardScreenState extends State<CoachDashboardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _max = TextEditingController();
  DateTime? _date;
  String? _level;

  // Attendance for today's session
  final Map<String, bool> _here = {
    'Sara Ahmed': true,
    'Dana Karim': true,
    'Rawa Aziz': false,
    'Lina Hassan': true,
    'Shna Omar': false,
  };

  @override
  void dispose() {
    _title.dispose();
    _max.dispose();
    super.dispose();
  }

  void _logout() {
    AppData.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  Future<void> _addSession() async {
    if (!_formKey.currentState!.validate()) return;
    final coachId = AppData.currentCoachId;
    if (coachId == null) return;
    await DBHelper.insertSession(coachId, _title.text.trim(), _date!, _level!, int.parse(_max.text.trim()));
    await AppData.loadAll();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session published')));
    _formKey.currentState!.reset();
    _title.clear();
    _max.clear();
    setState(() {
      _date = null;
      _level = null;
    }); // the form fields go back to empty
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: AppColors.oceanDark, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: AppColors.lightText, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Future<void> _setStatus(SessionRequest r, String status) async {
    await DBHelper.updateRequestStatus(r.id, status);
    await AppData.loadAll();
    if (mounted) setState(() {});
  }

  Widget _requestCard(SessionRequest r) {
    final details = '${r.type} · ${formatDate(r.date)} · ${r.time}'
        '${r.match != null ? ' · ${r.match}' : ''}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(r.player, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text('${r.goal} · $details', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            if (r.note.isNotEmpty) Text('"${r.note}"', style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 10),
            if (r.status == 'Pending')
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _setStatus(r, 'Declined'),
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.ocean),
                      onPressed: () => _setStatus(r, 'Accepted'),
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: r.status == 'Accepted'
                    ? const Pill('Accepted - player notified', background: AppColors.successBg, color: AppColors.success)
                    : const Pill('Declined', background: Color(0xFFFFE5E1), color: Color(0xFFA3261B)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requests = AppData.requests; // already filtered to this coach by the query
    final pending = requests.where((r) => r.status == 'Pending').length;
    final trained = AppData.players.where((p) => p.sessionsWithCoach > 0).length;
    final mySessions = AppData.sessions.where((s) => s.coachId == AppData.currentCoachId).length;
    final present = _here.values.where((v) => v).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coach dashboard'),
        actions: [IconButton(tooltip: 'Log out', icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      body: ListView(
        children: [
          Container(
            color: AppColors.ocean,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('COACH MODE',
                    style: TextStyle(color: AppColors.sand, fontWeight: FontWeight.bold, letterSpacing: 1)),
                Text('Hi, ${AppData.userName}',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _stat('$trained', 'Trained players'),
                    const SizedBox(width: 8),
                    _stat('$mySessions', 'My sessions'),
                    const SizedBox(width: 8),
                    _stat('$pending', 'Requests'),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InfoCard(
                  onTap: () => goTo(context, const FindPlayersScreen()).then((_) => setState(() {})),
                  child: const Row(
                    children: [
                      Icon(Icons.person_search, color: AppColors.ocean, size: 30),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Find players & build a team',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('Pick from players you trained', style: TextStyle(color: AppColors.muted)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right),
                    ],
                  ),
                ),
                const SectionTitle("Today's attendance"),
                InfoCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Serving accuracy', style: TextStyle(fontWeight: FontWeight.bold)),
                        trailing: Text('$present/${_here.length} here',
                            style: const TextStyle(color: AppColors.ocean, fontWeight: FontWeight.bold)),
                      ),
                      for (final name in _here.keys)
                        CheckboxListTile(
                          dense: true,
                          activeColor: AppColors.ocean,
                          value: _here[name],
                          title: Text(name),
                          onChanged: (v) => setState(() => _here[name] = v ?? false),
                        ),
                    ],
                  ),
                ),
                const SectionTitle('Session requests'),
                if (requests.isEmpty) const Text('No requests yet.', style: TextStyle(color: AppColors.muted)),
                for (final r in requests) _requestCard(r),
                const SectionTitle('Add a training session'),
                InfoCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _title,
                          decoration: const InputDecoration(labelText: 'Session title', hintText: 'Passing under pressure'),
                          validator: (v) => Validators.textLength(v, 'Title', 3, 40),
                        ),
                        const SizedBox(height: 12),
                        DateField(
                          label: 'Date',
                          validator: Validators.notPast,
                          onChanged: (d) => _date = d,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _max,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Max players', hintText: '2-20'),
                          validator: (v) => Validators.intRange(v, 'Max players', 2, 20),
                        ),
                        const SizedBox(height: 12),
                        ChoiceField(
                          label: 'Level',
                          options: const ['Beginner', 'Intermediate', 'Pro'],
                          validator: (v) => v == null ? 'Choose a level' : null,
                          onChanged: (v) => _level = v,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _addSession, child: const Text('Publish session')),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => goTo(context, const PlaybookScreen()),
                  icon: const Icon(Icons.assignment),
                  label: const Text('Team playbook'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => goTo(context, const TeamsScreen()),
                  icon: const Icon(Icons.groups),
                  label: const Text('My teams'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => goTo(context, const TrainingScreen()).then((_) => setState(() {})),
                  icon: const Icon(Icons.fitness_center),
                  label: const Text('All training sessions'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
