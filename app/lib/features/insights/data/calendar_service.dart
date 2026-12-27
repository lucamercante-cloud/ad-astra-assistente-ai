import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/analysis.dart';

final calendarServiceProvider = Provider((ref) => CalendarService());

/// Apre la schermata "Nuovo evento" di iOS, già compilata. L'app non legge il
/// calendario: sceglie e conferma sempre l'utente.
class CalendarService {
  /// true se l'utente ha salvato, false se ha annullato.
  Future<bool> add(AnalysisItem item) {
    final day = item.date!;
    final time = item.time?.split(':').map(int.parse).toList();
    final start = time == null
        ? day
        : DateTime(day.year, day.month, day.day, time[0], time[1]);

    return Add2Calendar.addEvent2Cal(
      Event(
        title: item.text,
        description: item.assignee == null
            ? null
            : 'Incaricato: ${item.assignee}',
        startDate: start,
        endDate: time == null ? start : start.add(const Duration(hours: 1)),
        allDay: time == null,
      ),
    );
  }
}
