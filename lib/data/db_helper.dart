import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// DBHelper opens the SQLite database, creates the tables,
/// and has one method for every query the app needs.
class DBHelper {
  static Database? _db;

  /// Returns the open database (opens it the first time).
  static Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'spike_club.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  /// Turns a date into text like 2026-11-29 to store it in the database.
  static String dateText(DateTime d) => d.toIso8601String().substring(0, 10);

  static DateTime _daysFromNow(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).add(Duration(days: days));
  }

  // ---------------------------------------------------------------------------
  // CREATE TABLES (runs once, the first time the app opens)
  // ---------------------------------------------------------------------------
  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE players (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT,
        password TEXT NOT NULL,
        position TEXT,
        skill_level TEXT,
        age INTEGER,
        height_cm INTEGER,
        sessions_with_coach INTEGER DEFAULT 0
      )''');

    await db.execute('''
      CREATE TABLE coaches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT,
        password TEXT NOT NULL,
        specialty TEXT,
        court_type TEXT,
        years_experience INTEGER,
        bio TEXT
      )''');

    await db.execute('''
      CREATE TABLE teams (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        coach_id INTEGER,
        name TEXT NOT NULL,
        category TEXT,
        court_type TEXT,
        size INTEGER,
        wins INTEGER DEFAULT 0,
        losses INTEGER DEFAULT 0,
        FOREIGN KEY (coach_id) REFERENCES coaches(id)
      )''');

    await db.execute('''
      CREATE TABLE team_members (
        team_id INTEGER NOT NULL,
        player_id INTEGER NOT NULL,
        PRIMARY KEY (team_id, player_id),
        FOREIGN KEY (team_id) REFERENCES teams(id),
        FOREIGN KEY (player_id) REFERENCES players(id)
      )''');

    await db.execute('''
      CREATE TABLE court_bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        player_id INTEGER NOT NULL,
        court_type TEXT NOT NULL,
        booking_date TEXT NOT NULL,
        time_slot TEXT NOT NULL,
        num_players INTEGER NOT NULL,
        status TEXT DEFAULT 'Confirmed',
        FOREIGN KEY (player_id) REFERENCES players(id)
      )''');

    await db.execute('''
      CREATE TABLE matches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        home_team_id INTEGER NOT NULL,
        away_team_id INTEGER NOT NULL,
        match_date TEXT NOT NULL,
        place TEXT,
        home_sets INTEGER DEFAULT 0,
        away_sets INTEGER DEFAULT 0,
        FOREIGN KEY (home_team_id) REFERENCES teams(id),
        FOREIGN KEY (away_team_id) REFERENCES teams(id)
      )''');

    await db.execute('''
      CREATE TABLE set_scores (
        match_id INTEGER NOT NULL,
        set_number INTEGER NOT NULL,
        home_points INTEGER NOT NULL,
        away_points INTEGER NOT NULL,
        PRIMARY KEY (match_id, set_number),
        FOREIGN KEY (match_id) REFERENCES matches(id)
      )''');

    await db.execute('''
      CREATE TABLE training_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        coach_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        session_date TEXT NOT NULL,
        time TEXT,
        level TEXT,
        capacity INTEGER NOT NULL,
        FOREIGN KEY (coach_id) REFERENCES coaches(id)
      )''');

    await db.execute('''
      CREATE TABLE session_attendance (
        session_id INTEGER NOT NULL,
        player_id INTEGER NOT NULL,
        present INTEGER DEFAULT 0,
        PRIMARY KEY (session_id, player_id),
        FOREIGN KEY (session_id) REFERENCES training_sessions(id),
        FOREIGN KEY (player_id) REFERENCES players(id)
      )''');

    await db.execute('''
      CREATE TABLE session_requests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        player_id INTEGER NOT NULL,
        coach_id INTEGER NOT NULL,
        match_id INTEGER,
        type TEXT NOT NULL,
        goal TEXT NOT NULL,
        request_date TEXT NOT NULL,
        time TEXT NOT NULL,
        note TEXT,
        status TEXT DEFAULT 'Pending',
        FOREIGN KEY (player_id) REFERENCES players(id),
        FOREIGN KEY (coach_id) REFERENCES coaches(id),
        FOREIGN KEY (match_id) REFERENCES matches(id)
      )''');

    await _insertSampleData(db);
  }

  // ---------------------------------------------------------------------------
  // SAMPLE DATA (so the app is not empty the first time)
  // Every sample account uses the password: pass1234
  // ---------------------------------------------------------------------------
  static Future<void> _insertSampleData(Database db) async {
    const coaches = [
      ['Coach Omar', 'omar@spike.com', 'Serving & attacking', 'Indoor', 9,
        'Former club outside hitter. Focuses on jump serves, approach timing and smart shot selection.'],
      ['Coach Lana', 'lana@spike.com', 'Blocking & defense', 'Indoor', 6,
        'Former middle blocker. Teaches block timing, footwork and reading the hitter.'],
      ['Coach Karwan', 'karwan@spike.com', 'Setting & team tactics', 'Indoor', 12,
        'Runs team systems: rotations, serve receive and fast offense.'],
      ['Coach Nina', 'nina@spike.com', 'Beach pairs & footwork', 'Beach', 5,
        'Beach player who teaches movement in sand and two-player tactics.'],
    ];
    for (final c in coaches) {
      await db.rawInsert(
        'INSERT INTO coaches (name, email, phone, password, specialty, court_type, years_experience, bio) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [c[0], c[1], '07500000000', 'pass1234', c[2], c[3], c[4], c[5]],
      );
    }

    const players = [
      ['Sara Ahmed', 'sara@spike.com', 'Setter', 'Intermediate', 21, 172, 6],
      ['Dana Karim', 'dana@spike.com', 'Libero', 'Pro', 22, 165, 9],
      ['Rawa Aziz', 'rawa@spike.com', 'Outside Hitter', 'Intermediate', 20, 178, 4],
      ['Lina Hassan', 'lina@spike.com', 'Middle Blocker', 'Intermediate', 23, 181, 5],
      ['Shna Omar', 'shna@spike.com', 'Opposite', 'Beginner', 19, 175, 3],
      ['Avin Salar', 'avin@spike.com', 'Outside Hitter', 'Beginner', 20, 170, 2],
      ['Hawre Jalal', 'hawre@spike.com', 'Middle Blocker', 'Pro', 24, 192, 7],
      ['Rozh Kamal', 'rozh@spike.com', 'Opposite', 'Intermediate', 22, 183, 1],
      ['Zana Rasul', 'zana@spike.com', 'Setter', 'Pro', 25, 186, 0],
      ['Bawan Ali', 'bawan@spike.com', 'Libero', 'Intermediate', 21, 174, 0],
      ['Dilan Aziz', 'dilan@spike.com', 'Outside Hitter', 'Pro', 23, 188, 0],
      ['Nali Faraj', 'nali@spike.com', 'Middle Blocker', 'Beginner', 18, 179, 0],
    ];
    for (final p in players) {
      await db.rawInsert(
        'INSERT INTO players (name, email, phone, password, position, skill_level, age, height_cm, sessions_with_coach) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [p[0], p[1], '07500000000', 'pass1234', p[2], p[3], p[4], p[5], p[6]],
      );
    }

    // [coach_id, name, category, court_type, size, wins, losses]
    const teams = [
      [1, 'AUK', 'Mixed', 'Indoor', 9, 5, 1],
      [null, 'UOD', 'Men', 'Indoor', 12, 2, 4],
      [3, 'Ace Kings', 'Mixed', 'Indoor', 12, 3, 3],
      [2, 'Dig Squad', 'Women', 'Beach', 12, 4, 2],
      [4, 'Sunset Sand', 'Women', 'Beach', 4, 1, 5],
    ];
    for (final t in teams) {
      await db.rawInsert(
        'INSERT INTO teams (coach_id, name, category, court_type, size, wins, losses) VALUES (?, ?, ?, ?, ?, ?, ?)',
        t,
      );
    }

    // [team_id, player_id]
    const members = [
      [1, 1], [1, 2], [1, 3], [1, 4], [1, 5],
      [2, 7], [2, 9], [3, 10], [3, 11], [4, 12], [4, 8], [5, 1], [5, 6],
    ];
    for (final m in members) {
      await db.rawInsert('INSERT INTO team_members (team_id, player_id) VALUES (?, ?)', m);
    }

    // Bookings for Sara (player 1): [days from today, court, slot, players]
    final bookings = [
      [3, 'Indoor', '6:00 PM', 12],
      [7, 'Beach', '5:00 PM', 4],
      [9, 'Indoor', '8:00 PM', 8],
      [-7, 'Indoor', '7:00 PM', 10],
    ];
    for (final b in bookings) {
      await db.rawInsert(
        'INSERT INTO court_bookings (player_id, court_type, booking_date, time_slot, num_players) VALUES (?, ?, ?, ?, ?)',
        [1, b[1], dateText(_daysFromNow(b[0] as int)), b[2], b[3]],
      );
    }

    // Matches: [home_team_id, away_team_id, days from today, place, set scores]
    final matches = [
      [2, 1, 3, 'Indoor · Court A · League', <List<int>>[]],
      [3, 1, 6, 'Indoor · Court C · League', <List<int>>[]],
      [1, 4, 10, 'Beach · Sand court 1 · Friendly', <List<int>>[]],
      [1, 3, -4, 'Indoor · Court A', [[25, 21], [23, 25], [25, 18], [26, 24]]],
      [4, 1, -8, 'Beach · Sand court 1', [[25, 20], [18, 25], [25, 22], [21, 25], [15, 13]]],
      [1, 2, -11, 'Indoor · Court B', [[25, 17], [25, 19], [25, 22]]],
    ];
    for (final m in matches) {
      final sets = m[4] as List<List<int>>;
      final homeSets = sets.where((s) => s[0] > s[1]).length;
      final matchId = await db.rawInsert(
        'INSERT INTO matches (home_team_id, away_team_id, match_date, place, home_sets, away_sets) VALUES (?, ?, ?, ?, ?, ?)',
        [m[0], m[1], dateText(_daysFromNow(m[2] as int)), m[3], homeSets, sets.length - homeSets],
      );
      for (int i = 0; i < sets.length; i++) {
        await db.rawInsert(
          'INSERT INTO set_scores (match_id, set_number, home_points, away_points) VALUES (?, ?, ?, ?)',
          [matchId, i + 1, sets[i][0], sets[i][1]],
        );
      }
    }

    // Training: [coach_id, title, days from today, time, level, capacity, players who joined]
    final sessions = [
      [1, 'Serving accuracy', 2, '5:00 PM · 90 min', 'Beginner', 12, [1, 2, 3, 4, 5, 6, 7, 8]],
      [2, 'Blocking footwork', 6, '6:30 PM · 60 min', 'Intermediate', 10, [2, 3, 4, 5, 6, 7]],
      [3, '5-1 rotation drills', 8, '7:00 PM · 90 min', 'Pro', 6, [2, 7, 9, 10, 11, 12]],
      [4, 'Beach pairs basics', 11, '10:00 AM · 60 min', 'Beginner', 8, [6, 8, 12]],
    ];
    for (final s in sessions) {
      final sessionId = await db.rawInsert(
        'INSERT INTO training_sessions (coach_id, title, session_date, time, level, capacity) VALUES (?, ?, ?, ?, ?, ?)',
        [s[0], s[1], dateText(_daysFromNow(s[2] as int)), s[3], s[4], s[5]],
      );
      for (final playerId in s[6] as List<int>) {
        await db.rawInsert('INSERT INTO session_attendance (session_id, player_id) VALUES (?, ?)', [sessionId, playerId]);
      }
    }

    // Requests sent to Coach Omar
    await db.rawInsert(
      'INSERT INTO session_requests (player_id, coach_id, match_id, type, goal, request_date, time, note) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [6, 1, null, 'Private', 'Improve skills', dateText(_daysFromNow(9)), '5:00 PM', 'Jump serve'],
    );
    await db.rawInsert(
      'INSERT INTO session_requests (player_id, coach_id, match_id, type, goal, request_date, time, note) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [7, 1, 3, 'Group', 'Prepare for a match', dateText(_daysFromNow(8)), '4:00 PM', ''],
    );
  }

  // ---------------------------------------------------------------------------
  // ACCOUNTS
  // ---------------------------------------------------------------------------

  /// Returns the player row if the email and password are correct, else null.
  static Future<Map<String, Object?>?> loginPlayer(String email, String password) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT * FROM players WHERE email = ? AND password = ?',
      [email.trim().toLowerCase(), password],
    );
    return rows.isEmpty ? null : rows.first;
  }

  static Future<Map<String, Object?>?> loginCoach(String email, String password) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT * FROM coaches WHERE email = ? AND password = ?',
      [email.trim().toLowerCase(), password],
    );
    return rows.isEmpty ? null : rows.first;
  }

  /// True if this email is already used by a player or a coach.
  static Future<bool> emailExists(String email) async {
    final db = await database;
    final e = email.trim().toLowerCase();
    final p = await db.rawQuery('SELECT id FROM players WHERE email = ?', [e]);
    final c = await db.rawQuery('SELECT id FROM coaches WHERE email = ?', [e]);
    return p.isNotEmpty || c.isNotEmpty;
  }

  static Future<int> insertPlayer(String name, String email, String phone, String password) async {
    final db = await database;
    return db.rawInsert(
      'INSERT INTO players (name, email, phone, password, position, skill_level, age, height_cm) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [name, email.trim().toLowerCase(), phone, password, 'Setter', 'Beginner', 18, 170],
    );
  }

  static Future<int> insertCoach(String name, String email, String phone, String password) async {
    final db = await database;
    return db.rawInsert(
      'INSERT INTO coaches (name, email, phone, password, specialty, court_type, years_experience, bio) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [name, email.trim().toLowerCase(), phone, password, 'General volleyball', 'Indoor', 1, 'New coach at Spike Club.'],
    );
  }

  static Future<int> updatePlayerProfile(int id, int age, int height, String position, String skill) async {
    final db = await database;
    return db.rawUpdate(
      'UPDATE players SET age = ?, height_cm = ?, position = ?, skill_level = ? WHERE id = ?',
      [age, height, position, skill, id],
    );
  }

  static Future<List<Player>> getPlayers() async {
    final db = await database;
    final rows = await db.rawQuery('SELECT * FROM players ORDER BY name');
    return rows.map(Player.fromMap).toList();
  }

  static Future<List<Coach>> getCoaches() async {
    final db = await database;
    final rows = await db.rawQuery('SELECT * FROM coaches ORDER BY name');
    return rows.map(Coach.fromMap).toList();
  }

  // ---------------------------------------------------------------------------
  // TEAMS
  // ---------------------------------------------------------------------------

  /// All teams with their coach name and member names.
  static Future<List<Team>> getTeams() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT t.*, c.name AS coach_name FROM teams t '
      'LEFT JOIN coaches c ON c.id = t.coach_id ORDER BY t.name',
    );
    final teams = rows.map(Team.fromMap).toList();
    for (final team in teams) {
      final members = await db.rawQuery(
        'SELECT p.name FROM team_members tm JOIN players p ON p.id = tm.player_id '
        'WHERE tm.team_id = ? ORDER BY p.name',
        [team.id],
      );
      team.players = members.map((m) => m['name'] as String).toList();
    }
    return teams;
  }

  /// IDs of the teams a player belongs to.
  static Future<List<int>> getTeamIdsOfPlayer(int playerId) async {
    final db = await database;
    final rows = await db.rawQuery('SELECT team_id FROM team_members WHERE player_id = ?', [playerId]);
    return rows.map((r) => r['team_id'] as int).toList();
  }

  /// Creates a team, adds its members, and returns the new team id.
  static Future<int> insertTeam({
    required String name,
    required String category,
    required String courtType,
    required int size,
    int? coachId,
    List<int> playerIds = const [],
  }) async {
    final db = await database;
    final teamId = await db.rawInsert(
      'INSERT INTO teams (coach_id, name, category, court_type, size) VALUES (?, ?, ?, ?, ?)',
      [coachId, name, category, courtType, size],
    );
    for (final playerId in playerIds) {
      await db.rawInsert('INSERT INTO team_members (team_id, player_id) VALUES (?, ?)', [teamId, playerId]);
    }
    return teamId;
  }

  /// Adds a player to an existing team.
  static Future<int> joinTeam(int teamId, int playerId) async {
    final db = await database;
    return db.rawInsert('INSERT OR IGNORE INTO team_members (team_id, player_id) VALUES (?, ?)', [teamId, playerId]);
  }

  // ---------------------------------------------------------------------------
  // COURT BOOKINGS
  // ---------------------------------------------------------------------------

  static Future<List<Booking>> getBookings(int playerId) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT * FROM court_bookings WHERE player_id = ? ORDER BY booking_date',
      [playerId],
    );
    return rows.map(Booking.fromMap).toList();
  }

  static Future<int> insertBooking(int playerId, String courtType, DateTime date, String slot, int players) async {
    final db = await database;
    return db.rawInsert(
      'INSERT INTO court_bookings (player_id, court_type, booking_date, time_slot, num_players) VALUES (?, ?, ?, ?, ?)',
      [playerId, courtType, dateText(date), slot, players],
    );
  }

  static Future<int> cancelBooking(int bookingId) async {
    final db = await database;
    return db.rawUpdate("UPDATE court_bookings SET status = 'Cancelled' WHERE id = ?", [bookingId]);
  }

  // ---------------------------------------------------------------------------
  // MATCHES AND RESULTS
  // ---------------------------------------------------------------------------

  static Future<List<MatchGame>> getMatches() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT m.*, h.name AS home_name, a.name AS away_name FROM matches m '
      'JOIN teams h ON h.id = m.home_team_id '
      'JOIN teams a ON a.id = m.away_team_id '
      'ORDER BY m.match_date',
    );
    final matches = rows.map(MatchGame.fromMap).toList();
    for (final match in matches) {
      final sets = await db.rawQuery(
        'SELECT home_points, away_points FROM set_scores WHERE match_id = ? ORDER BY set_number',
        [match.id],
      );
      match.sets = sets.map((s) => '${s['home_points']}-${s['away_points']}').toList();
    }
    return matches;
  }

  /// Saves a finished match, its set scores, and updates the teams' wins and losses.
  static Future<void> insertMatchResult({
    required int homeId,
    required int awayId,
    required List<List<int>> sets, // [[25, 21], [23, 25], ...]
  }) async {
    final db = await database;
    final homeSets = sets.where((s) => s[0] > s[1]).length;
    final awaySets = sets.length - homeSets;
    final matchId = await db.rawInsert(
      'INSERT INTO matches (home_team_id, away_team_id, match_date, place, home_sets, away_sets) VALUES (?, ?, ?, ?, ?, ?)',
      [homeId, awayId, dateText(DateTime.now()), 'Result entered in the app', homeSets, awaySets],
    );
    for (int i = 0; i < sets.length; i++) {
      await db.rawInsert(
        'INSERT INTO set_scores (match_id, set_number, home_points, away_points) VALUES (?, ?, ?, ?)',
        [matchId, i + 1, sets[i][0], sets[i][1]],
      );
    }
    final winnerId = homeSets > awaySets ? homeId : awayId;
    final loserId = winnerId == homeId ? awayId : homeId;
    await db.rawUpdate('UPDATE teams SET wins = wins + 1 WHERE id = ?', [winnerId]);
    await db.rawUpdate('UPDATE teams SET losses = losses + 1 WHERE id = ?', [loserId]);
  }

  // ---------------------------------------------------------------------------
  // TRAINING SESSIONS
  // ---------------------------------------------------------------------------

  /// All sessions, with how many players joined and whether [playerId] joined.
  static Future<List<TrainingSession>> getSessions(int playerId) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT s.*, c.name AS coach_name, '
      '(SELECT COUNT(*) FROM session_attendance a WHERE a.session_id = s.id) AS taken, '
      '(SELECT COUNT(*) FROM session_attendance a WHERE a.session_id = s.id AND a.player_id = ?) AS joined '
      'FROM training_sessions s JOIN coaches c ON c.id = s.coach_id '
      'ORDER BY s.session_date',
      [playerId],
    );
    return rows.map(TrainingSession.fromMap).toList();
  }

  static Future<int> joinSession(int sessionId, int playerId) async {
    final db = await database;
    return db.rawInsert('INSERT INTO session_attendance (session_id, player_id) VALUES (?, ?)', [sessionId, playerId]);
  }

  static Future<int> leaveSession(int sessionId, int playerId) async {
    final db = await database;
    return db.rawDelete('DELETE FROM session_attendance WHERE session_id = ? AND player_id = ?', [sessionId, playerId]);
  }

  static Future<int> insertSession(int coachId, String title, DateTime date, String level, int capacity) async {
    final db = await database;
    return db.rawInsert(
      'INSERT INTO training_sessions (coach_id, title, session_date, time, level, capacity) VALUES (?, ?, ?, ?, ?, ?)',
      [coachId, title, dateText(date), '6:00 PM · 90 min', level, capacity],
    );
  }

  // ---------------------------------------------------------------------------
  // SESSION REQUESTS (player asks a coach for training)
  // ---------------------------------------------------------------------------

  static Future<int> insertRequest({
    required int playerId,
    required int coachId,
    int? matchId,
    required String type,
    required String goal,
    required DateTime date,
    required String time,
    String note = '',
  }) async {
    final db = await database;
    return db.rawInsert(
      'INSERT INTO session_requests (player_id, coach_id, match_id, type, goal, request_date, time, note) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [playerId, coachId, matchId, type, goal, dateText(date), time, note],
    );
  }

  static Future<List<SessionRequest>> getRequestsForCoach(int coachId) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT r.*, p.name AS player_name, h.name AS home_name, w.name AS away_name '
      'FROM session_requests r '
      'JOIN players p ON p.id = r.player_id '
      'LEFT JOIN matches m ON m.id = r.match_id '
      'LEFT JOIN teams h ON h.id = m.home_team_id '
      'LEFT JOIN teams w ON w.id = m.away_team_id '
      'WHERE r.coach_id = ? ORDER BY r.id DESC',
      [coachId],
    );
    return rows.map(SessionRequest.fromMap).toList();
  }

  static Future<int> updateRequestStatus(int requestId, String status) async {
    final db = await database;
    return db.rawUpdate('UPDATE session_requests SET status = ? WHERE id = ?', [status, requestId]);
  }
}
