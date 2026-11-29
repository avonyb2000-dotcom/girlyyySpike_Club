import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme.dart';
import '../widgets/court_view.dart';

/// Shows a play step by step. Players slide on the court between steps.
class PlayDetailScreen extends StatefulWidget {
  final Play play;

  const PlayDetailScreen({super.key, required this.play});

  @override
  State<PlayDetailScreen> createState() => _PlayDetailScreenState();
}

class _PlayDetailScreenState extends State<PlayDetailScreen> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final play = widget.play;
    final step = play.steps[_step];
    final isLast = _step == play.steps.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(play.name),
        actions: [
          IconButton(
            tooltip: play.saved ? 'Remove from saved' : 'Save play',
            icon: Icon(play.saved ? Icons.bookmark : Icons.bookmark_border,
                color: play.saved ? AppColors.sand : Colors.white),
            onPressed: () => setState(() => play.saved = !play.saved),
          ),
        ],
      ),
      body: ListView(
        children: [
          Container(
            color: AppColors.ocean,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: LayoutBuilder(
              builder: (context, constraints) => CourtView(step: step, width: constraints.maxWidth),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (int i = 0; i < play.steps.length; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _step = i),
                          child: Container(
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: i <= _step ? AppColors.ocean : AppColors.border,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('STEP ${_step + 1} OF ${play.steps.length}',
                    style: const TextStyle(color: AppColors.ocean, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text(step.title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.navy)),
                const SizedBox(height: 8),
                Text(step.text, style: const TextStyle(fontSize: 15, height: 1.5)),
                const SizedBox(height: 14),
                const Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Chip(label: Text('S Setter')),
                    Chip(label: Text('MB Middle')),
                    Chip(label: Text('OH Outside')),
                    Chip(label: Text('OP Opposite')),
                    Chip(label: Text('L Libero')),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                        onPressed: _step == 0 ? null : () => setState(() => _step--),
                        child: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.sand, foregroundColor: AppColors.navy),
                        onPressed: () => setState(() => _step = isLast ? 0 : _step + 1),
                        child: Text(isLast ? 'Replay' : 'Next step'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
