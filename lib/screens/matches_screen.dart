import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'match_result_screen.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  Widget _upcomingCard(MatchGame m) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(formatDate(m.date).toUpperCase(),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.muted)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: Text(m.home, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                const Text('VS', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.muted)),
                Expanded(
                  child: Text(m.away,
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(m.place, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _resultCard(MatchGame m) {
    final involved = m.home == AppData.myTeam || m.away == AppData.myTeam;
    final won = m.winner == AppData.myTeam;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InfoCard(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatDate(m.date).toUpperCase(),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.muted)),
                if (involved)
                  Text(won ? 'WIN' : 'LOSS',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: won ? AppColors.success : const Color(0xFFA3261B))),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: Text(m.home, style: const TextStyle(fontWeight: FontWeight.bold))),
                Text('${m.homeSets} - ${m.awaySets}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.navy)),
                Expanded(
                  child: Text(m.away, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Sets: ${m.sets.join(' · ')}', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = AppData.matches.where((m) => !m.finished).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final results = AppData.matches.where((m) => m.finished).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final table = [...AppData.standings]..sort((a, b) => b.points.compareTo(a.points));

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Matches'),
          actions: [
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: AppColors.sand),
              onPressed: () => goTo(context, const MatchResultScreen()).then((_) => setState(() {})),
              icon: const Icon(Icons.add),
              label: const Text('Enter result'),
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.lightText,
            indicatorColor: AppColors.sand,
            tabs: [Tab(text: 'Upcoming'), Tab(text: 'Results'), Tab(text: 'Standings')],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(padding: const EdgeInsets.all(20), children: [for (final m in upcoming) _upcomingCard(m)]),
            ListView(padding: const EdgeInsets.all(20), children: [for (final m in results) _resultCard(m)]),
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                InfoCard(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: DataTable(
                    columnSpacing: 18,
                    columns: const [
                      DataColumn(label: Text('#')),
                      DataColumn(label: Text('Team')),
                      DataColumn(label: Text('W'), numeric: true),
                      DataColumn(label: Text('L'), numeric: true),
                      DataColumn(label: Text('Pts'), numeric: true),
                    ],
                    rows: [
                      for (int i = 0; i < table.length; i++)
                        DataRow(cells: [
                          DataCell(Text('${i + 1}')),
                          DataCell(Text(table[i].team,
                              style: TextStyle(
                                  fontWeight: table[i].team == AppData.myTeam ? FontWeight.bold : FontWeight.normal))),
                          DataCell(Text('${table[i].wins}')),
                          DataCell(Text('${table[i].losses}')),
                          DataCell(Text('${table[i].points}')),
                        ]),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
