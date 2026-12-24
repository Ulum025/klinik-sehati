import 'package:intl/intl.dart';

class SehatiFormat {
  static final NumberFormat _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static const List<String> _monthsId = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _monthsShortId = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _daysId = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _daysShortId = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static String rupiah(int amount) => _rupiah.format(amount);

  static String dateLong(DateTime date) =>
      '${date.day} ${_monthsId[date.month - 1]} ${date.year}';

  static String dateShort(DateTime date) =>
      '${date.day} ${_monthsShortId[date.month - 1]} ${date.year}';

  static String dateCompact(DateTime date) =>
      '${date.day} ${_monthsShortId[date.month - 1]}';

  static String dayDateLong(DateTime date) =>
      '${_daysId[date.weekday - 1]}, ${dateLong(date)}';

  static String dayShort(DateTime date) => _daysShortId[date.weekday - 1];

  static String dateIso(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static String dateTimeShort(DateTime dt) =>
      '${dateCompact(dt)} · ${dt.hour.toString().padLeft(2, '0')}.${dt.minute.toString().padLeft(2, '0')}';

  static String monthYear(DateTime date) =>
      '${_monthsId[date.month - 1]} ${date.year}';

  static String firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Pengguna';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  static int ageYears(DateTime? birthDate) {
    if (birthDate == null) return 0;
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age < 0 ? 0 : age;
  }

  static String greetingByHour() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String generateId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';
}
