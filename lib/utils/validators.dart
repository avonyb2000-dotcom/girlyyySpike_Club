/// All the form validation rules of the app.
/// Each function returns an error message, or null when the value is OK.
class Validators {
  static String? name(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Name is required';
    if (!RegExp(r'^[a-zA-Z؀-ۿ ]+$').hasMatch(v)) {
      return 'Name can only contain letters';
    }
    if (v.length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Email is required';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(v)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? phone(String? value) {
    final v = (value ?? '').replaceAll(' ', '');
    if (v.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^\d+$').hasMatch(v)) return 'Phone number must contain digits only';
    if (v.length < 10 || v.length > 11) return 'Phone number must be 10-11 digits';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'\d').hasMatch(v)) return 'Password must include at least one number';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  /// Text that must be between [min] and [max] characters.
  static String? textLength(String? value, String field, int min, int max) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return '$field is required';
    if (v.length < min || v.length > max) {
      return '$field must be $min-$max characters';
    }
    return null;
  }

  /// A whole number between [min] and [max].
  static String? intRange(String? value, String field, int min, int max) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return '$field is required';
    final n = int.tryParse(v);
    if (n == null || n < min || n > max) {
      return '$field must be a whole number from $min to $max';
    }
    return null;
  }

  static String? notPast(DateTime? date) {
    if (date == null) return 'Please pick a date';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (date.isBefore(today)) return 'Date cannot be in the past';
    return null;
  }

  /// Checks one volleyball set. [target] is 25 for sets 1-4 and 15 for set 5.
  static String? volleyballSet(String home, String away, int target) {
    if (home.isEmpty || away.isEmpty) return 'Enter both scores';
    final a = int.tryParse(home);
    final b = int.tryParse(away);
    if (a == null || b == null || a < 0 || b < 0) return 'Scores must be whole numbers';
    if (a == b) return 'A set cannot end in a tie';
    final winner = a > b ? a : b;
    final loser = a > b ? b : a;
    if (winner < target) return 'The winner must reach $target points';
    if (winner == target && winner - loser < 2) {
      return 'Must win by 2 points (e.g. $target-${target - 2})';
    }
    if (winner > target && winner - loser != 2) {
      return 'Past $target, the set ends at a 2-point lead';
    }
    return null;
  }
}
