// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $InstalledPacksTable extends InstalledPacks
    with TableInfo<$InstalledPacksTable, InstalledPack> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstalledPacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [code, version, sha256, installedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installed_packs';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstalledPack> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  InstalledPack map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstalledPack(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $InstalledPacksTable createAlias(String alias) {
    return $InstalledPacksTable(attachedDatabase, alias);
  }
}

class InstalledPack extends DataClass implements Insertable<InstalledPack> {
  final String code;
  final int version;
  final String sha256;
  final DateTime installedAt;
  const InstalledPack({
    required this.code,
    required this.version,
    required this.sha256,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['version'] = Variable<int>(version);
    map['sha256'] = Variable<String>(sha256);
    map['installed_at'] = Variable<DateTime>(installedAt);
    return map;
  }

  InstalledPacksCompanion toCompanion(bool nullToAbsent) {
    return InstalledPacksCompanion(
      code: Value(code),
      version: Value(version),
      sha256: Value(sha256),
      installedAt: Value(installedAt),
    );
  }

  factory InstalledPack.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstalledPack(
      code: serializer.fromJson<String>(json['code']),
      version: serializer.fromJson<int>(json['version']),
      sha256: serializer.fromJson<String>(json['sha256']),
      installedAt: serializer.fromJson<DateTime>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'version': serializer.toJson<int>(version),
      'sha256': serializer.toJson<String>(sha256),
      'installedAt': serializer.toJson<DateTime>(installedAt),
    };
  }

