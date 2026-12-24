/// A continuous service period. Deadlines are inclusive.
class VisitWindow {
  /// When the queue opens.
  final DateTime opens;

  /// When the visit must finish, including the buffer.
  final DateTime closes;

  /// Latest admission to the queue, inclusive. Defaults to closing.
  final DateTime? lastEntry;

  /// Latest start of service, inclusive. Defaults to closing.
  final DateTime? lastStart;

  /// Create a continuous interval.
  const VisitWindow(
      {required this.opens,
      required this.closes,
      this.lastEntry,
      this.lastStart});
}

/// A place with one or more staffed service periods.
class Venue {
  /// Stable venue identifier.
  final String id;

  /// Staffed intervals in any order. Use two intervals for a lunch break.
  final List<VisitWindow> windows;

  /// Journey from the departure point in minutes.
  final int travelMinutes;

  /// Queue delay after admission.
  final int waitMinutes;

  /// Time spent receiving the service.
  final int serviceMinutes;

  /// Extra margin required at the end of the visit.
  final int bufferMinutes;

  /// Describe travel and processing times for one venue.
  const Venue(
      {required this.id,
      required this.windows,
      required this.travelMinutes,
      required this.serviceMinutes,
      this.waitMinutes = 0,
      this.bufferMinutes = 0});
}

/// Outcome of comparing one visit with the selected interval.
enum VisitReason {
  /// All constraints are satisfied.
  ok('ok'),

  /// The visitor would arrive too late to enter.
  entryClosed('entry-closed'),

  /// The queue would delay service past its start deadline.
  queueTooLong('queue-too-long'),

  /// The service and buffer would exceed opening hours.
  finishTooLate('finish-too-late'),

  /// The venue provided no intervals.
  noWindow('no-window');

  /// Machine-readable reason shared with the TypeScript API.
  final String code;
  const VisitReason(this.code);
}

/// Instants are UTC. Convert to venue time when displaying them.
class Visit {
  /// Stable venue identifier.
  final String id;

  /// First failed deadline, or success.
  final VisitReason reason;

  /// Arrival at the premises before any wait for opening.
  final DateTime arrival;

  /// Time of joining the queue.
  final DateTime? admission;

  /// Projected service start.
  final DateTime? start;

  /// Projected finish, excluding the buffer.
  final DateTime? finish;

  /// Last feasible departure, or null if even arriving at opening fails.
  final DateTime? latestDeparture;

  /// Zero-based index of the selected input interval.
  final int? windowIndex;

  /// Delay still available. Negative values indicate a missed deadline.
  final double? slackMinutes;
  const Visit._(this.id, this.arrival, this.reason,
      {this.admission,
      this.start,
      this.finish,
      this.latestDeparture,
      this.windowIndex,
      this.slackMinutes});

  /// Whether this visit fits every supplied cutoff.
  bool get canFinish => reason == VisitReason.ok;
}

Duration _minutes(int value) {
  if (value < 0 || value > 5256000) throw ArgumentError.value(value, 'minutes');
  return Duration(minutes: value);
}

/// Evaluate an individual visit against every continuous window.
Visit evaluateVisit(Venue venue, {DateTime? now}) {
  if (venue.id.trim().isEmpty) throw ArgumentError('Missing venue ID');
  final time = (now ?? DateTime.now()).toUtc();
  final travel = _minutes(venue.travelMinutes),
      queue = _minutes(venue.waitMinutes),
      service = _minutes(venue.serviceMinutes),
      buffer = _minutes(venue.bufferMinutes);
  final arrival = time.add(travel);
  Visit? best;
  for (final (i, w) in venue.windows.indexed) {
    final open = w.opens.toUtc(),
        close = w.closes.toUtc(),
        entry = (w.lastEntry ?? w.closes).toUtc(),
        deadline = (w.lastStart ?? w.closes).toUtc();
    if (!open.isBefore(close) ||
        entry.isBefore(open) ||
        entry.isAfter(close) ||
        deadline.isBefore(open) ||
        deadline.isAfter(close)) throw ArgumentError('Invalid service window');
    final admission = arrival.isBefore(open) ? open : arrival;
    final start = admission.add(queue), finish = start.add(service);
    final last = [
      entry,
      deadline.subtract(queue),
      close.subtract(service + buffer + queue)
    ].reduce((a, b) => a.isBefore(b) ? a : b);
    final leave = last.isBefore(open) ? null : last.subtract(travel);
    final reason = admission.isAfter(entry)
        ? VisitReason.entryClosed
        : start.isAfter(deadline)
            ? VisitReason.queueTooLong
            : finish.add(buffer).isAfter(close)
                ? VisitReason.finishTooLate
                : VisitReason.ok;
    final v = Visit._(venue.id, arrival, reason,
        admission: admission,
        start: start,
        finish: finish,
        latestDeparture: leave,
        windowIndex: i,
        slackMinutes: leave == null
            ? null
            : leave.difference(time).inMicroseconds / 60000000);
    if (best == null ||
        (v.canFinish && (!best.canFinish || finish.isBefore(best.finish!))) ||
        (!v.canFinish &&
            !best.canFinish &&
            leave != null &&
            (best.latestDeparture == null ||
                leave.isAfter(best.latestDeparture!)))) best = v;
  }
  return best ?? Visit._(venue.id, arrival, VisitReason.noWindow);
}

int _compare(Visit a, Visit b) {
  if (a.canFinish != b.canFinish) return a.canFinish ? -1 : 1;
  if (a.finish == null) return b.finish == null ? 0 : 1;
  if (b.finish == null) return -1;
  return a.finish!.compareTo(b.finish!);
}

/// Use a single clock snapshot and preserve supplied order on ties.
List<Visit> findVisits(Iterable<Venue> venues,
    {DateTime? now, bool includeMisses = false, Comparator<Visit>? compare}) {
  final time = now ?? DateTime.now();
  final rows = venues
      .map((v) => evaluateVisit(v, now: time))
      .where((v) => v.canFinish || includeMisses)
      .indexed
      .toList();
  rows.sort((a, b) {
    final rank = (compare ?? _compare)(a.$2, b.$2);
    return rank == 0 ? a.$1.compareTo(b.$1) : rank;
  });
  return rows.map((v) => v.$2).toList();
}
