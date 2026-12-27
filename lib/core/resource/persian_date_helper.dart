class PersianDateHelper {
  PersianDateHelper._();

  static const List<String> _persianMonths = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  /// Converts Gregorian DateTime to Jalali tuple (year, month, day)
  static List<int> gregorianToJalali(int gy, int gm, int gd) {
    final gDaysInMonth = [0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    final jDaysInMonth = [0, 31, 31, 31, 31, 31, 31, 30, 30, 30, 30, 30, 29];

    int gy2 = (gm > 2) ? (gy + 1) : gy;
    int gDayNo = 365 * gy + ((gy2 + 3) ~/ 4) - ((gy2 + 99) ~/ 100) + ((gy2 + 399) ~/ 400);

    for (int i = 0; i < gm; ++i) {
      gDayNo += gDaysInMonth[i];
    }
    gDayNo += gd - 1;

    int jDayNo = gDayNo - 79;
    int jNp = jDayNo ~/ 12053;
    jDayNo %= 12053;

    int jy = 979 + 33 * jNp + 4 * (jDayNo ~/ 1461);
    jDayNo %= 1461;

    if (jDayNo >= 366) {
      jy += (jDayNo - 1) ~/ 365;
      jDayNo = (jDayNo - 1) % 365;
    }

    int jm = 0;
    int jd = 0;
    for (int i = 0; i < 11 && jDayNo >= jDaysInMonth[i + 1]; ++i) {
      jDayNo -= jDaysInMonth[i + 1];
      jm = i + 1;
    }
    jm += 1;
    jd = jDayNo + 1;

    return [jy, jm, jd];
  }

  /// Format DateTime to Persian date string e.g. "۷ دی ۱۴۰۵"
  static String formatPersianDate(DateTime dt) {
    final j = gregorianToJalali(dt.year, dt.month, dt.day);
    final monthName = _persianMonths[j[1] - 1];
    return '${_toPersianDigits(j[2])} $monthName ${_toPersianDigits(j[0])}';
  }

  /// Format DateTime to short ISO format "YYYY-MM-DD"
  static String toIsoDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  /// Converts English digits to Persian digits
  static String _toPersianDigits(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    String str = number.toString();
    for (int i = 0; i < english.length; i++) {
      str = str.replaceAll(english[i], persian[i]);
    }
    return str;
  }
}
