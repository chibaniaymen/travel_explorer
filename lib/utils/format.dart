String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// 11818618 -> "11 818 618"
String formatNumber(num n) => n
    .round()
    .toString()
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');

/// 1417000000 -> "1.4 B", 83200000 -> "83.2 M", 5400 -> "5.4 k"
String formatCompact(num n) {
  if (n >= 1e9) return '${(n / 1e9).toStringAsFixed(1)} B';
  if (n >= 1e6) return '${(n / 1e6).toStringAsFixed(1)} M';
  if (n >= 1e3) return '${(n / 1e3).toStringAsFixed(1)} k';
  return n.round().toString();
}

/// Money: big amounts without decimals, small ones with 2 decimals.
/// 12345.6 -> "12 346", 3.14159 -> "3.14"
String formatMoney(num n) => n >= 100 ? formatNumber(n) : n.toStringAsFixed(2);

/// "just now", "12 min ago", "3 h ago", "2 days ago"
String timeAgo(Duration d) {
  if (d.inMinutes < 1) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  return '${d.inDays} days ago';
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String weekdayShort(DateTime d) => _weekdays[d.weekday - 1];
