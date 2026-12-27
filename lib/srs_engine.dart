enum SrsRating { again, good }

class SrsState {
  final int reps;
  final int intervalDays;
  final double ease;
  final int lapses;
  final DateTime dueAt;

  const SrsState({
    required this.reps,
    required this.intervalDays,
    required this.ease,
    required this.lapses,
    required this.dueAt,
  });

  factory SrsState.initial([DateTime? now]) => SrsState(
        reps: 0,
        intervalDays: 0,
        ease: 2.5,
        lapses: 0,
        dueAt: now ?? DateTime.now(),
      );
}

class SrsEngine {
  static const double _minEase = 1.3;

  static SrsState review(
    SrsState current,
    SrsRating rating, {
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    int reps = current.reps;
    int interval = current.intervalDays;
    double ease = current.ease;
    int lapses = current.lapses;
    late DateTime dueAt;

    switch (rating) {
      case SrsRating.again:
        // Forgot it: reset streak, show again in 1 minute
        reps = 0;
        interval = 0;
        lapses += 1;
        ease = (ease - 0.2).clamp(_minEase, 5.0);
        dueAt = timestamp.add(const Duration(minutes: 1));
        break;

      case SrsRating.good:
        reps += 1;
        if (reps == 1) {
          interval = 1;
        } else if (reps == 2) {
          interval = 6;
        } else {
          interval = (interval * ease).round();
        }
        dueAt = timestamp.add(Duration(days: interval));
        break;
    }

    return SrsState(
      reps: reps,
      intervalDays: interval,
      ease: ease,
      lapses: lapses,
      dueAt: dueAt,
    );
  }
}