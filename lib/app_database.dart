import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'srs_engine.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Convenience bundle returned when fetching cards for a quiz session.
class QuizCard {
  final VocabEntry entry;
  final CardProgressData? progress;

  QuizCard({required this.entry, this.progress});
}

@DriftDatabase(tables: [InstalledPacks, VocabEntries, CardProgress])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // --- Pack Management Helpers ---

  /// Records or updates an installed language pack.
  Future<void> upsertPack({
    required String code,
    required int version,
    required String sha256,
  }) {
    return into(installedPacks).insertOnConflictUpdate(
      InstalledPacksCompanion.insert(
        code: code,
        version: version,
        sha256: sha256,
        installedAt: DateTime.now(),
      ),
    );
  }

  /// Bulk-inserts or updates all vocabulary entries for a pack.
  Future<void> insertPackWords(List<VocabEntriesCompanion> entries) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(vocabEntries, entries);
    });
  }

  /// Returns all currently installed language packs.
  Future<List<InstalledPack>> getInstalledPacks() {
    return select(installedPacks).get();
  }

  // --- Quiz & Lesson Helpers ---

  /// Fetches words for a specific language and lesson (ordered by wordId).
  Future<List<VocabEntry>> getLessonWords({
    required String langCode,
    required int tier,
    required int lesson,
  }) {
    return (select(vocabEntries)
          ..where((t) =>
              t.langCode.equals(langCode) &
              t.tier.equals(tier) &
              t.lesson.equals(lesson))
          ..orderBy([(t) => OrderingTerm.asc(t.wordId)]))
        .get();
  }

  /// Fetches all cards in a language that are due for review right now.
  Future<List<QuizCard>> getDueCards(String langCode, {DateTime? now}) async {
    final cutoff = now ?? DateTime.now();

    final query = select(cardProgress).join([
      innerJoin(
        vocabEntries,
        vocabEntries.uid.equalsExp(cardProgress.vocabUid),
      ),
    ])
      ..where(cardProgress.langCode.equals(langCode) &
          cardProgress.dueAt.isSmallerOrEqualValue(cutoff))
      ..orderBy([OrderingTerm.asc(cardProgress.dueAt)]);

    final rows = await query.get();
    return rows.map((row) {
      return QuizCard(
        entry: row.readTable(vocabEntries),
        progress: row.readTable(cardProgress),
      );
    }).toList();
  }

  /// Applies an SRS review ('again' or 'good') and persists the new schedule.
  Future<SrsState> saveReview({
    required VocabEntry entry,
    required SrsRating rating,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();

    // Load existing progress or start fresh if this is the first review.
    final existing = await (select(cardProgress)
          ..where((t) => t.vocabUid.equals(entry.uid)))
        .getSingleOrNull();

    final currentState = existing == null
        ? SrsState.initial(timestamp)
        : SrsState(
            reps: existing.reps,
            intervalDays: existing.intervalDays,
            ease: existing.ease,
            lapses: existing.lapses,
            dueAt: existing.dueAt,
          );

    final nextState = SrsEngine.review(currentState, rating, now: timestamp);

    await into(cardProgress).insertOnConflictUpdate(
      CardProgressCompanion.insert(
        vocabUid: entry.uid,
        langCode: entry.langCode,
        reps: Value(nextState.reps),
        intervalDays: Value(nextState.intervalDays),
        ease: Value(nextState.ease),
        dueAt: nextState.dueAt,
        lastReviewedAt: Value(timestamp),
        lapses: Value(nextState.lapses),
      ),
    );

    return nextState;
  }

  /// Clears review history for these words, so they count as unlearned.
  Future<void> resetProgress(List<VocabEntry> words) {
    final uids = [for (final w in words) w.uid];
    return (delete(cardProgress)..where((t) => t.vocabUid.isIn(uids))).go();
  }

  /// Marks every unlearned word as reviewed 'good'. Returns an undo action.
  Future<Future<void> Function()> markLearned(List<VocabEntry> words) {
    return transaction(() async {
      final uids = [for (final w in words) w.uid];
      final before = await (select(cardProgress)
            ..where((t) => t.vocabUid.isIn(uids)))
          .get();
      final learned = {
        for (final r in before)
          if (r.reps > 0) r.vocabUid
      };
      final changed = [
        for (final w in words)
          if (!learned.contains(w.uid)) w
      ];
      for (final w in changed) {
        await saveReview(entry: w, rating: SrsRating.good);
      }
      final ids = [for (final w in changed) w.uid];
      return () => transaction(() async {
            await (delete(cardProgress)..where((t) => t.vocabUid.isIn(ids)))
                .go();
            for (final r in before) {
              if (ids.contains(r.vocabUid)) {
                await into(cardProgress).insert(r);
              }
            }
          });
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'kyedae.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}