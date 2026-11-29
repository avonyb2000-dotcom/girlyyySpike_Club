import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'coach_profile_screen.dart';

/// Players use this screen to find a coach.
class CoachesScreen extends StatefulWidget {
  const CoachesScreen({super.key});

  @override
  State<CoachesScreen> createState() => _CoachesScreenState();
}

class _CoachesScreenState extends State<CoachesScreen> {
  String _search = '';
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final query = _search.trim().toLowerCase();
    final list = AppData.coaches.where((c) {
      final matchesFilter = _filter == 'All' || c.courtType == _filter;
      final matchesSearch = query.isEmpty || '${c.name} ${c.specialty}'.toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Coaches')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search by name or skill',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final f in ['All', 'Indoor', 'Beach'])
                ChoiceChip(
                  label: Text(f),
                  selected: _filter == f,
                  selectedColor: AppColors.sand,
                  onSelected: (_) => setState(() => _filter = f),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text('No coaches match "$_search"',
                  textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
            ),
          for (final coach in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InfoCard(
                onTap: () => goTo(context, CoachProfileScreen(coach: coach)),
                child: Row(
                  children: [
                    Avatar(coach.initials, size: 56),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(coach.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(coach.specialty, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            children: [
                              Pill(coach.courtType),
                              Pill('${coach.years} yrs',
                                  background: AppColors.sandLight, color: const Color(0xFF7A4E10)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.muted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
