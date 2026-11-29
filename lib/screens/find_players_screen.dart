import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

/// Coaches use this screen to find players, invite them to train,
/// and build a team from the players they trained.
class FindPlayersScreen extends StatefulWidget {
  const FindPlayersScreen({super.key});

  @override
  State<FindPlayersScreen> createState() => _FindPlayersScreenState();
}

class _FindPlayersScreenState extends State<FindPlayersScreen> {
  final _teamName = TextEditingController();
  bool _onlyTrained = true;
  String _search = '';
  String _position = 'All';
  final Set<Player> _selected = {};
  final Set<Player> _invited = {};
  List<String> _errors = [];

  @override
  void dispose() {
    _teamName.dispose();
    super.dispose();
  }

  Future<void> _createTeam() async {
    final errors = <String>[];
    if (_selected.length < 6 || _selected.length > 12) {
      errors.add('Select between 6 and 12 players');
    }
    if (!_selected.any((p) => p.position == 'Setter')) {
      errors.add('The team needs at least one Setter');
    }
    final nameError = Validators.textLength(_teamName.text, 'Team name', 3, 20);
    if (nameError != null) errors.add(nameError);

    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    final name = _teamName.text.trim();
    await DBHelper.insertTeam(
      name: name,
      category: 'Mixed',
      courtType: 'Indoor',
      size: 12,
      coachId: AppData.currentCoachId,
      playerIds: _selected.map((p) => p.id).toList(),
    );
    await AppData.loadAll();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"$name" created with ${_selected.length} players')),
    );
    setState(() {
      _selected.clear();
      _teamName.clear();
    });
  }

  Widget _playerCard(Player p) {
    final selected = _selected.contains(p);
    final trained = p.sessionsWithCoach > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InfoCard(
        padding: const EdgeInsets.all(12),
        borderColor: selected ? AppColors.ocean : AppColors.border,
        onTap: () => setState(() => selected ? _selected.remove(p) : _selected.add(p)),
        child: Row(
          children: [
            Checkbox(
              value: selected,
              activeColor: AppColors.ocean,
              onChanged: (_) => setState(() => selected ? _selected.remove(p) : _selected.add(p)),
            ),
            Avatar(p.initials, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${p.position} · ${p.skill}', style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                  Text(
                    trained ? 'Trained with you · ${p.sessionsWithCoach} sessions' : 'Not trained with you yet',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: trained ? AppColors.success : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (!trained)
              _invited.contains(p)
                  ? const Pill('Invited', background: AppColors.successBg, color: AppColors.success)
                  : TextButton(
                      onPressed: () => setState(() => _invited.add(p)),
                      child: const Text('Invite'),
                    ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.trim().toLowerCase();
    final list = AppData.players.where((p) {
      if (_onlyTrained && p.sessionsWithCoach == 0) return false;
      if (_position != 'All' && p.position != _position) return false;
      if (query.isNotEmpty && !p.name.toLowerCase().contains(query)) return false;
      return true;
    }).toList();
    final hasSetter = _selected.any((p) => p.position == 'Setter');

    return Scaffold(
      appBar: AppBar(title: const Text('Find players')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Trained by me')),
                    ButtonSegment(value: false, label: Text('All players')),
                  ],
                  selected: {_onlyTrained},
                  onSelectionChanged: (s) => setState(() => _onlyTrained = s.first),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(hintText: 'Search by name', prefixIcon: Icon(Icons.search)),
                  onChanged: (v) => setState(() => _search = v),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final pos in ['All', ...AppData.positions])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(pos),
                            selected: _position == pos,
                            selectedColor: AppColors.sand,
                            onSelected: (_) => setState(() => _position = pos),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No players match these filters',
                        textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
                  ),
                for (final p in list) _playerCard(p),
              ],
            ),
          ),
          // Bottom panel: build a team from the selected players
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${_selected.length} selected (need 6-12)',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(hasSetter ? 'Setter included' : 'No setter yet',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: hasSetter ? AppColors.success : const Color(0xFFA3261B),
                          )),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _teamName,
                          decoration: const InputDecoration(hintText: 'Team name', isDense: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.ocean,
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: _createTeam,
                        child: const Text('Create team'),
                      ),
                    ],
                  ),
                  for (final e in _errors)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(e, style: errorTextStyle),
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
