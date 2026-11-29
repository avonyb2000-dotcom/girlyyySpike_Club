import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  String _level = 'All';

  Future<void> _toggle(TrainingSession s) async {
    final playerId = AppData.currentPlayerId;
    if (playerId == null) return; // coaches can't join sessions
    if (s.joined) {
      await DBHelper.leaveSession(s.id, playerId);
    } else {
      await DBHelper.joinSession(s.id, playerId);
    }
    await AppData.loadAll();
    if (mounted) setState(() {});
  }

  Widget _card(TrainingSession s) {
    final left = s.capacity - s.taken;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DateBadge(date: s.date),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('${s.coach} · ${s.time}', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                    ],
                  ),
                ),
                Pill(s.level),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: s.taken / s.capacity,
                minHeight: 8,
                color: AppColors.ocean,
                backgroundColor: const Color(0xFFF2ECE0),
              ),
            ),
            const SizedBox(height: 6),
            Text(s.full ? 'Session full' : '$left of ${s.capacity} spots left',
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            const SizedBox(height: 10),
            s.joined
                ? OutlinedButton(onPressed: () => _toggle(s), child: const Text('Leave session'))
                : FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.sand, foregroundColor: AppColors.navy),
                    onPressed: s.full ? null : () => _toggle(s),
                    child: Text(s.full ? 'Full' : 'Join session'),
                  ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = AppData.sessions.where((s) => _level == 'All' || s.level == _level).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final joinedCount = AppData.sessions.where((s) => s.joined).length;

    return Scaffold(
      appBar: AppBar(title: Text('Training · $joinedCount joined')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final l in ['All', 'Beginner', 'Intermediate', 'Pro'])
                ChoiceChip(
                  label: Text(l),
                  selected: _level == l,
                  selectedColor: AppColors.sand,
                  onSelected: (_) => setState(() => _level = l),
                ),
            ],
          ),
          const SizedBox(height: 12),
          for (final s in list) _card(s),
        ],
      ),
    );
  }
}
