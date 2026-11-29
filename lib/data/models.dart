import 'package:flutter/material.dart';

// Each class matches a table in the database.
// fromMap() turns one row returned by a query into an object.

class Player {
  final int id;
  final String name;
  final String email;
  String position;
  String skill;
  int age;
  int height;
  int sessionsWithCoach; // sessions this player trained with the coach

  Player({
    required this.id,
    required this.name,
    this.email = '',
    required this.position,
    required this.skill,
    this.age = 0,
    this.height = 0,
    this.sessionsWithCoach = 0,
  });

  factory Player.fromMap(Map<String, Object?> m) => Player(
        id: m['id'] as int,
        name: m['name'] as String,
        email: (m['email'] ?? '') as String,
        position: (m['position'] ?? '') as String,
        skill: (m['skill_level'] ?? 'Beginner') as String,
        age: (m['age'] ?? 0) as int,
        height: (m['height_cm'] ?? 0) as int,
        sessionsWithCoach: (m['sessions_with_coach'] ?? 0) as int,
      );

  String get initials => name.split(' ').where((w) => w.isNotEmpty).map((w) => w[0]).take(2).join();
}

class Coach {
  final int id;
  final String name;
  final String specialty;
  final String courtType; // Indoor or Beach
  final int years;
  final String bio;

  const Coach({
    required this.id,
    required this.name,
    required this.specialty,
    required this.courtType,
    required this.years,
    required this.bio,
  });

  factory Coach.fromMap(Map<String, Object?> m) => Coach(
        id: m['id'] as int,
        name: m['name'] as String,
        specialty: (m['specialty'] ?? '') as String,
        courtType: (m['court_type'] ?? 'Indoor') as String,
        years: (m['years_experience'] ?? 0) as int,
        bio: (m['bio'] ?? '') as String,
      );

  String get initials {
    final words = name.replaceFirst('Coach ', '').trim();
    return words.length >= 2 ? words.substring(0, 2).toUpperCase() : words.toUpperCase();
  }
}

class Team {
  final int id;
  final String name;
  final String category; // Men, Women or Mixed
  final String courtType; // Indoor or Beach
  final int size;
  final int? coachId;
  final String? coach; // coach name (from a JOIN)
  final int wins;
  final int losses;
  List<String> players; // member names (from team_members)

  Team({
    required this.id,
    required this.name,
    required this.category,
    required this.courtType,
    required this.size,
    this.coachId,
    this.coach,
    this.wins = 0,
    this.losses = 0,
    this.players = const [],
  });

  factory Team.fromMap(Map<String, Object?> m) => Team(
        id: m['id'] as int,
        name: m['name'] as String,
        category: (m['category'] ?? 'Mixed') as String,
        courtType: (m['court_type'] ?? 'Indoor') as String,
        size: (m['size'] ?? 6) as int,
        coachId: m['coach_id'] as int?,
        coach: m['coach_name'] as String?,
        wins: (m['wins'] ?? 0) as int,
        losses: (m['losses'] ?? 0) as int,
      );
}

class Booking {
  final int id;
  final String courtType;
  final DateTime date;
  final String slot;
  final int players;
  final bool cancelled;

  Booking({
    required this.id,
    required this.courtType,
    required this.date,
    required this.slot,
    required this.players,
    this.cancelled = false,
  });

  factory Booking.fromMap(Map<String, Object?> m) => Booking(
        id: m['id'] as int,
        courtType: m['court_type'] as String,
        date: DateTime.parse(m['booking_date'] as String),
        slot: m['time_slot'] as String,
        players: m['num_players'] as int,
        cancelled: m['status'] == 'Cancelled',
      );
}

class MatchGame {
  final int id;
  final int homeId;
  final int awayId;
  final String home;
  final String away;
  final DateTime date;
  final String place;
  List<String> sets; // e.g. ['25-21', '23-25'] - empty if not played yet

  MatchGame({
    required this.id,
    required this.homeId,
    required this.awayId,
    required this.home,
    required this.away,
    required this.date,
    required this.place,
    this.sets = const [],
  });

  factory MatchGame.fromMap(Map<String, Object?> m) => MatchGame(
        id: m['id'] as int,
        homeId: m['home_team_id'] as int,
        awayId: m['away_team_id'] as int,
        home: m['home_name'] as String,
        away: m['away_name'] as String,
        date: DateTime.parse(m['match_date'] as String),
        place: (m['place'] ?? '') as String,
      );

  bool get finished => sets.isNotEmpty;

  int get homeSets => sets.where((s) {
        final parts = s.split('-');
        return int.parse(parts[0]) > int.parse(parts[1]);
      }).length;

  int get awaySets => sets.length - homeSets;

  String get winner => homeSets > awaySets ? home : away;
}

class Standing {
  final String team;
  final int wins;
  final int losses;

  Standing(this.team, this.wins, this.losses);

  int get points => wins * 3;
}

class TrainingSession {
  final int id;
  final int coachId;
  final String title;
  final String coach;
  final DateTime date;
  final String time;
  final String level;
  final int capacity;
  final int taken; // counted from session_attendance
  final bool joined; // true if the logged-in player is in session_attendance

  TrainingSession({
    required this.id,
    required this.coachId,
    required this.title,
    required this.coach,
    required this.date,
    required this.time,
    required this.level,
    required this.capacity,
    this.taken = 0,
    this.joined = false,
  });

  factory TrainingSession.fromMap(Map<String, Object?> m) => TrainingSession(
        id: m['id'] as int,
        coachId: m['coach_id'] as int,
        title: m['title'] as String,
        coach: (m['coach_name'] ?? '') as String,
        date: DateTime.parse(m['session_date'] as String),
        time: (m['time'] ?? '') as String,
        level: (m['level'] ?? 'Beginner') as String,
        capacity: m['capacity'] as int,
        taken: (m['taken'] ?? 0) as int,
        joined: ((m['joined'] ?? 0) as int) > 0,
      );

  bool get full => !joined && taken >= capacity;
}

class SessionRequest {
  final int id;
  final String player;
  final String type; // Private or Group
  final String goal; // Improve skills or Prepare for a match
  final String? match;
  final DateTime date;
  final String time;
  final String note;
  final String status; // Pending, Accepted or Declined

  SessionRequest({
    required this.id,
    required this.player,
    required this.type,
    required this.goal,
    required this.date,
    required this.time,
    this.match,
    this.note = '',
    this.status = 'Pending',
  });

  factory SessionRequest.fromMap(Map<String, Object?> m) => SessionRequest(
        id: m['id'] as int,
        player: m['player_name'] as String,
        type: m['type'] as String,
        goal: m['goal'] as String,
        match: m['home_name'] == null ? null : '${m['home_name']} vs ${m['away_name']}',
        date: DateTime.parse(m['request_date'] as String),
        time: m['time'] as String,
        note: (m['note'] ?? '') as String,
        status: (m['status'] ?? 'Pending') as String,
      );
}

/// One step of a play. Positions go from 0 to 1:
/// x = left to right, y = from the net (0) to the back line (1).
class PlayStep {
  final String title;
  final String text;
  final Map<String, Offset> positions;
  final Offset ball;

  const PlayStep({
    required this.title,
    required this.text,
    required this.positions,
    required this.ball,
  });
}

class Play {
  final String name;
  final String category;
  final String description;
  final List<PlayStep> steps;
  bool saved;

  Play({
    required this.name,
    required this.category,
    required this.description,
    required this.steps,
    this.saved = false,
  });
}
