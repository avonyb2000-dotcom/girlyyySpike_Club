import 'db_helper.dart';
import 'models.dart';
import 'plays_data.dart';

/// Keeps the logged-in user and the data loaded from the database.
/// Screens read these lists; after any change we call loadAll() again
/// so the lists always match the database.
class AppData {
  // The logged-in user
  static String userName = '';
  static String role = 'Player';
  static int? currentPlayerId;
  static int? currentCoachId;

  static const String myTeam = 'AUK'; // the club's main team

  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static const List<String> positions = [
    'Setter',
    'Libero',
    'Outside Hitter',
    'Middle Blocker',
    'Opposite',
  ];

  static const List<String> timeSlots = [
    '8:00 AM', '9:00 AM', '10:00 AM', '4:00 PM', '5:00 PM',
    '6:00 PM', '7:00 PM', '8:00 PM', '9:00 PM',
  ];

  static const List<String> takenSlots = ['9:00 AM', '6:00 PM'];

  // Data loaded from the database
  static List<Player> players = [];
  static List<Coach> coaches = [];
  static List<Team> allTeams = [];
  static List<Team> myTeams = [];
  static List<Team> openTeams = [];
  static List<Booking> bookings = [];
  static List<MatchGame> matches = [];
  static List<Standing> standings = [];
  static List<TrainingSession> sessions = [];
  static List<SessionRequest> requests = [];

  // The playbook is built-in content (court drawings), not stored in the database
  static final List<Play> plays = buildPlays();

  /// The logged-in player's row, or null if a coach is logged in.
  static Player? get currentPlayer {
    for (final p in players) {
      if (p.id == currentPlayerId) return p;
    }
    return null;
  }

  /// Reads everything the screens need from the database.
  static Future<void> loadAll() async {
    players = await DBHelper.getPlayers();
    coaches = await DBHelper.getCoaches();
    allTeams = await DBHelper.getTeams();

    if (currentPlayerId != null) {
      final ids = await DBHelper.getTeamIdsOfPlayer(currentPlayerId!);
      myTeams = allTeams.where((t) => ids.contains(t.id)).toList();
    } else {
      myTeams = allTeams.where((t) => t.coachId == currentCoachId).toList();
    }
    openTeams = allTeams.where((t) => !myTeams.contains(t)).toList();

    standings = allTeams.map((t) => Standing(t.name, t.wins, t.losses)).toList();
    bookings = currentPlayerId == null ? [] : await DBHelper.getBookings(currentPlayerId!);
    matches = await DBHelper.getMatches();
    sessions = await DBHelper.getSessions(currentPlayerId ?? -1);
    requests = currentCoachId == null ? [] : await DBHelper.getRequestsForCoach(currentCoachId!);
  }

  static void logout() {
    userName = '';
    currentPlayerId = null;
    currentCoachId = null;
  }
}
