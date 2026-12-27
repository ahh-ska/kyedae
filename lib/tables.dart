import 'package:drift/drift.dart';

/// Tracks downloaded language packs (de, nl, es, ru, fr, it, sv, ko, zh, ja).
class InstalledPacks extends Table {
  TextColumn get code => text()(); // e.g. 'ja'
  IntColumn get version => integer()();
  TextColumn get sha256 => text()();
  DateTimeColumn get installedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {code};
}

/// Static vocabulary data extracted from a language pack's JSON.
class VocabEntries extends Table {
  /// Composite ID: '${langCode}_$wordId' (e.g. 'ja_1')
  TextColumn get uid => text()();
  TextColumn get langCode => text()();
  IntColumn get wordId => integer()();
  IntColumn get tier => integer()(); // 1..5 (Ogden 850 tiers)
  IntColumn get lesson => integer()(); // 10-word lessons
  TextColumn get word => text()();
  TextColumn get meaning => text()();
  TextColumn get reading => text().nullable()();
  TextColumn get kana => text().nullable()(); // Japanese only
  TextColumn get example => text()();
  TextColumn get exampleReading => text().nullable()();
  TextColumn get exampleEn => text()();

  @override
  Set<Column> get primaryKey => {uid};
}

/// User SRS progress — separate table so pack updates never wipe history.
class CardProgress extends Table {
  /// Matches VocabEntries.uid (e.g. 'ja_1')
  TextColumn get vocabUid => text()();
  TextColumn get langCode => text()();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();
  RealColumn get ease => real().withDefault(const Constant(2.5))();
  DateTimeColumn get dueAt => dateTime()();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  IntColumn get lapses => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {vocabUid};
}