import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/court_view.dart';
import 'play_detail_screen.dart';

class PlaybookScreen extends StatefulWidget {
  const PlaybookScreen({super.key});

  @override
  State<PlaybookScreen> createState() => _PlaybookScreenState();
}

class _PlaybookScreenState extends State<PlaybookScreen> {
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    final plays = AppData.plays.where((p) => _category == 'All' || p.category == _category).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Playbook')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in ['All', 'Offense', 'Defense', 'Serve receive', 'Rotations'])
                ChoiceChip(
                  label: Text(c),
                  selected: _category == c,
                  selectedColor: AppColors.sand,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 14),
          for (final play in plays)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InfoCard(
                padding: const EdgeInsets.all(12),
                onTap: () => goTo(context, PlayDetailScreen(play: play)).then((_) => setState(() {})),
                child: Row(
                  children: [
                    CourtView(step: play.steps.first, width: 76, small: true),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(play.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              ),
                              if (play.saved) const Icon(Icons.bookmark, color: AppColors.ocean, size: 20),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(play.description, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            children: [
                              Pill(play.category),
                              Pill('${play.steps.length} steps',
                                  background: AppColors.sandLight, color: const Color(0xFF7A4E10)),
                            ],
                          ),
                        ],
                      ),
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
