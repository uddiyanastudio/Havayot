/// Streak helpers. A "day of use" is a day on which the user confirmed their
/// beings. The day rolls over at 05:00 (same as the daily reset).

DateTime dayOf(DateTime now) {
  final s = now.subtract(const Duration(hours: 5));
  return DateTime(s.year, s.month, s.day);
}

String isoOf(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime _shift(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

/// Consecutive days ending today (or yesterday, if today has not been used yet).
int streakOf(Set<String> used, DateTime now) {
  var d = dayOf(now);
  if (!used.contains(isoOf(d))) d = _shift(d, -1);
  var n = 0;
  while (used.contains(isoOf(d))) {
    n++;
    d = _shift(d, -1);
  }
  return n;
}

const milestones = [3, 7, 14, 21, 30, 50, 75, 100, 150, 200, 300, 365, 500, 730, 1000, 1500, 2000];

int nextMilestone(int streak) {
  for (final m in milestones) {
    if (m > streak) return m;
  }
  return streak + 100;
}

bool isMilestone(int streak) => milestones.contains(streak);

/// The seven days of the current week (Sunday first) and whether each was used.
List<bool> weekUsage(Set<String> used, DateTime now) {
  final today = dayOf(now);
  final sundayIndex = today.weekday % 7; // Sunday = 0
  final start = _shift(today, -sundayIndex);
  return [for (var i = 0; i < 7; i++) used.contains(isoOf(_shift(start, i)))];
}

int todayWeekIndex(DateTime now) => dayOf(now).weekday % 7;

String daysText(int n) {
  if (n == 1) return 'יום אחד';
  if (n == 2) return 'יומיים';
  return '$n ימים';
}

String groupDigits(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}
