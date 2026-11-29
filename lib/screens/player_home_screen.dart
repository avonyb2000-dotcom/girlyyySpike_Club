import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'book_court_screen.dart';
import 'coaches_screen.dart';
import 'my_bookings_screen.dart';
import 'playbook_screen.dart';
import 'teams_screen.dart';
import 'training_screen.dart';

class PlayerHomeScreen extends StatefulWidget {
  const PlayerHomeScreen({super.key});

  @override
  State<PlayerHomeScreen> createState() => _PlayerHomeScreenState();
}

class _PlayerHomeScreenState extends State<PlayerHomeScreen> {
  void _open(Widget page) {
    goTo(context, page).then((_) => setState(() {}));
  }

  /// A quick-action tile with a picture on top and the name under it.
  Widget _action(String image, IconData icon, String label, Widget page) {
    return InfoCard(
      padding: EdgeInsets.zero,
      onTap: () => _open(page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Image.asset('assets/images/$image.png', fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Icon(icon, color: AppColors.ocean, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _teamBadge(String name, Color color) {
    // Short names like AUK or UOD are shown in full
    final initials = name.length <= 4 ? name : initialsOf(name);
    return Column(
      children: [
        Avatar(initials, color: color, size: 52),
        const SizedBox(height: 6),
        Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstName = AppData.userName.split(' ').first;
    final upcoming = AppData.matches.where((m) => !m.finished).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final next = upcoming.isEmpty ? null : upcoming.first;
    final mySessions = AppData.sessions.where((s) => s.joined).toList();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Hello,', style: TextStyle(color: AppColors.muted)),
                      Text(firstName,
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.navy)),
                    ],
                  ),
                ),
                Avatar(initialsOf(AppData.userName), size: 48),
              ],
            ),
            const SizedBox(height: 20),
            if (next != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.ocean, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('NEXT MATCH',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        Text(formatDate(next.date), style: const TextStyle(color: AppColors.lightText)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _teamBadge(next.home, AppColors.sand),
                        const Text('VS',
                            style: TextStyle(color: AppColors.lightText, fontSize: 22, fontWeight: FontWeight.bold)),
                        _teamBadge(next.away, const Color(0xFFFFB8A6)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(next.place, style: const TextStyle(color: AppColors.lightText, fontSize: 13)),
                  ],
                ),
              ),
            const SectionTitle('Quick actions'),
            LayoutBuilder(
              builder: (context, constraints) => GridView.count(
                // 2 tiles per row on a phone, 3 on a wider screen
                crossAxisCount: constraints.maxWidth < 600 ? 2 : 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  _action('book_court', Icons.calendar_month, 'Book court', const BookCourtScreen()),
                  _action('my_teams', Icons.groups, 'My teams', const TeamsScreen()),
                  _action('coaches', Icons.sports, 'Coaches', const CoachesScreen()),
                  _action('training', Icons.fitness_center, 'Training', const TrainingScreen()),
                  _action('playbook', Icons.assignment, 'Playbook', const PlaybookScreen()),
                  _action('bookings', Icons.bookmark, 'Bookings', const MyBookingsScreen()),
                ],
              ),
            ),
            const SectionTitle('My training'),
            if (mySessions.isEmpty)
              const Text('You have not joined any training yet.', style: TextStyle(color: AppColors.muted)),
            for (final s in mySessions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InfoCard(
                  padding: const EdgeInsets.all(12),
                  onTap: () => _open(const TrainingScreen()),
                  child: Row(
                    children: [
                      DateBadge(date: s.date),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text('${s.coach} · ${s.time}',
                                style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                          ],
                        ),
                      ),
                      const Pill('Joined', background: AppColors.successBg, color: AppColors.success),
                    ],
                  ),
                ),
              ),
          ],
            ),
          ),
        ),
      ),
    );
  }
}
