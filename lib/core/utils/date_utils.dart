import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import 'regexp.dart';

class DateConstants {
  static const String dateFormatWithDash = 'dd/MM/yyyy';
  static const String dayMonth = 'dd-MMM';
  static const String hourMinuterAMPM = 'hh:mm a';
  static const String patientListDataFormat = 'yyyy-MM-dd';
  static const String commonDateFormatWithAMPM = 'dd-MMM-yyyy hh:mm a';
  static const String commonDateFormatWithAMPMWithSeparator =
      'dd-MM-yyyy | hh:mm a';
  static const String dateFormatWithAMPM = 'dd-MM-yyyy hh:mm a';
  static const String dateTimeFormat = 'dd-MMM-yyyy HH:mm';
  static const String dateTimeWithSecondsFormat = 'dd-MMM-yyyy HH:mm:ss';
  static const String dateTimeWithISO = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'";
  static const String dateTimeWithISOWithoutZ = "yyyy-MM-dd'T'HH:mm:ss.SSS";
  static const String dateTimeDigitsFormat = 'yyyy-MM-dd HH:mm';
  static const String dateMonthTimeFormat = 'dd MMM yyyy | HH:mm';
  static const String admissionOrderFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String dateTimeISOFormat = 'yyyy-MM-ddTHH:mm:ss';
  static const String commonDateFormat = 'dd-MMM-yyyy';
  static const String submitVitals = 'd MMM, yyyy | h:mma';
  static const String reportedPatient = 'd MMM, yy';
}

class AppDateUtils {
  static String dateToString(DateTime date,
          {String dateFormat = DateConstants.commonDateFormat}) =>
      DateFormat(dateFormat).format(date);

  DateTime minusDay(DateTime referenceDate, int numberOfDay) {
    return referenceDate.subtract(Duration(days: numberOfDay));
  }

  static DateTime? parseDate(String dateString) {
    return DateTime.tryParse(dateString) ??
        (dateString.contains('-') && dateString.contains(':')
            ? DateFormat(DateConstants.dateTimeWithSecondsFormat)
                .tryParse(dateString)
            : null);
  }

  static DateTime stringToDate(String dateString,
      {String dateFormat = DateConstants.dateFormatWithDash}) {
    try {
      return DateFormat(dateFormat).parse(dateString);
    } on Exception catch (_) {
      return DateTime.now();
    }
  }

