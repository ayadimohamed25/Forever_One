import 'package:intl/intl.dart' show DateFormat;
// Shared display formats, so money and dates look identical on every screen.

/// Stock movements made by a sale or purchase carry a system note with the
/// record's id ("Sale 470538d3-..."): show just the kind, not the id.
String movementNote(
  String note, {
  required String sale,
  required String purchase,
  String Function(String number)? returned,
}) {
  // "Return · FAC-2026-0070 cancelled (AV-2026-0001)": a cancelled sale or
  // purchase put its stock back; the number and credit note stay as written.
  final r = RegExp(r'^Return · (\S+) cancelled( \(.+\))?$').firstMatch(note.trim());
  if (r != null && returned != null) return returned(r.group(1)!) + (r.group(2) ?? '');
  final m = RegExp(r'^(Sale|Purchase) [0-9a-fA-F-]{36}$').firstMatch(note.trim());
  if (m == null) return note.trim();
  return m.group(1) == 'Sale' ? sale : purchase;
}

/// "Concentré de tomate 800 g": the number and its unit never split over two
/// lines (a lone "g" on the second line).
String keepUnit(String name) => name.replaceAllMapped(
  RegExp(r'(\d) (g|kg|mg|l|L|cl|ml|pcs)\b'),
  (m) => '${m[1]}$_nbsp${m[2]}',
);

/// "2 801.55 DT" written with plain spaces (the AI does) stays on one line.
String keepAmounts(String text) => text
    .replaceAllMapped(
      RegExp(r'(?<![\d.,])\d{1,3}(?: \d{3})+(?=[.,]\d{2}\b| DT\b)'),
      (m) => m[0]!.replaceAll(' ', _nbsp),
    )
    .replaceAllMapped(RegExp(r'(\d) DT\b'), (m) => '${m[1]}${_nbsp}DT');

String _two(int n) => n.toString().padLeft(2, '0');

/// Non-breaking space: groups digits and keeps "DT" on the same line.
const _nbsp = ' ';

/// A phone number as "74 371 600": a Tunisian number typed without spaces
/// (8 digits) gets them; anything else (+216..., extensions) is kept as typed.
/// The groups are joined by non-breaking spaces so a number never splits
/// over two lines.
String formatPhone(String? raw) {
  final t = (raw ?? '').trim();
  if (!RegExp(r'^[0-9 ]+$').hasMatch(t)) return t;
  final d = t.replaceAll(' ', '');
  if (d.length != 8) return t.replaceAll(' ', _nbsp);
  return '${d.substring(0, 2)}$_nbsp${d.substring(2, 5)}$_nbsp${d.substring(5)}';
}


/// 4 005.00 — thousands separated by a space, always two decimals.
String formatAmount(double amount) {
  final negative = amount < 0;
  final fixed = amount.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts[0];
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(_nbsp);
    grouped.write(whole[i]);
  }
  return '${negative ? '−' : ''}$grouped.${parts[1]}';
}

/// 4 005.00 DT — the one money format used everywhere.
String formatDT(double amount) => '${formatAmount(amount)}${_nbsp}DT';

/// +53.55 DT for money coming in, −53.55 DT for money going out.
String formatSignedDT(double amount, {required bool incoming}) =>
    '${incoming ? '+' : '−'}${formatAmount(amount.abs())}${_nbsp}DT';

/// 17/09/2026
String formatDate(DateTime date) =>
    '${_two(date.day)}/${_two(date.month)}/${date.year}';

/// 17/09/2026 · 14:05
String formatDateTime(DateTime date) =>
    '${formatDate(date)} · ${_two(date.hour)}:${_two(date.minute)}';

/// "17 Nov 2026" / "17 nov. 2026": the date under a name in phone lists.
String formatDateShort(DateTime date, [String? locale]) =>
    DateFormat('d MMM y', locale).format(date);
