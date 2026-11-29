import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'create_team_screen.dart';

class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  Future<void> _join(Team team) async {
    final playerId = AppData.currentPlayerId;
    if (playerId == null) return; // coaches don't join teams
    await DBHelper.joinTeam(team.id, playerId);
    await AppData.loadAll();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('You joined ${team.name}')));
  }

  Widget _myTeamCard(Team team) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InfoCard(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: ExpansionTile(
          shape: const Border(),
          leading: Avatar(initialsOf(team.name), size: 48),
          title: Text(team.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(
            '${team.category} · ${team.courtType} · ${team.players.length}/${team.size} players'
            '${team.coach != null ? ' · ${team.coach}' : ''}',
          ),
          children: [
            for (final name in team.players)
              ListTile(
                dense: true,
                leading: const Icon(Icons.person, color: AppColors.ocean),
                title: Text(name),
              ),
          ],
        ),
      ),
    );
  }

  Widget _openTeamCard(Team team) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InfoCard(
        child: Row(
          children: [
            Avatar(initialsOf(team.name), color: const Color(0xFFE3EEF6), size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(team.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${team.category} · ${team.players.length}/${team.size} players · ${team.courtType}',
                      style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                ],
              ),
            ),
            if (AppData.currentPlayerId != null)
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.ocean),
                onPressed: () => _join(team),
                child: const Text('Join'),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Teams'),
          actions: [
            IconButton(
              tooltip: 'Create team',
              icon: const Icon(Icons.add_circle, color: AppColors.sand, size: 30),
              onPressed: () => goTo(context, const CreateTeamScreen()).then((_) => setState(() {})),
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.lightText,
            indicatorColor: AppColors.sand,
            tabs: [Tab(text: 'My teams'), Tab(text: 'Find a team')],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(20),
              children: [for (final t in AppData.myTeams) _myTeamCard(t)],
            ),
            ListView(
              padding: const EdgeInsets.all(20),
              children: [for (final t in AppData.openTeams) _openTeamCard(t)],
            ),
          ],
        ),
      ),
    );
  }
}