  InstalledPack copyWith({
    String? code,
    int? version,
    String? sha256,
    DateTime? installedAt,
  }) => InstalledPack(
    code: code ?? this.code,
    version: version ?? this.version,
    sha256: sha256 ?? this.sha256,
    installedAt: installedAt ?? this.installedAt,
  );
  InstalledPack copyWithCompanion(InstalledPacksCompanion data) {
    return InstalledPack(
      code: data.code.present ? data.code.value : this.code,
      version: data.version.present ? data.version.value : this.version,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstalledPack(')
          ..write('code: $code, ')
          ..write('version: $version, ')
          ..write('sha256: $sha256, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, version, sha256, installedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstalledPack &&
          other.code == this.code &&
          other.version == this.version &&
          other.sha256 == this.sha256 &&
          other.installedAt == this.installedAt);
}

class InstalledPacksCompanion extends UpdateCompanion<InstalledPack> {
  final Value<String> code;
  final Value<int> version;
  final Value<String> sha256;
  final Value<DateTime> installedAt;
  final Value<int> rowid;
  const InstalledPacksCompanion({
    this.code = const Value.absent(),
    this.version = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstalledPacksCompanion.insert({
    required String code,
    required int version,
    required String sha256,
    required DateTime installedAt,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       version = Value(version),
       sha256 = Value(sha256),
       installedAt = Value(installedAt);
  static Insertable<InstalledPack> custom({
    Expression<String>? code,
    Expression<int>? version,
    Expression<String>? sha256,
    Expression<DateTime>? installedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (version != null) 'version': version,
      if (sha256 != null) 'sha256': sha256,
      if (installedAt != null) 'installed_at': installedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstalledPacksCompanion copyWith({
    Value<String>? code,
    Value<int>? version,
    Value<String>? sha256,
    Value<DateTime>? installedAt,
    Value<int>? rowid,
  }) {
    return InstalledPacksCompanion(
      code: code ?? this.code,
      version: version ?? this.version,
      sha256: sha256 ?? this.sha256,
      installedAt: installedAt ?? this.installedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstalledPacksCompanion(')
          ..write('code: $code, ')
          ..write('version: $version, ')
          ..write('sha256: $sha256, ')
          ..write('installedAt: $installedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VocabEntriesTable extends VocabEntries
    with TableInfo<$VocabEntriesTable, VocabEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VocabEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _langCodeMeta = const VerificationMeta(
    'langCode',
  );
  @override
  late final GeneratedColumn<String> langCode = GeneratedColumn<String>(
    'lang_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<int> tier = GeneratedColumn<int>(
    'tier',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonMeta = const VerificationMeta('lesson');
  @override
  late final GeneratedColumn<int> lesson = GeneratedColumn<int>(
    'lesson',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kanaMeta = const VerificationMeta('kana');
  @override
  late final GeneratedColumn<String> kana = GeneratedColumn<String>(
    'kana',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleMeta = const VerificationMeta(
    'example',
  );
  @override
  late final GeneratedColumn<String> example = GeneratedColumn<String>(
    'example',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleReadingMeta = const VerificationMeta(
    'exampleReading',
  );
  @override
  late final GeneratedColumn<String> exampleReading = GeneratedColumn<String>(
    'example_reading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleEnMeta = const VerificationMeta(
    'exampleEn',
  );
  @override
  late final GeneratedColumn<String> exampleEn = GeneratedColumn<String>(
    'example_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uid,
    langCode,
    wordId,
    tier,
    lesson,
    word,
    meaning,
    reading,
    kana,
    example,
    exampleReading,
    exampleEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vocab_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<VocabEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('lang_code')) {
      context.handle(
        _langCodeMeta,
        langCode.isAcceptableOrUnknown(data['lang_code']!, _langCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_langCodeMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('tier')) {
      context.handle(
        _tierMeta,
        tier.isAcceptableOrUnknown(data['tier']!, _tierMeta),
      );
    } else if (isInserting) {
      context.missing(_tierMeta);
    }
    if (data.containsKey('lesson')) {
      context.handle(
        _lessonMeta,
        lesson.isAcceptableOrUnknown(data['lesson']!, _lessonMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonMeta);
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('kana')) {
      context.handle(
        _kanaMeta,
        kana.isAcceptableOrUnknown(data['kana']!, _kanaMeta),
      );
    }
    if (data.containsKey('example')) {
      context.handle(
        _exampleMeta,
        example.isAcceptableOrUnknown(data['example']!, _exampleMeta),
      );
    } else if (isInserting) {
      context.missing(_exampleMeta);
    }
    if (data.containsKey('example_reading')) {
      context.handle(
        _exampleReadingMeta,
        exampleReading.isAcceptableOrUnknown(
          data['example_reading']!,
          _exampleReadingMeta,
        ),
      );
    }
    if (data.containsKey('example_en')) {
      context.handle(
        _exampleEnMeta,
        exampleEn.isAcceptableOrUnknown(data['example_en']!, _exampleEnMeta),
      );
    } else if (isInserting) {
      context.missing(_exampleEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  VocabEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VocabEntry(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      langCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang_code'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
      tier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tier'],
      )!,
      lesson: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      ),
      kana: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kana'],
      ),
      example: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example'],
      )!,
      exampleReading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_reading'],
      ),
      exampleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_en'],
      )!,
    );
  }

  @override
  $VocabEntriesTable createAlias(String alias) {
    return $VocabEntriesTable(attachedDatabase, alias);
  }
}

class VocabEntry extends DataClass implements Insertable<VocabEntry> {
  /// Composite ID: '${langCode}_$wordId' (e.g. 'ja_1')
  final String uid;
  final String langCode;
  final int wordId;
  final int tier;
  final int lesson;
  final String word;
  final String meaning;
  final String? reading;
  final String? kana;
  final String example;
  final String? exampleReading;
  final String exampleEn;
  const VocabEntry({
    required this.uid,
    required this.langCode,
    required this.wordId,
    required this.tier,
    required this.lesson,
    required this.word,
    required this.meaning,
    this.reading,
    this.kana,
    required this.example,
    this.exampleReading,
    required this.exampleEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['lang_code'] = Variable<String>(langCode);
    map['word_id'] = Variable<int>(wordId);
    map['tier'] = Variable<int>(tier);
    map['lesson'] = Variable<int>(lesson);
    map['word'] = Variable<String>(word);
    map['meaning'] = Variable<String>(meaning);
    if (!nullToAbsent || reading != null) {
      map['reading'] = Variable<String>(reading);
    }
    if (!nullToAbsent || kana != null) {
      map['kana'] = Variable<String>(kana);
    }
    map['example'] = Variable<String>(example);
    if (!nullToAbsent || exampleReading != null) {
      map['example_reading'] = Variable<String>(exampleReading);
    }
    map['example_en'] = Variable<String>(exampleEn);
    return map;
  }

  VocabEntriesCompanion toCompanion(bool nullToAbsent) {
    return VocabEntriesCompanion(
      uid: Value(uid),
      langCode: Value(langCode),
      wordId: Value(wordId),
      tier: Value(tier),
      lesson: Value(lesson),
      word: Value(word),
      meaning: Value(meaning),
      reading: reading == null && nullToAbsent
          ? const Value.absent()
          : Value(reading),
      kana: kana == null && nullToAbsent ? const Value.absent() : Value(kana),
      example: Value(example),
      exampleReading: exampleReading == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleReading),
      exampleEn: Value(exampleEn),
    );
  }

  factory VocabEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VocabEntry(
      uid: serializer.fromJson<String>(json['uid']),
      langCode: serializer.fromJson<String>(json['langCode']),
      wordId: serializer.fromJson<int>(json['wordId']),
      tier: serializer.fromJson<int>(json['tier']),
      lesson: serializer.fromJson<int>(json['lesson']),
      word: serializer.fromJson<String>(json['word']),
      meaning: serializer.fromJson<String>(json['meaning']),
      reading: serializer.fromJson<String?>(json['reading']),
      kana: serializer.fromJson<String?>(json['kana']),
      example: serializer.fromJson<String>(json['example']),
      exampleReading: serializer.fromJson<String?>(json['exampleReading']),
      exampleEn: serializer.fromJson<String>(json['exampleEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'langCode': serializer.toJson<String>(langCode),
      'wordId': serializer.toJson<int>(wordId),
      'tier': serializer.toJson<int>(tier),
      'lesson': serializer.toJson<int>(lesson),
      'word': serializer.toJson<String>(word),
      'meaning': serializer.toJson<String>(meaning),
      'reading': serializer.toJson<String?>(reading),
      'kana': serializer.toJson<String?>(kana),
      'example': serializer.toJson<String>(example),
      'exampleReading': serializer.toJson<String?>(exampleReading),
      'exampleEn': serializer.toJson<String>(exampleEn),
    };
  }

  VocabEntry copyWith({
    String? uid,
    String? langCode,
    int? wordId,
    int? tier,
    int? lesson,
    String? word,
    String? meaning,
    Value<String?> reading = const Value.absent(),
    Value<String?> kana = const Value.absent(),
    String? example,
    Value<String?> exampleReading = const Value.absent(),
    String? exampleEn,
  }) => VocabEntry(
    uid: uid ?? this.uid,
    langCode: langCode ?? this.langCode,
    wordId: wordId ?? this.wordId,
    tier: tier ?? this.tier,
    lesson: lesson ?? this.lesson,
    word: word ?? this.word,
    meaning: meaning ?? this.meaning,
    reading: reading.present ? reading.value : this.reading,
    kana: kana.present ? kana.value : this.kana,
    example: example ?? this.example,
    exampleReading: exampleReading.present
        ? exampleReading.value
        : this.exampleReading,
    exampleEn: exampleEn ?? this.exampleEn,
  );
  VocabEntry copyWithCompanion(VocabEntriesCompanion data) {
    return VocabEntry(
      uid: data.uid.present ? data.uid.value : this.uid,
      langCode: data.langCode.present ? data.langCode.value : this.langCode,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      tier: data.tier.present ? data.tier.value : this.tier,
      lesson: data.lesson.present ? data.lesson.value : this.lesson,
      word: data.word.present ? data.word.value : this.word,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      reading: data.reading.present ? data.reading.value : this.reading,
      kana: data.kana.present ? data.kana.value : this.kana,
      example: data.example.present ? data.example.value : this.example,
      exampleReading: data.exampleReading.present
          ? data.exampleReading.value
          : this.exampleReading,
      exampleEn: data.exampleEn.present ? data.exampleEn.value : this.exampleEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VocabEntry(')
          ..write('uid: $uid, ')
          ..write('langCode: $langCode, ')
          ..write('wordId: $wordId, ')
          ..write('tier: $tier, ')
          ..write('lesson: $lesson, ')
          ..write('word: $word, ')
          ..write('meaning: $meaning, ')
          ..write('reading: $reading, ')
          ..write('kana: $kana, ')
          ..write('example: $example, ')
          ..write('exampleReading: $exampleReading, ')
          ..write('exampleEn: $exampleEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uid,
    langCode,
    wordId,
    tier,
    lesson,
    word,
    meaning,
    reading,
    kana,
    example,
    exampleReading,
    exampleEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VocabEntry &&
          other.uid == this.uid &&
          other.langCode == this.langCode &&
          other.wordId == this.wordId &&
          other.tier == this.tier &&
          other.lesson == this.lesson &&
          other.word == this.word &&
          other.meaning == this.meaning &&
          other.reading == this.reading &&
          other.kana == this.kana &&
          other.example == this.example &&
          other.exampleReading == this.exampleReading &&
          other.exampleEn == this.exampleEn);
}

class VocabEntriesCompanion extends UpdateCompanion<VocabEntry> {
  final Value<String> uid;
  final Value<String> langCode;
  final Value<int> wordId;
  final Value<int> tier;
  final Value<int> lesson;
  final Value<String> word;
  final Value<String> meaning;
  final Value<String?> reading;
  final Value<String?> kana;
  final Value<String> example;
  final Value<String?> exampleReading;
  final Value<String> exampleEn;
  final Value<int> rowid;
  const VocabEntriesCompanion({
    this.uid = const Value.absent(),
    this.langCode = const Value.absent(),
    this.wordId = const Value.absent(),
    this.tier = const Value.absent(),
    this.lesson = const Value.absent(),
    this.word = const Value.absent(),
    this.meaning = const Value.absent(),
    this.reading = const Value.absent(),
    this.kana = const Value.absent(),
    this.example = const Value.absent(),
    this.exampleReading = const Value.absent(),
    this.exampleEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VocabEntriesCompanion.insert({
    required String uid,
    required String langCode,
    required int wordId,
    required int tier,
    required int lesson,
    required String word,
    required String meaning,
    this.reading = const Value.absent(),
    this.kana = const Value.absent(),
    required String example,
    this.exampleReading = const Value.absent(),
    required String exampleEn,
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       langCode = Value(langCode),
       wordId = Value(wordId),
       tier = Value(tier),
       lesson = Value(lesson),
       word = Value(word),
       meaning = Value(meaning),
       example = Value(example),
       exampleEn = Value(exampleEn);
  static Insertable<VocabEntry> custom({
    Expression<String>? uid,
    Expression<String>? langCode,
    Expression<int>? wordId,
    Expression<int>? tier,
    Expression<int>? lesson,
    Expression<String>? word,
    Expression<String>? meaning,
    Expression<String>? reading,
    Expression<String>? kana,
    Expression<String>? example,
    Expression<String>? exampleReading,
    Expression<String>? exampleEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (langCode != null) 'lang_code': langCode,
      if (wordId != null) 'word_id': wordId,
      if (tier != null) 'tier': tier,
      if (lesson != null) 'lesson': lesson,
      if (word != null) 'word': word,
      if (meaning != null) 'meaning': meaning,
      if (reading != null) 'reading': reading,
      if (kana != null) 'kana': kana,
      if (example != null) 'example': example,
      if (exampleReading != null) 'example_reading': exampleReading,
      if (exampleEn != null) 'example_en': exampleEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VocabEntriesCompanion copyWith({
    Value<String>? uid,
    Value<String>? langCode,
    Value<int>? wordId,
    Value<int>? tier,
    Value<int>? lesson,
    Value<String>? word,
    Value<String>? meaning,
    Value<String?>? reading,
    Value<String?>? kana,
    Value<String>? example,
    Value<String?>? exampleReading,
    Value<String>? exampleEn,
    Value<int>? rowid,
  }) {
    return VocabEntriesCompanion(
      uid: uid ?? this.uid,
      langCode: langCode ?? this.langCode,
      wordId: wordId ?? this.wordId,
      tier: tier ?? this.tier,
      lesson: lesson ?? this.lesson,
      word: word ?? this.word,
      meaning: meaning ?? this.meaning,
      reading: reading ?? this.reading,
      kana: kana ?? this.kana,
      example: example ?? this.example,
      exampleReading: exampleReading ?? this.exampleReading,
      exampleEn: exampleEn ?? this.exampleEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (langCode.present) {
      map['lang_code'] = Variable<String>(langCode.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (tier.present) {
      map['tier'] = Variable<int>(tier.value);
    }
    if (lesson.present) {
      map['lesson'] = Variable<int>(lesson.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (kana.present) {
      map['kana'] = Variable<String>(kana.value);
    }
    if (example.present) {
      map['example'] = Variable<String>(example.value);
    }
    if (exampleReading.present) {
      map['example_reading'] = Variable<String>(exampleReading.value);
    }
    if (exampleEn.present) {
      map['example_en'] = Variable<String>(exampleEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VocabEntriesCompanion(')
          ..write('uid: $uid, ')
          ..write('langCode: $langCode, ')
          ..write('wordId: $wordId, ')
          ..write('tier: $tier, ')
          ..write('lesson: $lesson, ')
          ..write('word: $word, ')
          ..write('meaning: $meaning, ')
          ..write('reading: $reading, ')
          ..write('kana: $kana, ')
          ..write('example: $example, ')
          ..write('exampleReading: $exampleReading, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardProgressTable extends CardProgress
    with TableInfo<$CardProgressTable, CardProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _vocabUidMeta = const VerificationMeta(
    'vocabUid',
  );
  @override
  late final GeneratedColumn<String> vocabUid = GeneratedColumn<String>(
    'vocab_uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _langCodeMeta = const VerificationMeta(
    'langCode',
  );
  @override
  late final GeneratedColumn<String> langCode = GeneratedColumn<String>(
    'lang_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _easeMeta = const VerificationMeta('ease');
  @override
  late final GeneratedColumn<double> ease = GeneratedColumn<double>(
    'ease',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    vocabUid,
    langCode,
    reps,
    intervalDays,
    ease,
    dueAt,
    lastReviewedAt,
    lapses,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('vocab_uid')) {
      context.handle(
        _vocabUidMeta,
        vocabUid.isAcceptableOrUnknown(data['vocab_uid']!, _vocabUidMeta),
      );
    } else if (isInserting) {
      context.missing(_vocabUidMeta);
    }
    if (data.containsKey('lang_code')) {
      context.handle(
        _langCodeMeta,
        langCode.isAcceptableOrUnknown(data['lang_code']!, _langCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_langCodeMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('ease')) {
      context.handle(
        _easeMeta,
        ease.isAcceptableOrUnknown(data['ease']!, _easeMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {vocabUid};
  @override
  CardProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardProgressData(
      vocabUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vocab_uid'],
      )!,
      langCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang_code'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      )!,
      ease: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ease'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
    );
  }

  @override
  $CardProgressTable createAlias(String alias) {
    return $CardProgressTable(attachedDatabase, alias);
  }
}

class CardProgressData extends DataClass
    implements Insertable<CardProgressData> {
  /// Matches VocabEntries.uid (e.g. 'ja_1')
  final String vocabUid;
  final String langCode;
  final int reps;
  final int intervalDays;
  final double ease;
  final DateTime dueAt;
  final DateTime? lastReviewedAt;
  final int lapses;
  const CardProgressData({
    required this.vocabUid,
    required this.langCode,
    required this.reps,
    required this.intervalDays,
    required this.ease,
    required this.dueAt,
    this.lastReviewedAt,
    required this.lapses,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vocab_uid'] = Variable<String>(vocabUid);
    map['lang_code'] = Variable<String>(langCode);
    map['reps'] = Variable<int>(reps);
    map['interval_days'] = Variable<int>(intervalDays);
    map['ease'] = Variable<double>(ease);
    map['due_at'] = Variable<DateTime>(dueAt);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    map['lapses'] = Variable<int>(lapses);
    return map;
  }

  CardProgressCompanion toCompanion(bool nullToAbsent) {
    return CardProgressCompanion(
      vocabUid: Value(vocabUid),
      langCode: Value(langCode),
      reps: Value(reps),
      intervalDays: Value(intervalDays),
      ease: Value(ease),
      dueAt: Value(dueAt),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      lapses: Value(lapses),
    );
  }

  factory CardProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardProgressData(
      vocabUid: serializer.fromJson<String>(json['vocabUid']),
      langCode: serializer.fromJson<String>(json['langCode']),
      reps: serializer.fromJson<int>(json['reps']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      ease: serializer.fromJson<double>(json['ease']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      lapses: serializer.fromJson<int>(json['lapses']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'vocabUid': serializer.toJson<String>(vocabUid),
      'langCode': serializer.toJson<String>(langCode),
      'reps': serializer.toJson<int>(reps),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'ease': serializer.toJson<double>(ease),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'lapses': serializer.toJson<int>(lapses),
    };
  }

  CardProgressData copyWith({
    String? vocabUid,
    String? langCode,
    int? reps,
    int? intervalDays,
    double? ease,
    DateTime? dueAt,
    Value<DateTime?> lastReviewedAt = const Value.absent(),
    int? lapses,
  }) => CardProgressData(
    vocabUid: vocabUid ?? this.vocabUid,
    langCode: langCode ?? this.langCode,
    reps: reps ?? this.reps,
    intervalDays: intervalDays ?? this.intervalDays,
    ease: ease ?? this.ease,
    dueAt: dueAt ?? this.dueAt,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    lapses: lapses ?? this.lapses,
  );
  CardProgressData copyWithCompanion(CardProgressCompanion data) {
    return CardProgressData(
      vocabUid: data.vocabUid.present ? data.vocabUid.value : this.vocabUid,
      langCode: data.langCode.present ? data.langCode.value : this.langCode,
      reps: data.reps.present ? data.reps.value : this.reps,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      ease: data.ease.present ? data.ease.value : this.ease,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardProgressData(')
          ..write('vocabUid: $vocabUid, ')
          ..write('langCode: $langCode, ')
          ..write('reps: $reps, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('ease: $ease, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('lapses: $lapses')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vocabUid,
    langCode,
    reps,
    intervalDays,
    ease,
    dueAt,
    lastReviewedAt,
    lapses,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardProgressData &&
          other.vocabUid == this.vocabUid &&
          other.langCode == this.langCode &&
          other.reps == this.reps &&
          other.intervalDays == this.intervalDays &&
          other.ease == this.ease &&
          other.dueAt == this.dueAt &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.lapses == this.lapses);
}

class CardProgressCompanion extends UpdateCompanion<CardProgressData> {
  final Value<String> vocabUid;
  final Value<String> langCode;
  final Value<int> reps;
  final Value<int> intervalDays;
  final Value<double> ease;
  final Value<DateTime> dueAt;
  final Value<DateTime?> lastReviewedAt;
  final Value<int> lapses;
  final Value<int> rowid;
  const CardProgressCompanion({
    this.vocabUid = const Value.absent(),
    this.langCode = const Value.absent(),
    this.reps = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.ease = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.lapses = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardProgressCompanion.insert({
    required String vocabUid,
    required String langCode,
    this.reps = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.ease = const Value.absent(),
    required DateTime dueAt,
    this.lastReviewedAt = const Value.absent(),
    this.lapses = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vocabUid = Value(vocabUid),
       langCode = Value(langCode),
       dueAt = Value(dueAt);
  static Insertable<CardProgressData> custom({
    Expression<String>? vocabUid,
    Expression<String>? langCode,
    Expression<int>? reps,
    Expression<int>? intervalDays,
    Expression<double>? ease,
    Expression<DateTime>? dueAt,
    Expression<DateTime>? lastReviewedAt,
    Expression<int>? lapses,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (vocabUid != null) 'vocab_uid': vocabUid,
      if (langCode != null) 'lang_code': langCode,
      if (reps != null) 'reps': reps,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (ease != null) 'ease': ease,
      if (dueAt != null) 'due_at': dueAt,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (lapses != null) 'lapses': lapses,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardProgressCompanion copyWith({
    Value<String>? vocabUid,
    Value<String>? langCode,
    Value<int>? reps,
    Value<int>? intervalDays,
    Value<double>? ease,
    Value<DateTime>? dueAt,
    Value<DateTime?>? lastReviewedAt,
    Value<int>? lapses,
    Value<int>? rowid,
  }) {
    return CardProgressCompanion(
      vocabUid: vocabUid ?? this.vocabUid,
      langCode: langCode ?? this.langCode,
      reps: reps ?? this.reps,
      intervalDays: intervalDays ?? this.intervalDays,
      ease: ease ?? this.ease,
      dueAt: dueAt ?? this.dueAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      lapses: lapses ?? this.lapses,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (vocabUid.present) {
      map['vocab_uid'] = Variable<String>(vocabUid.value);
    }
    if (langCode.present) {
      map['lang_code'] = Variable<String>(langCode.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (ease.present) {
      map['ease'] = Variable<double>(ease.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardProgressCompanion(')
          ..write('vocabUid: $vocabUid, ')
          ..write('langCode: $langCode, ')
          ..write('reps: $reps, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('ease: $ease, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('lapses: $lapses, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $InstalledPacksTable installedPacks = $InstalledPacksTable(this);
  late final $VocabEntriesTable vocabEntries = $VocabEntriesTable(this);
  late final $CardProgressTable cardProgress = $CardProgressTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    installedPacks,
    vocabEntries,
    cardProgress,
  ];
}

typedef $$InstalledPacksTableCreateCompanionBuilder =
    InstalledPacksCompanion Function({
      required String code,
      required int version,
      required String sha256,
      required DateTime installedAt,
      Value<int> rowid,
    });
typedef $$InstalledPacksTableUpdateCompanionBuilder =
    InstalledPacksCompanion Function({
      Value<String> code,
      Value<int> version,
      Value<String> sha256,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });

class $$InstalledPacksTableFilterComposer
    extends Composer<_$AppDatabase, $InstalledPacksTable> {
  $$InstalledPacksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstalledPacksTableOrderingComposer
    extends Composer<_$AppDatabase, $InstalledPacksTable> {
  $$InstalledPacksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstalledPacksTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstalledPacksTable> {
  $$InstalledPacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );
}

class $$InstalledPacksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstalledPacksTable,
          InstalledPack,
          $$InstalledPacksTableFilterComposer,
          $$InstalledPacksTableOrderingComposer,
          $$InstalledPacksTableAnnotationComposer,
          $$InstalledPacksTableCreateCompanionBuilder,
          $$InstalledPacksTableUpdateCompanionBuilder,
          (
            InstalledPack,
            BaseReferences<_$AppDatabase, $InstalledPacksTable, InstalledPack>,
          ),
          InstalledPack,
          PrefetchHooks Function()
        > {
  $$InstalledPacksTableTableManager(
    _$AppDatabase db,
    $InstalledPacksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstalledPacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstalledPacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstalledPacksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledPacksCompanion(
                code: code,
                version: version,
                sha256: sha256,
                installedAt: installedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required int version,
                required String sha256,
                required DateTime installedAt,
                Value<int> rowid = const Value.absent(),
              }) => InstalledPacksCompanion.insert(
                code: code,
                version: version,
                sha256: sha256,
                installedAt: installedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstalledPacksTable, InstalledPack>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $InstalledPacksTable,
                    InstalledPack
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstalledPacksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstalledPacksTable,
      InstalledPack,
      $$InstalledPacksTableFilterComposer,
      $$InstalledPacksTableOrderingComposer,
      $$InstalledPacksTableAnnotationComposer,
      $$InstalledPacksTableCreateCompanionBuilder,
      $$InstalledPacksTableUpdateCompanionBuilder,
      (
        InstalledPack,
        BaseReferences<_$AppDatabase, $InstalledPacksTable, InstalledPack>,
      ),
      InstalledPack,
      PrefetchHooks Function()
    >;
typedef $$VocabEntriesTableCreateCompanionBuilder =
    VocabEntriesCompanion Function({
      required String uid,
      required String langCode,
      required int wordId,
      required int tier,
      required int lesson,
      required String word,
      required String meaning,
      Value<String?> reading,
      Value<String?> kana,
      required String example,
      Value<String?> exampleReading,
      required String exampleEn,
      Value<int> rowid,
    });
typedef $$VocabEntriesTableUpdateCompanionBuilder =
    VocabEntriesCompanion Function({
      Value<String> uid,
      Value<String> langCode,
      Value<int> wordId,
      Value<int> tier,
      Value<int> lesson,
      Value<String> word,
      Value<String> meaning,
      Value<String?> reading,
      Value<String?> kana,
      Value<String> example,
      Value<String?> exampleReading,
      Value<String> exampleEn,
      Value<int> rowid,
    });

class $$VocabEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $VocabEntriesTable> {
  $$VocabEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get langCode => $composableBuilder(
    column: $table.langCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lesson => $composableBuilder(
    column: $table.lesson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kana => $composableBuilder(
    column: $table.kana,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleReading => $composableBuilder(
    column: $table.exampleReading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VocabEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $VocabEntriesTable> {
  $$VocabEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get langCode => $composableBuilder(
    column: $table.langCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lesson => $composableBuilder(
    column: $table.lesson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kana => $composableBuilder(
    column: $table.kana,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleReading => $composableBuilder(
    column: $table.exampleReading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VocabEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VocabEntriesTable> {
  $$VocabEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get langCode =>
      $composableBuilder(column: $table.langCode, builder: (column) => column);

  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<int> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<int> get lesson =>
      $composableBuilder(column: $table.lesson, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get kana =>
      $composableBuilder(column: $table.kana, builder: (column) => column);

  GeneratedColumn<String> get example =>
      $composableBuilder(column: $table.example, builder: (column) => column);

  GeneratedColumn<String> get exampleReading => $composableBuilder(
    column: $table.exampleReading,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleEn =>
      $composableBuilder(column: $table.exampleEn, builder: (column) => column);
}

class $$VocabEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VocabEntriesTable,
          VocabEntry,
          $$VocabEntriesTableFilterComposer,
          $$VocabEntriesTableOrderingComposer,
          $$VocabEntriesTableAnnotationComposer,
          $$VocabEntriesTableCreateCompanionBuilder,
          $$VocabEntriesTableUpdateCompanionBuilder,
          (
            VocabEntry,
            BaseReferences<_$AppDatabase, $VocabEntriesTable, VocabEntry>,
          ),
          VocabEntry,
          PrefetchHooks Function()
        > {
  $$VocabEntriesTableTableManager(_$AppDatabase db, $VocabEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VocabEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VocabEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VocabEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uid = const Value.absent(),
                Value<String> langCode = const Value.absent(),
                Value<int> wordId = const Value.absent(),
                Value<int> tier = const Value.absent(),
                Value<int> lesson = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<String?> reading = const Value.absent(),
                Value<String?> kana = const Value.absent(),
                Value<String> example = const Value.absent(),
                Value<String?> exampleReading = const Value.absent(),
                Value<String> exampleEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VocabEntriesCompanion(
                uid: uid,
                langCode: langCode,
                wordId: wordId,
                tier: tier,
                lesson: lesson,
                word: word,
                meaning: meaning,
                reading: reading,
                kana: kana,
                example: example,
                exampleReading: exampleReading,
                exampleEn: exampleEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uid,
                required String langCode,
                required int wordId,
                required int tier,
                required int lesson,
                required String word,
                required String meaning,
                Value<String?> reading = const Value.absent(),
                Value<String?> kana = const Value.absent(),
                required String example,
                Value<String?> exampleReading = const Value.absent(),
                required String exampleEn,
                Value<int> rowid = const Value.absent(),
              }) => VocabEntriesCompanion.insert(
                uid: uid,
                langCode: langCode,
                wordId: wordId,
                tier: tier,
                lesson: lesson,
                word: word,
                meaning: meaning,
                reading: reading,
                kana: kana,
                example: example,
                exampleReading: exampleReading,
                exampleEn: exampleEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VocabEntriesTable, VocabEntry>(table),
                  BaseReferences<_$AppDatabase, $VocabEntriesTable, VocabEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VocabEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VocabEntriesTable,
      VocabEntry,
      $$VocabEntriesTableFilterComposer,
      $$VocabEntriesTableOrderingComposer,
      $$VocabEntriesTableAnnotationComposer,
      $$VocabEntriesTableCreateCompanionBuilder,
      $$VocabEntriesTableUpdateCompanionBuilder,
      (
        VocabEntry,
        BaseReferences<_$AppDatabase, $VocabEntriesTable, VocabEntry>,
      ),
      VocabEntry,
      PrefetchHooks Function()
    >;
typedef $$CardProgressTableCreateCompanionBuilder =
    CardProgressCompanion Function({
      required String vocabUid,
      required String langCode,
      Value<int> reps,
      Value<int> intervalDays,
      Value<double> ease,
      required DateTime dueAt,
      Value<DateTime?> lastReviewedAt,
      Value<int> lapses,
      Value<int> rowid,
    });
typedef $$CardProgressTableUpdateCompanionBuilder =
    CardProgressCompanion Function({
      Value<String> vocabUid,
      Value<String> langCode,
      Value<int> reps,
      Value<int> intervalDays,
      Value<double> ease,
      Value<DateTime> dueAt,
      Value<DateTime?> lastReviewedAt,
      Value<int> lapses,
      Value<int> rowid,
    });

class $$CardProgressTableFilterComposer
    extends Composer<_$AppDatabase, $CardProgressTable> {
  $$CardProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get vocabUid => $composableBuilder(
    column: $table.vocabUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get langCode => $composableBuilder(
    column: $table.langCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ease => $composableBuilder(
    column: $table.ease,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $CardProgressTable> {
  $$CardProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get vocabUid => $composableBuilder(
    column: $table.vocabUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get langCode => $composableBuilder(
    column: $table.langCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ease => $composableBuilder(
    column: $table.ease,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardProgressTable> {
  $$CardProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get vocabUid =>
      $composableBuilder(column: $table.vocabUid, builder: (column) => column);

  GeneratedColumn<String> get langCode =>
      $composableBuilder(column: $table.langCode, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ease =>
      $composableBuilder(column: $table.ease, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);
}

class $$CardProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardProgressTable,
          CardProgressData,
          $$CardProgressTableFilterComposer,
          $$CardProgressTableOrderingComposer,
          $$CardProgressTableAnnotationComposer,
          $$CardProgressTableCreateCompanionBuilder,
          $$CardProgressTableUpdateCompanionBuilder,
          (
            CardProgressData,
            BaseReferences<_$AppDatabase, $CardProgressTable, CardProgressData>,
          ),
          CardProgressData,
          PrefetchHooks Function()
        > {
  $$CardProgressTableTableManager(_$AppDatabase db, $CardProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> vocabUid = const Value.absent(),
                Value<String> langCode = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<double> ease = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardProgressCompanion(
                vocabUid: vocabUid,
                langCode: langCode,
                reps: reps,
                intervalDays: intervalDays,
                ease: ease,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                lapses: lapses,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String vocabUid,
                required String langCode,
                Value<int> reps = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<double> ease = const Value.absent(),
                required DateTime dueAt,
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardProgressCompanion.insert(
                vocabUid: vocabUid,
                langCode: langCode,
                reps: reps,
                intervalDays: intervalDays,
                ease: ease,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                lapses: lapses,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardProgressTable, CardProgressData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CardProgressTable,
                    CardProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardProgressTable,
      CardProgressData,
      $$CardProgressTableFilterComposer,
      $$CardProgressTableOrderingComposer,
      $$CardProgressTableAnnotationComposer,
      $$CardProgressTableCreateCompanionBuilder,
      $$CardProgressTableUpdateCompanionBuilder,
      (
        CardProgressData,
        BaseReferences<_$AppDatabase, $CardProgressTable, CardProgressData>,
      ),
      CardProgressData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$InstalledPacksTableTableManager get installedPacks =>
      $$InstalledPacksTableTableManager(_db, _db.installedPacks);
  $$VocabEntriesTableTableManager get vocabEntries =>
      $$VocabEntriesTableTableManager(_db, _db.vocabEntries);
  $$CardProgressTableTableManager get cardProgress =>
      $$CardProgressTableTableManager(_db, _db.cardProgress);
}
