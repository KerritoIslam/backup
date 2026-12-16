class GregorianDateDifference{
  GregorianDateDifference({required this.years, required this.months, required this.days});

  int years;
  int months;
  int days;
}

class GregorianDate{
  static bool leapYear(DateTime date) {
    if(date.year%4 == 0) {
      if(date.year%100 == 0){
        return date.year%400 == 0;
      }
      return true;
    }
    return false;
  }

  static GregorianDateDifference differenceInYearsMonthsDays(DateTime dt1, DateTime dt2) {
    List<int> simpleYear = [31,28,31,30,31,30,31,31,30,31,30,31];
    if(dt1.isAfter(dt2)) {
      DateTime temp = dt1;
      dt1 = dt2;
      dt2 = temp;
    }
    int totalMonthsDifference = ((dt2.year*12) + (dt2.month - 1)) - ((dt1.year*12) + (dt1.month - 1));
    int years = (totalMonthsDifference/12).floor();
    int months = totalMonthsDifference%12;
    late int days;
    if(dt2.day >= dt1.day) {days = dt2.day - dt1.day;}
    else {
      int monthDays = dt2.month == 3
          ? (leapYear(dt2)? 29: 28)
          : (dt2.month - 2 == -1? simpleYear[11]: simpleYear[dt2.month - 2]);
      int day = dt1.day;
      if(day > monthDays) day = monthDays;
      days = monthDays - (day - dt2.day);
      months--;
    }
    if(months < 0) {
      months = 11;
      years--;
    }
    return GregorianDateDifference(years: years, months: months, days: days);
  }

  static GregorianDateDifference differenceInMonths(DateTime dt1, DateTime dt2){
    GregorianDateDifference inYears = differenceInYearsMonthsDays(dt1, dt2);
    int difMonths = (inYears.years*12) + inYears.months;
    return GregorianDateDifference(years: 0, months: difMonths, days: inYears.days);
  }

  static GregorianDateDifference differenceInDays(DateTime dt1, DateTime dt2) {
    if(dt1.isAfter(dt2)) {
      DateTime temp = dt1;
      dt1 = dt2;
      dt2 = temp;
    }
    return GregorianDateDifference(years: 0, months: 0, days: dt2.difference(dt1).inDays);
  }
}