  static String formatOnlyDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return '';
    }

    try {
      if (dateString.contains('-') && dateString.contains(' ')) {
        return dateString.split(' ')[0];
      }
      return dateString;
    } catch (e) {
      return dateString;
    }
  }

  static String formatTime(String timeString) {
    if (timeString.isEmpty) return '';

    try {
      final dateTime = DateTime.parse(timeString);
      final hour = dateTime.hour.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } catch (_) {
      final match = RegExps.formatTime.firstMatch(timeString);
      if (match != null) {
        return '${match.group(1)}:${match.group(2)}';
      }
      return timeString;
    }
  }

  static String utcToIstCustomFormat(String utcString) {
    DateTime utcDateTime = DateTime.parse(utcString).toUtc();
    DateTime istDateTime =
        utcDateTime.add(const Duration(hours: 5, minutes: 30));

    final DateFormat formatter = DateFormat(DateConstants.dateTimeFormat);
    return formatter.format(istDateTime);
  }

  String dateToDayMonth(DateTime dateTime) =>
      DateFormat(DateConstants.dayMonth).format(dateTime);

  static String calculateAge(String dateOfBirthString) {
    final currentDate = DateTime.now();
    DateTime dateOfBirth = stringToDate(
      dateOfBirthString,
      dateFormat: DateConstants.commonDateFormat,
    );

    int age = currentDate.year - dateOfBirth.year;
    int month = currentDate.month - dateOfBirth.month;
    int days = currentDate.difference(dateOfBirth).inDays;

    if (month < 0) {
      age--;
      month += 12;
    }

    List<String> ageValue = [];
    if (age > 0) {
      ageValue.add('${age}y');
    }
    if (month > 0) {
      ageValue.add('${month}m');
    }
    if (age == 0 && month == 0) {
      ageValue.add('${days}d');
    }

    return ageValue.join(' ');
  }

  String calculateAgeWithDayFormat(String dateOfBirthStr) {
    try {
      DateTime dateOfBirth;
      try {
        dateOfBirth = DateFormat('yyyy-MM-dd').parse(dateOfBirthStr);
      } catch (e) {
        return 'Invalid date format';
      }

      final now = DateTime.now();

      int years = now.year - dateOfBirth.year;
      int months = now.month - dateOfBirth.month;
      int days = now.day - dateOfBirth.day;

      if (months < 0) {
        years--;
        months += 12;
      }

      if (days < 0) {
        final prevMonth = now.month - 1 <= 0 ? 12 : now.month - 1;
        final prevMonthYear = prevMonth == 12 ? now.year - 1 : now.year;
        final daysInPrevMonth = DateTime(prevMonthYear, prevMonth + 1, 0).day;

        months--;
        if (months < 0) {
          years--;
          months += 12;
        }

        days += daysInPrevMonth;
      }

      return '${years}Y ${months}M ${days}D';
    } catch (e) {
      return 'Invalid date format';
    }
  }

  String formatEncounterDate(String encounterDateStr) {
    try {
      final DateTime dateTime = DateTime.parse(encounterDateStr);

      final DateTime localDateTime = dateTime.toLocal();

      final DateFormat formatter = DateFormat('MMM dd, yyyy, h:mm:ss a');
      return formatter.format(localDateTime);
    } catch (e) {
      return 'Invalid date format';
    }
  }

  static String? formatDateTime(String? dateString,
      {String format = DateConstants.dateMonthTimeFormat}) {
    if (dateString == null || dateString.isEmpty) return null;

    try {
      final dateTime = DateTime.parse(dateString);
      final formatter = DateFormat(format);
      return formatter.format(dateTime);
    } catch (e) {
      return dateString;
    }
  }

  static String formatTimeTo24Hour(TimeOfDay timeOfDay) {
    final hour = timeOfDay.hour.toString().padLeft(2, '0');
    final minute = timeOfDay.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String extractTimeFromDateTime(String dateTimeString) {
    try {
      if (RegExps.extractTime.hasMatch(dateTimeString)) {
        return dateTimeString;
      }
      if (RegExps.extractDateTime.hasMatch(dateTimeString)) {
        final parts = dateTimeString.split(' ');
        final timePart = parts[0];
        final period = parts[1].toUpperCase();

        final hourMinute = timePart.split(':');
        int hour = int.parse(hourMinute[0]);
        final minute = hourMinute[1];

        if (period == 'PM' && hour != 12) {
          hour += 12;
        } else if (period == 'AM' && hour == 12) {
          hour = 0;
        }

        return '${hour.toString().padLeft(2, '0')}:$minute';
      }

      final dateTime = DateTime.parse(dateTimeString);
      final hour = dateTime.hour.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } catch (e) {
      final timeMatch = RegExps.extractDateTime.firstMatch(dateTimeString);
      if (timeMatch != null) {
        final hour = timeMatch.group(1)!.padLeft(2, '0');
        final minute = timeMatch.group(2)!;
        return '$hour:$minute';
      }
      return dateTimeString;
    }
  }

  static String convertTimeToFullFormat(String timeString) {
    if (timeString.contains('GMT') || timeString.contains('T')) {
      return timeString;
    }
    try {
      final now = DateTime.now();
      final timeParts = timeString.split(' ');
      if (timeParts.length == 2) {
        final time = timeParts[0];
        final period = timeParts[1];

        final hourMinute = time.split(':');
        if (hourMinute.length == 2) {
          int hour = int.parse(hourMinute[0]);
          int minute = int.parse(hourMinute[1]);

          if (period.toUpperCase() == 'PM' && hour != 12) {
            hour += 12;
          } else if (period.toUpperCase() == 'AM' && hour == 12) {
            hour = 0;
          }
          final fullDateTime =
              DateTime(now.year, now.month, now.day, hour, minute);
          return fullDateTime.toString();
        }
      }
    } catch (e) {
      return timeString;
    }

    return timeString;
  }

  static DateTime formatTransferDate(String? dateString) {
    DateTime initialDate;

    if (dateString != null && dateString.isNotEmpty) {
      if (RegExps.dateFormat.hasMatch(dateString)) {
        initialDate =
            DateFormat(DateConstants.dateTimeFormat).parse(dateString);
      } else {
        initialDate = DateTime.parse(dateString);
      }
    } else {
      initialDate = DateTime.now();
    }

    return initialDate;
  }

  static String extractAndFormatTime(String dateTimeString) {
    if (dateTimeString.isEmpty) return '';

    try {
      if (dateTimeString.contains('GMT') ||
          dateTimeString.contains('(India Standard Time)')) {
        try {
          final dateTime = DateTime.parse(dateTimeString);
          final hour = dateTime.hour.toString().padLeft(2, '0');
          final minute = dateTime.minute.toString().padLeft(2, '0');
          return '$hour:$minute';
        } catch (e) {
          final timeRegex = RegExps.extractAndFormatTime;
          final match = timeRegex.firstMatch(dateTimeString);
          if (match != null) {
            return '${match.group(1)}:${match.group(2)}';
          }
        }
      }
      return AppDateUtils.extractTimeFromDateTime(dateTimeString);
    } catch (e) {
      return '';
    }
  }

  static String toUtcIso8601(
    String istDate, {
    String inputFormatStr = DateConstants.dateTimeFormat,
    String outputFormatStr = DateConstants.dateTimeWithISO,
  }) {
    try {
      final inputFormat = DateFormat(inputFormatStr);
      final localDateTime = inputFormat.parse(istDate);
      final utcDateTime =
          localDateTime.subtract(const Duration(hours: 5, minutes: 30));
      final outputFormat = DateFormat(outputFormatStr);
      return outputFormat.format(utcDateTime);
    } catch (e) {
      return 'Invalid date';
    }
  }

  static String convertedDateFormat(String dateString,
      {String fromThis = DateConstants.dateTimeFormat,
      String toThis = DateConstants.dateTimeDigitsFormat}) {
    if (dateString.isEmpty) return dateString;
    var dateTime = DateFormat(fromThis).parse(dateString);
    var formattedDate = DateFormat(toThis).format(dateTime.toLocal());
    return formattedDate;
  }

  static String convertToUtcIso8601FromDDMMYYYY(String dateString) {
    try {
      final inputFormat = DateFormat(DateConstants.dateFormatWithDash);
      final localDateTime = inputFormat.parse(dateString);
      final utcDateTime =
          localDateTime.subtract(const Duration(hours: 5, minutes: 30));
      return '${utcDateTime.toIso8601String()}Z';
    } catch (e) {
      return 'Invalid date';
    }
  }

  String formatAgeString(String? ageString) {
    if (ageString == null || ageString.isEmpty) {
      return '';
    }

    String? years;
    String? months;
    String? days;

    final yearRegex = RegExp(r'(\d+)Y');
    final monthRegex = RegExp(r'(\d+)M');
    final dayRegex = RegExp(r'(\d+)D');

    final yearMatch = yearRegex.firstMatch(ageString);
    if (yearMatch != null) {
      years = yearMatch.group(1);
    }

    final monthMatch = monthRegex.firstMatch(ageString);
    if (monthMatch != null) {
      months = monthMatch.group(1);
    }

    final dayMatch = dayRegex.firstMatch(ageString);
    if (dayMatch != null) {
      days = dayMatch.group(1);
    }

    final List<String> components = [];

    if (years != null && int.parse(years) > 0) {
      components.add('$years ${int.parse(years) == 1 ? 'Year' : 'Years'}');
    }

    if (months != null && int.parse(months) > 0) {
      components.add('$months ${int.parse(months) == 1 ? 'Month' : 'Months'}');
    }

    if (days != null && int.parse(days) > 0) {
      components.add('$days ${int.parse(days) == 1 ? 'Day' : 'Days'}');
    }

    return components.join(' ');
  }

  String formatDateString(String dateString) {
    dateString = dateString.trim();
    try {
      DateTime dateTime =
          DateFormat(DateConstants.submitVitals).parse(dateString);
      return DateFormat(DateConstants.reportedPatient).format(dateTime);
    } catch (e) {
      try {
        DateTime dateTime = DateFormat(DateConstants.reportedPatient)
            .parse(dateString.split('|')[0].trim());
        return DateFormat(DateConstants.reportedPatient).format(dateTime);
      } catch (e) {
        return '';
      }
    }
  }
}
