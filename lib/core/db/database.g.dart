// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ItemStatsTable extends ItemStats
    with TableInfo<$ItemStatsTable, ItemStatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemKeyMeta = const VerificationMeta(
    'itemKey',
  );
  @override
  late final GeneratedColumn<String> itemKey = GeneratedColumn<String>(
    'item_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _masteryMeta = const VerificationMeta(
    'mastery',
  );
  @override
  late final GeneratedColumn<int> mastery = GeneratedColumn<int>(
    'mastery',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<int> correct = GeneratedColumn<int>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wrongMeta = const VerificationMeta('wrong');
  @override
  late final GeneratedColumn<int> wrong = GeneratedColumn<int>(
    'wrong',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSeenMeta = const VerificationMeta(
    'lastSeen',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeen = GeneratedColumn<DateTime>(
    'last_seen',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemKey,
    mastery,
    correct,
    wrong,
    lastSeen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemStatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_key')) {
      context.handle(
        _itemKeyMeta,
        itemKey.isAcceptableOrUnknown(data['item_key']!, _itemKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_itemKeyMeta);
    }
    if (data.containsKey('mastery')) {
      context.handle(
        _masteryMeta,
        mastery.isAcceptableOrUnknown(data['mastery']!, _masteryMeta),
      );
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    }
    if (data.containsKey('wrong')) {
      context.handle(
        _wrongMeta,
        wrong.isAcceptableOrUnknown(data['wrong']!, _wrongMeta),
      );
    }
    if (data.containsKey('last_seen')) {
      context.handle(
        _lastSeenMeta,
        lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemKey};
  @override
  ItemStatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemStatRow(
      itemKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_key'],
      )!,
      mastery: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mastery'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct'],
      )!,
      wrong: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong'],
      )!,
      lastSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen'],
      ),
    );
  }

  @override
  $ItemStatsTable createAlias(String alias) {
    return $ItemStatsTable(attachedDatabase, alias);
  }
}

class ItemStatRow extends DataClass implements Insertable<ItemStatRow> {
  final String itemKey;
  final int mastery;
  final int correct;
  final int wrong;
  final DateTime? lastSeen;
  const ItemStatRow({
    required this.itemKey,
    required this.mastery,
    required this.correct,
    required this.wrong,
    this.lastSeen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_key'] = Variable<String>(itemKey);
    map['mastery'] = Variable<int>(mastery);
    map['correct'] = Variable<int>(correct);
    map['wrong'] = Variable<int>(wrong);
    if (!nullToAbsent || lastSeen != null) {
      map['last_seen'] = Variable<DateTime>(lastSeen);
    }
    return map;
  }

  ItemStatsCompanion toCompanion(bool nullToAbsent) {
    return ItemStatsCompanion(
      itemKey: Value(itemKey),
      mastery: Value(mastery),
      correct: Value(correct),
      wrong: Value(wrong),
      lastSeen: lastSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeen),
    );
  }

  factory ItemStatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemStatRow(
      itemKey: serializer.fromJson<String>(json['itemKey']),
      mastery: serializer.fromJson<int>(json['mastery']),
      correct: serializer.fromJson<int>(json['correct']),
      wrong: serializer.fromJson<int>(json['wrong']),
      lastSeen: serializer.fromJson<DateTime?>(json['lastSeen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemKey': serializer.toJson<String>(itemKey),
      'mastery': serializer.toJson<int>(mastery),
      'correct': serializer.toJson<int>(correct),
      'wrong': serializer.toJson<int>(wrong),
      'lastSeen': serializer.toJson<DateTime?>(lastSeen),
    };
  }

  ItemStatRow copyWith({
    String? itemKey,
    int? mastery,
    int? correct,
    int? wrong,
    Value<DateTime?> lastSeen = const Value.absent(),
  }) => ItemStatRow(
    itemKey: itemKey ?? this.itemKey,
    mastery: mastery ?? this.mastery,
    correct: correct ?? this.correct,
    wrong: wrong ?? this.wrong,
    lastSeen: lastSeen.present ? lastSeen.value : this.lastSeen,
  );
  ItemStatRow copyWithCompanion(ItemStatsCompanion data) {
    return ItemStatRow(
      itemKey: data.itemKey.present ? data.itemKey.value : this.itemKey,
      mastery: data.mastery.present ? data.mastery.value : this.mastery,
      correct: data.correct.present ? data.correct.value : this.correct,
      wrong: data.wrong.present ? data.wrong.value : this.wrong,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemStatRow(')
          ..write('itemKey: $itemKey, ')
          ..write('mastery: $mastery, ')
          ..write('correct: $correct, ')
          ..write('wrong: $wrong, ')
          ..write('lastSeen: $lastSeen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemKey, mastery, correct, wrong, lastSeen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemStatRow &&
          other.itemKey == this.itemKey &&
          other.mastery == this.mastery &&
          other.correct == this.correct &&
          other.wrong == this.wrong &&
          other.lastSeen == this.lastSeen);
}

class ItemStatsCompanion extends UpdateCompanion<ItemStatRow> {
  final Value<String> itemKey;
  final Value<int> mastery;
  final Value<int> correct;
  final Value<int> wrong;
  final Value<DateTime?> lastSeen;
  final Value<int> rowid;
  const ItemStatsCompanion({
    this.itemKey = const Value.absent(),
    this.mastery = const Value.absent(),
    this.correct = const Value.absent(),
    this.wrong = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemStatsCompanion.insert({
    required String itemKey,
    this.mastery = const Value.absent(),
    this.correct = const Value.absent(),
    this.wrong = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : itemKey = Value(itemKey);
  static Insertable<ItemStatRow> custom({
    Expression<String>? itemKey,
    Expression<int>? mastery,
    Expression<int>? correct,
    Expression<int>? wrong,
    Expression<DateTime>? lastSeen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemKey != null) 'item_key': itemKey,
      if (mastery != null) 'mastery': mastery,
      if (correct != null) 'correct': correct,
      if (wrong != null) 'wrong': wrong,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemStatsCompanion copyWith({
    Value<String>? itemKey,
    Value<int>? mastery,
    Value<int>? correct,
    Value<int>? wrong,
    Value<DateTime?>? lastSeen,
    Value<int>? rowid,
  }) {
    return ItemStatsCompanion(
      itemKey: itemKey ?? this.itemKey,
      mastery: mastery ?? this.mastery,
      correct: correct ?? this.correct,
      wrong: wrong ?? this.wrong,
      lastSeen: lastSeen ?? this.lastSeen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemKey.present) {
      map['item_key'] = Variable<String>(itemKey.value);
    }
    if (mastery.present) {
      map['mastery'] = Variable<int>(mastery.value);
    }
    if (correct.present) {
      map['correct'] = Variable<int>(correct.value);
    }
    if (wrong.present) {
      map['wrong'] = Variable<int>(wrong.value);
    }
    if (lastSeen.present) {
      map['last_seen'] = Variable<DateTime>(lastSeen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemStatsCompanion(')
          ..write('itemKey: $itemKey, ')
          ..write('mastery: $mastery, ')
          ..write('correct: $correct, ')
          ..write('wrong: $wrong, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameMeta = const VerificationMeta('game');
  @override
  late final GeneratedColumn<String> game = GeneratedColumn<String>(
    'game',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<int> correct = GeneratedColumn<int>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    game,
    startedAt,
    durationSec,
    correct,
    total,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('game')) {
      context.handle(
        _gameMeta,
        game.isAcceptableOrUnknown(data['game']!, _gameMeta),
      );
    } else if (isInserting) {
      context.missing(_gameMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      game: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final int id;
  final String date;
  final String game;
  final DateTime startedAt;
  final int durationSec;
  final int correct;
  final int total;
  const SessionRow({
    required this.id,
    required this.date,
    required this.game,
    required this.startedAt,
    required this.durationSec,
    required this.correct,
    required this.total,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['game'] = Variable<String>(game);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['duration_sec'] = Variable<int>(durationSec);
    map['correct'] = Variable<int>(correct);
    map['total'] = Variable<int>(total);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      date: Value(date),
      game: Value(game),
      startedAt: Value(startedAt),
      durationSec: Value(durationSec),
      correct: Value(correct),
      total: Value(total),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      game: serializer.fromJson<String>(json['game']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      correct: serializer.fromJson<int>(json['correct']),
      total: serializer.fromJson<int>(json['total']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'game': serializer.toJson<String>(game),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'durationSec': serializer.toJson<int>(durationSec),
      'correct': serializer.toJson<int>(correct),
      'total': serializer.toJson<int>(total),
    };
  }

  SessionRow copyWith({
    int? id,
    String? date,
    String? game,
    DateTime? startedAt,
    int? durationSec,
    int? correct,
    int? total,
  }) => SessionRow(
    id: id ?? this.id,
    date: date ?? this.date,
    game: game ?? this.game,
    startedAt: startedAt ?? this.startedAt,
    durationSec: durationSec ?? this.durationSec,
    correct: correct ?? this.correct,
    total: total ?? this.total,
  );
  SessionRow copyWithCompanion(SessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      game: data.game.present ? data.game.value : this.game,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      correct: data.correct.present ? data.correct.value : this.correct,
      total: data.total.present ? data.total.value : this.total,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('game: $game, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationSec: $durationSec, ')
          ..write('correct: $correct, ')
          ..write('total: $total')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, date, game, startedAt, durationSec, correct, total);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.game == this.game &&
          other.startedAt == this.startedAt &&
          other.durationSec == this.durationSec &&
          other.correct == this.correct &&
          other.total == this.total);
}

class SessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> game;
  final Value<DateTime> startedAt;
  final Value<int> durationSec;
  final Value<int> correct;
  final Value<int> total;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.game = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.correct = const Value.absent(),
    this.total = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String game,
    required DateTime startedAt,
    required int durationSec,
    required int correct,
    required int total,
  }) : date = Value(date),
       game = Value(game),
       startedAt = Value(startedAt),
       durationSec = Value(durationSec),
       correct = Value(correct),
       total = Value(total);
  static Insertable<SessionRow> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? game,
    Expression<DateTime>? startedAt,
    Expression<int>? durationSec,
    Expression<int>? correct,
    Expression<int>? total,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (game != null) 'game': game,
      if (startedAt != null) 'started_at': startedAt,
      if (durationSec != null) 'duration_sec': durationSec,
      if (correct != null) 'correct': correct,
      if (total != null) 'total': total,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? game,
    Value<DateTime>? startedAt,
    Value<int>? durationSec,
    Value<int>? correct,
    Value<int>? total,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      game: game ?? this.game,
      startedAt: startedAt ?? this.startedAt,
      durationSec: durationSec ?? this.durationSec,
      correct: correct ?? this.correct,
      total: total ?? this.total,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (game.present) {
      map['game'] = Variable<String>(game.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (correct.present) {
      map['correct'] = Variable<int>(correct.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('game: $game, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationSec: $durationSec, ')
          ..write('correct: $correct, ')
          ..write('total: $total')
          ..write(')'))
        .toString();
  }
}

class $RewardsTable extends Rewards with TableInfo<$RewardsTable, RewardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RewardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _snowflakesTotalMeta = const VerificationMeta(
    'snowflakesTotal',
  );
  @override
  late final GeneratedColumn<int> snowflakesTotal = GeneratedColumn<int>(
    'snowflakes_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _castleLevelMeta = const VerificationMeta(
    'castleLevel',
  );
  @override
  late final GeneratedColumn<int> castleLevel = GeneratedColumn<int>(
    'castle_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _streakDaysMeta = const VerificationMeta(
    'streakDays',
  );
  @override
  late final GeneratedColumn<int> streakDays = GeneratedColumn<int>(
    'streak_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPlayDateMeta = const VerificationMeta(
    'lastPlayDate',
  );
  @override
  late final GeneratedColumn<String> lastPlayDate = GeneratedColumn<String>(
    'last_play_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyQuestDateMeta = const VerificationMeta(
    'dailyQuestDate',
  );
  @override
  late final GeneratedColumn<String> dailyQuestDate = GeneratedColumn<String>(
    'daily_quest_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyRoundsDoneMeta = const VerificationMeta(
    'dailyRoundsDone',
  );
  @override
  late final GeneratedColumn<int> dailyRoundsDone = GeneratedColumn<int>(
    'daily_rounds_done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    snowflakesTotal,
    castleLevel,
    streakDays,
    lastPlayDate,
    dailyQuestDate,
    dailyRoundsDone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rewards';
  @override
  VerificationContext validateIntegrity(
    Insertable<RewardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('snowflakes_total')) {
      context.handle(
        _snowflakesTotalMeta,
        snowflakesTotal.isAcceptableOrUnknown(
          data['snowflakes_total']!,
          _snowflakesTotalMeta,
        ),
      );
    }
    if (data.containsKey('castle_level')) {
      context.handle(
        _castleLevelMeta,
        castleLevel.isAcceptableOrUnknown(
          data['castle_level']!,
          _castleLevelMeta,
        ),
      );
    }
    if (data.containsKey('streak_days')) {
      context.handle(
        _streakDaysMeta,
        streakDays.isAcceptableOrUnknown(data['streak_days']!, _streakDaysMeta),
      );
    }
    if (data.containsKey('last_play_date')) {
      context.handle(
        _lastPlayDateMeta,
        lastPlayDate.isAcceptableOrUnknown(
          data['last_play_date']!,
          _lastPlayDateMeta,
        ),
      );
    }
    if (data.containsKey('daily_quest_date')) {
      context.handle(
        _dailyQuestDateMeta,
        dailyQuestDate.isAcceptableOrUnknown(
          data['daily_quest_date']!,
          _dailyQuestDateMeta,
        ),
      );
    }
    if (data.containsKey('daily_rounds_done')) {
      context.handle(
        _dailyRoundsDoneMeta,
        dailyRoundsDone.isAcceptableOrUnknown(
          data['daily_rounds_done']!,
          _dailyRoundsDoneMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RewardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RewardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      snowflakesTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snowflakes_total'],
      )!,
      castleLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}castle_level'],
      )!,
      streakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_days'],
      )!,
      lastPlayDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_play_date'],
      ),
      dailyQuestDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}daily_quest_date'],
      ),
      dailyRoundsDone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_rounds_done'],
      )!,
    );
  }

  @override
  $RewardsTable createAlias(String alias) {
    return $RewardsTable(attachedDatabase, alias);
  }
}

class RewardRow extends DataClass implements Insertable<RewardRow> {
  final int id;
  final int snowflakesTotal;
  final int castleLevel;
  final int streakDays;
  final String? lastPlayDate;
  final String? dailyQuestDate;
  final int dailyRoundsDone;
  const RewardRow({
    required this.id,
    required this.snowflakesTotal,
    required this.castleLevel,
    required this.streakDays,
    this.lastPlayDate,
    this.dailyQuestDate,
    required this.dailyRoundsDone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['snowflakes_total'] = Variable<int>(snowflakesTotal);
    map['castle_level'] = Variable<int>(castleLevel);
    map['streak_days'] = Variable<int>(streakDays);
    if (!nullToAbsent || lastPlayDate != null) {
      map['last_play_date'] = Variable<String>(lastPlayDate);
    }
    if (!nullToAbsent || dailyQuestDate != null) {
      map['daily_quest_date'] = Variable<String>(dailyQuestDate);
    }
    map['daily_rounds_done'] = Variable<int>(dailyRoundsDone);
    return map;
  }

  RewardsCompanion toCompanion(bool nullToAbsent) {
    return RewardsCompanion(
      id: Value(id),
      snowflakesTotal: Value(snowflakesTotal),
      castleLevel: Value(castleLevel),
      streakDays: Value(streakDays),
      lastPlayDate: lastPlayDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPlayDate),
      dailyQuestDate: dailyQuestDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyQuestDate),
      dailyRoundsDone: Value(dailyRoundsDone),
    );
  }

  factory RewardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RewardRow(
      id: serializer.fromJson<int>(json['id']),
      snowflakesTotal: serializer.fromJson<int>(json['snowflakesTotal']),
      castleLevel: serializer.fromJson<int>(json['castleLevel']),
      streakDays: serializer.fromJson<int>(json['streakDays']),
      lastPlayDate: serializer.fromJson<String?>(json['lastPlayDate']),
      dailyQuestDate: serializer.fromJson<String?>(json['dailyQuestDate']),
      dailyRoundsDone: serializer.fromJson<int>(json['dailyRoundsDone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'snowflakesTotal': serializer.toJson<int>(snowflakesTotal),
      'castleLevel': serializer.toJson<int>(castleLevel),
      'streakDays': serializer.toJson<int>(streakDays),
      'lastPlayDate': serializer.toJson<String?>(lastPlayDate),
      'dailyQuestDate': serializer.toJson<String?>(dailyQuestDate),
      'dailyRoundsDone': serializer.toJson<int>(dailyRoundsDone),
    };
  }

  RewardRow copyWith({
    int? id,
    int? snowflakesTotal,
    int? castleLevel,
    int? streakDays,
    Value<String?> lastPlayDate = const Value.absent(),
    Value<String?> dailyQuestDate = const Value.absent(),
    int? dailyRoundsDone,
  }) => RewardRow(
    id: id ?? this.id,
    snowflakesTotal: snowflakesTotal ?? this.snowflakesTotal,
    castleLevel: castleLevel ?? this.castleLevel,
    streakDays: streakDays ?? this.streakDays,
    lastPlayDate: lastPlayDate.present ? lastPlayDate.value : this.lastPlayDate,
    dailyQuestDate: dailyQuestDate.present
        ? dailyQuestDate.value
        : this.dailyQuestDate,
    dailyRoundsDone: dailyRoundsDone ?? this.dailyRoundsDone,
  );
  RewardRow copyWithCompanion(RewardsCompanion data) {
    return RewardRow(
      id: data.id.present ? data.id.value : this.id,
      snowflakesTotal: data.snowflakesTotal.present
          ? data.snowflakesTotal.value
          : this.snowflakesTotal,
      castleLevel: data.castleLevel.present
          ? data.castleLevel.value
          : this.castleLevel,
      streakDays: data.streakDays.present
          ? data.streakDays.value
          : this.streakDays,
      lastPlayDate: data.lastPlayDate.present
          ? data.lastPlayDate.value
          : this.lastPlayDate,
      dailyQuestDate: data.dailyQuestDate.present
          ? data.dailyQuestDate.value
          : this.dailyQuestDate,
      dailyRoundsDone: data.dailyRoundsDone.present
          ? data.dailyRoundsDone.value
          : this.dailyRoundsDone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RewardRow(')
          ..write('id: $id, ')
          ..write('snowflakesTotal: $snowflakesTotal, ')
          ..write('castleLevel: $castleLevel, ')
          ..write('streakDays: $streakDays, ')
          ..write('lastPlayDate: $lastPlayDate, ')
          ..write('dailyQuestDate: $dailyQuestDate, ')
          ..write('dailyRoundsDone: $dailyRoundsDone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    snowflakesTotal,
    castleLevel,
    streakDays,
    lastPlayDate,
    dailyQuestDate,
    dailyRoundsDone,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RewardRow &&
          other.id == this.id &&
          other.snowflakesTotal == this.snowflakesTotal &&
          other.castleLevel == this.castleLevel &&
          other.streakDays == this.streakDays &&
          other.lastPlayDate == this.lastPlayDate &&
          other.dailyQuestDate == this.dailyQuestDate &&
          other.dailyRoundsDone == this.dailyRoundsDone);
}

class RewardsCompanion extends UpdateCompanion<RewardRow> {
  final Value<int> id;
  final Value<int> snowflakesTotal;
  final Value<int> castleLevel;
  final Value<int> streakDays;
  final Value<String?> lastPlayDate;
  final Value<String?> dailyQuestDate;
  final Value<int> dailyRoundsDone;
  const RewardsCompanion({
    this.id = const Value.absent(),
    this.snowflakesTotal = const Value.absent(),
    this.castleLevel = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.lastPlayDate = const Value.absent(),
    this.dailyQuestDate = const Value.absent(),
    this.dailyRoundsDone = const Value.absent(),
  });
  RewardsCompanion.insert({
    this.id = const Value.absent(),
    this.snowflakesTotal = const Value.absent(),
    this.castleLevel = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.lastPlayDate = const Value.absent(),
    this.dailyQuestDate = const Value.absent(),
    this.dailyRoundsDone = const Value.absent(),
  });
  static Insertable<RewardRow> custom({
    Expression<int>? id,
    Expression<int>? snowflakesTotal,
    Expression<int>? castleLevel,
    Expression<int>? streakDays,
    Expression<String>? lastPlayDate,
    Expression<String>? dailyQuestDate,
    Expression<int>? dailyRoundsDone,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (snowflakesTotal != null) 'snowflakes_total': snowflakesTotal,
      if (castleLevel != null) 'castle_level': castleLevel,
      if (streakDays != null) 'streak_days': streakDays,
      if (lastPlayDate != null) 'last_play_date': lastPlayDate,
      if (dailyQuestDate != null) 'daily_quest_date': dailyQuestDate,
      if (dailyRoundsDone != null) 'daily_rounds_done': dailyRoundsDone,
    });
  }

  RewardsCompanion copyWith({
    Value<int>? id,
    Value<int>? snowflakesTotal,
    Value<int>? castleLevel,
    Value<int>? streakDays,
    Value<String?>? lastPlayDate,
    Value<String?>? dailyQuestDate,
    Value<int>? dailyRoundsDone,
  }) {
    return RewardsCompanion(
      id: id ?? this.id,
      snowflakesTotal: snowflakesTotal ?? this.snowflakesTotal,
      castleLevel: castleLevel ?? this.castleLevel,
      streakDays: streakDays ?? this.streakDays,
      lastPlayDate: lastPlayDate ?? this.lastPlayDate,
      dailyQuestDate: dailyQuestDate ?? this.dailyQuestDate,
      dailyRoundsDone: dailyRoundsDone ?? this.dailyRoundsDone,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (snowflakesTotal.present) {
      map['snowflakes_total'] = Variable<int>(snowflakesTotal.value);
    }
    if (castleLevel.present) {
      map['castle_level'] = Variable<int>(castleLevel.value);
    }
    if (streakDays.present) {
      map['streak_days'] = Variable<int>(streakDays.value);
    }
    if (lastPlayDate.present) {
      map['last_play_date'] = Variable<String>(lastPlayDate.value);
    }
    if (dailyQuestDate.present) {
      map['daily_quest_date'] = Variable<String>(dailyQuestDate.value);
    }
    if (dailyRoundsDone.present) {
      map['daily_rounds_done'] = Variable<int>(dailyRoundsDone.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RewardsCompanion(')
          ..write('id: $id, ')
          ..write('snowflakesTotal: $snowflakesTotal, ')
          ..write('castleLevel: $castleLevel, ')
          ..write('streakDays: $streakDays, ')
          ..write('lastPlayDate: $lastPlayDate, ')
          ..write('dailyQuestDate: $dailyQuestDate, ')
          ..write('dailyRoundsDone: $dailyRoundsDone')
          ..write(')'))
        .toString();
  }
}

class $ProfileTable extends Profile with TableInfo<$ProfileTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfileTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameViMeta = const VerificationMeta('nameVi');
  @override
  late final GeneratedColumn<String> nameVi = GeneratedColumn<String>(
    'name_vi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyLimitMinMeta = const VerificationMeta(
    'dailyLimitMin',
  );
  @override
  late final GeneratedColumn<int> dailyLimitMin = GeneratedColumn<int>(
    'daily_limit_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _musicOnMeta = const VerificationMeta(
    'musicOn',
  );
  @override
  late final GeneratedColumn<bool> musicOn = GeneratedColumn<bool>(
    'music_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("music_on" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _testModeMeta = const VerificationMeta(
    'testMode',
  );
  @override
  late final GeneratedColumn<bool> testMode = GeneratedColumn<bool>(
    'test_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("test_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _showFindLetterMeta = const VerificationMeta(
    'showFindLetter',
  );
  @override
  late final GeneratedColumn<bool> showFindLetter = GeneratedColumn<bool>(
    'show_find_letter',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_find_letter" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _enSpeedMeta = const VerificationMeta(
    'enSpeed',
  );
  @override
  late final GeneratedColumn<double> enSpeed = GeneratedColumn<double>(
    'en_speed',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.85),
  );
  static const VerificationMeta _viSpeedMeta = const VerificationMeta(
    'viSpeed',
  );
  @override
  late final GeneratedColumn<double> viSpeed = GeneratedColumn<double>(
    'vi_speed',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _storySetupMeta = const VerificationMeta(
    'storySetup',
  );
  @override
  late final GeneratedColumn<String> storySetup = GeneratedColumn<String>(
    'story_setup',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _englishLevelMeta = const VerificationMeta(
    'englishLevel',
  );
  @override
  late final GeneratedColumn<int> englishLevel = GeneratedColumn<int>(
    'english_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nameEn,
    nameVi,
    dailyLimitMin,
    musicOn,
    testMode,
    showFindLetter,
    enSpeed,
    viSpeed,
    storySetup,
    englishLevel,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_vi')) {
      context.handle(
        _nameViMeta,
        nameVi.isAcceptableOrUnknown(data['name_vi']!, _nameViMeta),
      );
    } else if (isInserting) {
      context.missing(_nameViMeta);
    }
    if (data.containsKey('daily_limit_min')) {
      context.handle(
        _dailyLimitMinMeta,
        dailyLimitMin.isAcceptableOrUnknown(
          data['daily_limit_min']!,
          _dailyLimitMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyLimitMinMeta);
    }
    if (data.containsKey('music_on')) {
      context.handle(
        _musicOnMeta,
        musicOn.isAcceptableOrUnknown(data['music_on']!, _musicOnMeta),
      );
    }
    if (data.containsKey('test_mode')) {
      context.handle(
        _testModeMeta,
        testMode.isAcceptableOrUnknown(data['test_mode']!, _testModeMeta),
      );
    }
    if (data.containsKey('show_find_letter')) {
      context.handle(
        _showFindLetterMeta,
        showFindLetter.isAcceptableOrUnknown(
          data['show_find_letter']!,
          _showFindLetterMeta,
        ),
      );
    }
    if (data.containsKey('en_speed')) {
      context.handle(
        _enSpeedMeta,
        enSpeed.isAcceptableOrUnknown(data['en_speed']!, _enSpeedMeta),
      );
    }
    if (data.containsKey('vi_speed')) {
      context.handle(
        _viSpeedMeta,
        viSpeed.isAcceptableOrUnknown(data['vi_speed']!, _viSpeedMeta),
      );
    }
    if (data.containsKey('story_setup')) {
      context.handle(
        _storySetupMeta,
        storySetup.isAcceptableOrUnknown(data['story_setup']!, _storySetupMeta),
      );
    }
    if (data.containsKey('english_level')) {
      context.handle(
        _englishLevelMeta,
        englishLevel.isAcceptableOrUnknown(
          data['english_level']!,
          _englishLevelMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameVi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_vi'],
      )!,
      dailyLimitMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_limit_min'],
      )!,
      musicOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}music_on'],
      )!,
      testMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}test_mode'],
      )!,
      showFindLetter: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_find_letter'],
      )!,
      enSpeed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}en_speed'],
      )!,
      viSpeed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vi_speed'],
      )!,
      storySetup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_setup'],
      ),
      englishLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}english_level'],
      )!,
    );
  }

  @override
  $ProfileTable createAlias(String alias) {
    return $ProfileTable(attachedDatabase, alias);
  }
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final int id;
  final String nameEn;
  final String nameVi;
  final int dailyLimitMin;
  final bool musicOn;
  final bool testMode;
  final bool showFindLetter;
  final double enSpeed;
  final double viSpeed;

  /// JSON of the last story setup (StorySetup.toJson); null until the parent picks one.
  final String? storySetup;

  /// EnglishLevel.value: 1 = bilingual, 3 = English with Vietnamese help.
  final int englishLevel;
  const ProfileRow({
    required this.id,
    required this.nameEn,
    required this.nameVi,
    required this.dailyLimitMin,
    required this.musicOn,
    required this.testMode,
    required this.showFindLetter,
    required this.enSpeed,
    required this.viSpeed,
    this.storySetup,
    required this.englishLevel,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name_en'] = Variable<String>(nameEn);
    map['name_vi'] = Variable<String>(nameVi);
    map['daily_limit_min'] = Variable<int>(dailyLimitMin);
    map['music_on'] = Variable<bool>(musicOn);
    map['test_mode'] = Variable<bool>(testMode);
    map['show_find_letter'] = Variable<bool>(showFindLetter);
    map['en_speed'] = Variable<double>(enSpeed);
    map['vi_speed'] = Variable<double>(viSpeed);
    if (!nullToAbsent || storySetup != null) {
      map['story_setup'] = Variable<String>(storySetup);
    }
    map['english_level'] = Variable<int>(englishLevel);
    return map;
  }

  ProfileCompanion toCompanion(bool nullToAbsent) {
    return ProfileCompanion(
      id: Value(id),
      nameEn: Value(nameEn),
      nameVi: Value(nameVi),
      dailyLimitMin: Value(dailyLimitMin),
      musicOn: Value(musicOn),
      testMode: Value(testMode),
      showFindLetter: Value(showFindLetter),
      enSpeed: Value(enSpeed),
      viSpeed: Value(viSpeed),
      storySetup: storySetup == null && nullToAbsent
          ? const Value.absent()
          : Value(storySetup),
      englishLevel: Value(englishLevel),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<int>(json['id']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameVi: serializer.fromJson<String>(json['nameVi']),
      dailyLimitMin: serializer.fromJson<int>(json['dailyLimitMin']),
      musicOn: serializer.fromJson<bool>(json['musicOn']),
      testMode: serializer.fromJson<bool>(json['testMode']),
      showFindLetter: serializer.fromJson<bool>(json['showFindLetter']),
      enSpeed: serializer.fromJson<double>(json['enSpeed']),
      viSpeed: serializer.fromJson<double>(json['viSpeed']),
      storySetup: serializer.fromJson<String?>(json['storySetup']),
      englishLevel: serializer.fromJson<int>(json['englishLevel']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameVi': serializer.toJson<String>(nameVi),
      'dailyLimitMin': serializer.toJson<int>(dailyLimitMin),
      'musicOn': serializer.toJson<bool>(musicOn),
      'testMode': serializer.toJson<bool>(testMode),
      'showFindLetter': serializer.toJson<bool>(showFindLetter),
      'enSpeed': serializer.toJson<double>(enSpeed),
      'viSpeed': serializer.toJson<double>(viSpeed),
      'storySetup': serializer.toJson<String?>(storySetup),
      'englishLevel': serializer.toJson<int>(englishLevel),
    };
  }

  ProfileRow copyWith({
    int? id,
    String? nameEn,
    String? nameVi,
    int? dailyLimitMin,
    bool? musicOn,
    bool? testMode,
    bool? showFindLetter,
    double? enSpeed,
    double? viSpeed,
    Value<String?> storySetup = const Value.absent(),
    int? englishLevel,
  }) => ProfileRow(
    id: id ?? this.id,
    nameEn: nameEn ?? this.nameEn,
    nameVi: nameVi ?? this.nameVi,
    dailyLimitMin: dailyLimitMin ?? this.dailyLimitMin,
    musicOn: musicOn ?? this.musicOn,
    testMode: testMode ?? this.testMode,
    showFindLetter: showFindLetter ?? this.showFindLetter,
    enSpeed: enSpeed ?? this.enSpeed,
    viSpeed: viSpeed ?? this.viSpeed,
    storySetup: storySetup.present ? storySetup.value : this.storySetup,
    englishLevel: englishLevel ?? this.englishLevel,
  );
  ProfileRow copyWithCompanion(ProfileCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameVi: data.nameVi.present ? data.nameVi.value : this.nameVi,
      dailyLimitMin: data.dailyLimitMin.present
          ? data.dailyLimitMin.value
          : this.dailyLimitMin,
      musicOn: data.musicOn.present ? data.musicOn.value : this.musicOn,
      testMode: data.testMode.present ? data.testMode.value : this.testMode,
      showFindLetter: data.showFindLetter.present
          ? data.showFindLetter.value
          : this.showFindLetter,
      enSpeed: data.enSpeed.present ? data.enSpeed.value : this.enSpeed,
      viSpeed: data.viSpeed.present ? data.viSpeed.value : this.viSpeed,
      storySetup: data.storySetup.present
          ? data.storySetup.value
          : this.storySetup,
      englishLevel: data.englishLevel.present
          ? data.englishLevel.value
          : this.englishLevel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameVi: $nameVi, ')
          ..write('dailyLimitMin: $dailyLimitMin, ')
          ..write('musicOn: $musicOn, ')
          ..write('testMode: $testMode, ')
          ..write('showFindLetter: $showFindLetter, ')
          ..write('enSpeed: $enSpeed, ')
          ..write('viSpeed: $viSpeed, ')
          ..write('storySetup: $storySetup, ')
          ..write('englishLevel: $englishLevel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nameEn,
    nameVi,
    dailyLimitMin,
    musicOn,
    testMode,
    showFindLetter,
    enSpeed,
    viSpeed,
    storySetup,
    englishLevel,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.nameEn == this.nameEn &&
          other.nameVi == this.nameVi &&
          other.dailyLimitMin == this.dailyLimitMin &&
          other.musicOn == this.musicOn &&
          other.testMode == this.testMode &&
          other.showFindLetter == this.showFindLetter &&
          other.enSpeed == this.enSpeed &&
          other.viSpeed == this.viSpeed &&
          other.storySetup == this.storySetup &&
          other.englishLevel == this.englishLevel);
}

class ProfileCompanion extends UpdateCompanion<ProfileRow> {
  final Value<int> id;
  final Value<String> nameEn;
  final Value<String> nameVi;
  final Value<int> dailyLimitMin;
  final Value<bool> musicOn;
  final Value<bool> testMode;
  final Value<bool> showFindLetter;
  final Value<double> enSpeed;
  final Value<double> viSpeed;
  final Value<String?> storySetup;
  final Value<int> englishLevel;
  const ProfileCompanion({
    this.id = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameVi = const Value.absent(),
    this.dailyLimitMin = const Value.absent(),
    this.musicOn = const Value.absent(),
    this.testMode = const Value.absent(),
    this.showFindLetter = const Value.absent(),
    this.enSpeed = const Value.absent(),
    this.viSpeed = const Value.absent(),
    this.storySetup = const Value.absent(),
    this.englishLevel = const Value.absent(),
  });
  ProfileCompanion.insert({
    this.id = const Value.absent(),
    required String nameEn,
    required String nameVi,
    required int dailyLimitMin,
    this.musicOn = const Value.absent(),
    this.testMode = const Value.absent(),
    this.showFindLetter = const Value.absent(),
    this.enSpeed = const Value.absent(),
    this.viSpeed = const Value.absent(),
    this.storySetup = const Value.absent(),
    this.englishLevel = const Value.absent(),
  }) : nameEn = Value(nameEn),
       nameVi = Value(nameVi),
       dailyLimitMin = Value(dailyLimitMin);
  static Insertable<ProfileRow> custom({
    Expression<int>? id,
    Expression<String>? nameEn,
    Expression<String>? nameVi,
    Expression<int>? dailyLimitMin,
    Expression<bool>? musicOn,
    Expression<bool>? testMode,
    Expression<bool>? showFindLetter,
    Expression<double>? enSpeed,
    Expression<double>? viSpeed,
    Expression<String>? storySetup,
    Expression<int>? englishLevel,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameEn != null) 'name_en': nameEn,
      if (nameVi != null) 'name_vi': nameVi,
      if (dailyLimitMin != null) 'daily_limit_min': dailyLimitMin,
      if (musicOn != null) 'music_on': musicOn,
      if (testMode != null) 'test_mode': testMode,
      if (showFindLetter != null) 'show_find_letter': showFindLetter,
      if (enSpeed != null) 'en_speed': enSpeed,
      if (viSpeed != null) 'vi_speed': viSpeed,
      if (storySetup != null) 'story_setup': storySetup,
      if (englishLevel != null) 'english_level': englishLevel,
    });
  }

  ProfileCompanion copyWith({
    Value<int>? id,
    Value<String>? nameEn,
    Value<String>? nameVi,
    Value<int>? dailyLimitMin,
    Value<bool>? musicOn,
    Value<bool>? testMode,
    Value<bool>? showFindLetter,
    Value<double>? enSpeed,
    Value<double>? viSpeed,
    Value<String?>? storySetup,
    Value<int>? englishLevel,
  }) {
    return ProfileCompanion(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameVi: nameVi ?? this.nameVi,
      dailyLimitMin: dailyLimitMin ?? this.dailyLimitMin,
      musicOn: musicOn ?? this.musicOn,
      testMode: testMode ?? this.testMode,
      showFindLetter: showFindLetter ?? this.showFindLetter,
      enSpeed: enSpeed ?? this.enSpeed,
      viSpeed: viSpeed ?? this.viSpeed,
      storySetup: storySetup ?? this.storySetup,
      englishLevel: englishLevel ?? this.englishLevel,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameVi.present) {
      map['name_vi'] = Variable<String>(nameVi.value);
    }
    if (dailyLimitMin.present) {
      map['daily_limit_min'] = Variable<int>(dailyLimitMin.value);
    }
    if (musicOn.present) {
      map['music_on'] = Variable<bool>(musicOn.value);
    }
    if (testMode.present) {
      map['test_mode'] = Variable<bool>(testMode.value);
    }
    if (showFindLetter.present) {
      map['show_find_letter'] = Variable<bool>(showFindLetter.value);
    }
    if (enSpeed.present) {
      map['en_speed'] = Variable<double>(enSpeed.value);
    }
    if (viSpeed.present) {
      map['vi_speed'] = Variable<double>(viSpeed.value);
    }
    if (storySetup.present) {
      map['story_setup'] = Variable<String>(storySetup.value);
    }
    if (englishLevel.present) {
      map['english_level'] = Variable<int>(englishLevel.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfileCompanion(')
          ..write('id: $id, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameVi: $nameVi, ')
          ..write('dailyLimitMin: $dailyLimitMin, ')
          ..write('musicOn: $musicOn, ')
          ..write('testMode: $testMode, ')
          ..write('showFindLetter: $showFindLetter, ')
          ..write('enSpeed: $enSpeed, ')
          ..write('viSpeed: $viSpeed, ')
          ..write('storySetup: $storySetup, ')
          ..write('englishLevel: $englishLevel')
          ..write(')'))
        .toString();
  }
}

class $UserStoriesTable extends UserStories
    with TableInfo<$UserStoriesTable, UserStoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserStoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
    'topic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    videoId,
    title,
    topic,
    durationSec,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_stories';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserStoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
        _topicMeta,
        topic.isAcceptableOrUnknown(data['topic']!, _topicMeta),
      );
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {videoId};
  @override
  UserStoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserStoryRow(
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      topic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic'],
      )!,
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $UserStoriesTable createAlias(String alias) {
    return $UserStoriesTable(attachedDatabase, alias);
  }
}

class UserStoryRow extends DataClass implements Insertable<UserStoryRow> {
  final String videoId;
  final String title;
  final String topic;
  final int? durationSec;
  final DateTime addedAt;
  const UserStoryRow({
    required this.videoId,
    required this.title,
    required this.topic,
    this.durationSec,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['video_id'] = Variable<String>(videoId);
    map['title'] = Variable<String>(title);
    map['topic'] = Variable<String>(topic);
    if (!nullToAbsent || durationSec != null) {
      map['duration_sec'] = Variable<int>(durationSec);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  UserStoriesCompanion toCompanion(bool nullToAbsent) {
    return UserStoriesCompanion(
      videoId: Value(videoId),
      title: Value(title),
      topic: Value(topic),
      durationSec: durationSec == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSec),
      addedAt: Value(addedAt),
    );
  }

  factory UserStoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserStoryRow(
      videoId: serializer.fromJson<String>(json['videoId']),
      title: serializer.fromJson<String>(json['title']),
      topic: serializer.fromJson<String>(json['topic']),
      durationSec: serializer.fromJson<int?>(json['durationSec']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'videoId': serializer.toJson<String>(videoId),
      'title': serializer.toJson<String>(title),
      'topic': serializer.toJson<String>(topic),
      'durationSec': serializer.toJson<int?>(durationSec),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  UserStoryRow copyWith({
    String? videoId,
    String? title,
    String? topic,
    Value<int?> durationSec = const Value.absent(),
    DateTime? addedAt,
  }) => UserStoryRow(
    videoId: videoId ?? this.videoId,
    title: title ?? this.title,
    topic: topic ?? this.topic,
    durationSec: durationSec.present ? durationSec.value : this.durationSec,
    addedAt: addedAt ?? this.addedAt,
  );
  UserStoryRow copyWithCompanion(UserStoriesCompanion data) {
    return UserStoryRow(
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      title: data.title.present ? data.title.value : this.title,
      topic: data.topic.present ? data.topic.value : this.topic,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserStoryRow(')
          ..write('videoId: $videoId, ')
          ..write('title: $title, ')
          ..write('topic: $topic, ')
          ..write('durationSec: $durationSec, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(videoId, title, topic, durationSec, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserStoryRow &&
          other.videoId == this.videoId &&
          other.title == this.title &&
          other.topic == this.topic &&
          other.durationSec == this.durationSec &&
          other.addedAt == this.addedAt);
}

class UserStoriesCompanion extends UpdateCompanion<UserStoryRow> {
  final Value<String> videoId;
  final Value<String> title;
  final Value<String> topic;
  final Value<int?> durationSec;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const UserStoriesCompanion({
    this.videoId = const Value.absent(),
    this.title = const Value.absent(),
    this.topic = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserStoriesCompanion.insert({
    required String videoId,
    required String title,
    required String topic,
    this.durationSec = const Value.absent(),
    required DateTime addedAt,
    this.rowid = const Value.absent(),
  }) : videoId = Value(videoId),
       title = Value(title),
       topic = Value(topic),
       addedAt = Value(addedAt);
  static Insertable<UserStoryRow> custom({
    Expression<String>? videoId,
    Expression<String>? title,
    Expression<String>? topic,
    Expression<int>? durationSec,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (videoId != null) 'video_id': videoId,
      if (title != null) 'title': title,
      if (topic != null) 'topic': topic,
      if (durationSec != null) 'duration_sec': durationSec,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserStoriesCompanion copyWith({
    Value<String>? videoId,
    Value<String>? title,
    Value<String>? topic,
    Value<int?>? durationSec,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return UserStoriesCompanion(
      videoId: videoId ?? this.videoId,
      title: title ?? this.title,
      topic: topic ?? this.topic,
      durationSec: durationSec ?? this.durationSec,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserStoriesCompanion(')
          ..write('videoId: $videoId, ')
          ..write('title: $title, ')
          ..write('topic: $topic, ')
          ..write('durationSec: $durationSec, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HiddenStoriesTable extends HiddenStories
    with TableInfo<$HiddenStoriesTable, HiddenStoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HiddenStoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [storyId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hidden_stories';
  @override
  VerificationContext validateIntegrity(
    Insertable<HiddenStoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {storyId};
  @override
  HiddenStoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HiddenStoryRow(
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      )!,
    );
  }

  @override
  $HiddenStoriesTable createAlias(String alias) {
    return $HiddenStoriesTable(attachedDatabase, alias);
  }
}

class HiddenStoryRow extends DataClass implements Insertable<HiddenStoryRow> {
  final String storyId;
  const HiddenStoryRow({required this.storyId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['story_id'] = Variable<String>(storyId);
    return map;
  }

  HiddenStoriesCompanion toCompanion(bool nullToAbsent) {
    return HiddenStoriesCompanion(storyId: Value(storyId));
  }

  factory HiddenStoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HiddenStoryRow(
      storyId: serializer.fromJson<String>(json['storyId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'storyId': serializer.toJson<String>(storyId)};
  }

  HiddenStoryRow copyWith({String? storyId}) =>
      HiddenStoryRow(storyId: storyId ?? this.storyId);
  HiddenStoryRow copyWithCompanion(HiddenStoriesCompanion data) {
    return HiddenStoryRow(
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HiddenStoryRow(')
          ..write('storyId: $storyId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => storyId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HiddenStoryRow && other.storyId == this.storyId);
}

class HiddenStoriesCompanion extends UpdateCompanion<HiddenStoryRow> {
  final Value<String> storyId;
  final Value<int> rowid;
  const HiddenStoriesCompanion({
    this.storyId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HiddenStoriesCompanion.insert({
    required String storyId,
    this.rowid = const Value.absent(),
  }) : storyId = Value(storyId);
  static Insertable<HiddenStoryRow> custom({
    Expression<String>? storyId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (storyId != null) 'story_id': storyId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HiddenStoriesCompanion copyWith({Value<String>? storyId, Value<int>? rowid}) {
    return HiddenStoriesCompanion(
      storyId: storyId ?? this.storyId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HiddenStoriesCompanion(')
          ..write('storyId: $storyId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ColoringPagesTable extends ColoringPages
    with TableInfo<$ColoringPagesTable, ColoringPageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColoringPagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pageIdMeta = const VerificationMeta('pageId');
  @override
  late final GeneratedColumn<String> pageId = GeneratedColumn<String>(
    'page_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fillsMeta = const VerificationMeta('fills');
  @override
  late final GeneratedColumn<String> fills = GeneratedColumn<String>(
    'fills',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [pageId, fills, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'coloring_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<ColoringPageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('page_id')) {
      context.handle(
        _pageIdMeta,
        pageId.isAcceptableOrUnknown(data['page_id']!, _pageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pageIdMeta);
    }
    if (data.containsKey('fills')) {
      context.handle(
        _fillsMeta,
        fills.isAcceptableOrUnknown(data['fills']!, _fillsMeta),
      );
    } else if (isInserting) {
      context.missing(_fillsMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pageId};
  @override
  ColoringPageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ColoringPageRow(
      pageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page_id'],
      )!,
      fills: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fills'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ColoringPagesTable createAlias(String alias) {
    return $ColoringPagesTable(attachedDatabase, alias);
  }
}

class ColoringPageRow extends DataClass implements Insertable<ColoringPageRow> {
  final String pageId;
  final String fills;
  final DateTime updatedAt;
  const ColoringPageRow({
    required this.pageId,
    required this.fills,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['page_id'] = Variable<String>(pageId);
    map['fills'] = Variable<String>(fills);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ColoringPagesCompanion toCompanion(bool nullToAbsent) {
    return ColoringPagesCompanion(
      pageId: Value(pageId),
      fills: Value(fills),
      updatedAt: Value(updatedAt),
    );
  }

  factory ColoringPageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ColoringPageRow(
      pageId: serializer.fromJson<String>(json['pageId']),
      fills: serializer.fromJson<String>(json['fills']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pageId': serializer.toJson<String>(pageId),
      'fills': serializer.toJson<String>(fills),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ColoringPageRow copyWith({
    String? pageId,
    String? fills,
    DateTime? updatedAt,
  }) => ColoringPageRow(
    pageId: pageId ?? this.pageId,
    fills: fills ?? this.fills,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ColoringPageRow copyWithCompanion(ColoringPagesCompanion data) {
    return ColoringPageRow(
      pageId: data.pageId.present ? data.pageId.value : this.pageId,
      fills: data.fills.present ? data.fills.value : this.fills,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ColoringPageRow(')
          ..write('pageId: $pageId, ')
          ..write('fills: $fills, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(pageId, fills, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ColoringPageRow &&
          other.pageId == this.pageId &&
          other.fills == this.fills &&
          other.updatedAt == this.updatedAt);
}

class ColoringPagesCompanion extends UpdateCompanion<ColoringPageRow> {
  final Value<String> pageId;
  final Value<String> fills;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ColoringPagesCompanion({
    this.pageId = const Value.absent(),
    this.fills = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ColoringPagesCompanion.insert({
    required String pageId,
    required String fills,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : pageId = Value(pageId),
       fills = Value(fills),
       updatedAt = Value(updatedAt);
  static Insertable<ColoringPageRow> custom({
    Expression<String>? pageId,
    Expression<String>? fills,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pageId != null) 'page_id': pageId,
      if (fills != null) 'fills': fills,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ColoringPagesCompanion copyWith({
    Value<String>? pageId,
    Value<String>? fills,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ColoringPagesCompanion(
      pageId: pageId ?? this.pageId,
      fills: fills ?? this.fills,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pageId.present) {
      map['page_id'] = Variable<String>(pageId.value);
    }
    if (fills.present) {
      map['fills'] = Variable<String>(fills.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColoringPagesCompanion(')
          ..write('pageId: $pageId, ')
          ..write('fills: $fills, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ItemStatsTable itemStats = $ItemStatsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $RewardsTable rewards = $RewardsTable(this);
  late final $ProfileTable profile = $ProfileTable(this);
  late final $UserStoriesTable userStories = $UserStoriesTable(this);
  late final $HiddenStoriesTable hiddenStories = $HiddenStoriesTable(this);
  late final $ColoringPagesTable coloringPages = $ColoringPagesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    itemStats,
    sessions,
    rewards,
    profile,
    userStories,
    hiddenStories,
    coloringPages,
  ];
}

typedef $$ItemStatsTableCreateCompanionBuilder = ItemStatsCompanion Function({
  required String itemKey,
  Value<int> mastery,
  Value<int> correct,
  Value<int> wrong,
  Value<DateTime?> lastSeen,
  Value<int> rowid,
});
typedef $$ItemStatsTableUpdateCompanionBuilder = ItemStatsCompanion Function({
  Value<String> itemKey,
  Value<int> mastery,
  Value<int> correct,
  Value<int> wrong,
  Value<DateTime?> lastSeen,
  Value<int> rowid,
});

class $$ItemStatsTableFilterComposer
    extends Composer<_$AppDatabase, $ItemStatsTable> {
  $$ItemStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemKey => $composableBuilder(
    column: $table.itemKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mastery => $composableBuilder(
    column: $table.mastery,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemStatsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemStatsTable> {
  $$ItemStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemKey => $composableBuilder(
    column: $table.itemKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mastery => $composableBuilder(
    column: $table.mastery,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemStatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemStatsTable> {
  $$ItemStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemKey =>
      $composableBuilder(column: $table.itemKey, builder: (column) => column);

  GeneratedColumn<int> get mastery =>
      $composableBuilder(column: $table.mastery, builder: (column) => column);

  GeneratedColumn<int> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get wrong =>
      $composableBuilder(column: $table.wrong, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);
}

class $$ItemStatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemStatsTable,
          ItemStatRow,
          $$ItemStatsTableFilterComposer,
          $$ItemStatsTableOrderingComposer,
          $$ItemStatsTableAnnotationComposer,
          $$ItemStatsTableCreateCompanionBuilder,
          $$ItemStatsTableUpdateCompanionBuilder,
          (
            ItemStatRow,
            BaseReferences<_$AppDatabase, $ItemStatsTable, ItemStatRow>,
          ),
          ItemStatRow,
          PrefetchHooks Function()
        > {
  $$ItemStatsTableTableManager(_$AppDatabase db, $ItemStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemKey = const Value.absent(),
                Value<int> mastery = const Value.absent(),
                Value<int> correct = const Value.absent(),
                Value<int> wrong = const Value.absent(),
                Value<DateTime?> lastSeen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemStatsCompanion(
                itemKey: itemKey,
                mastery: mastery,
                correct: correct,
                wrong: wrong,
                lastSeen: lastSeen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemKey,
                Value<int> mastery = const Value.absent(),
                Value<int> correct = const Value.absent(),
                Value<int> wrong = const Value.absent(),
                Value<DateTime?> lastSeen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemStatsCompanion.insert(
                itemKey: itemKey,
                mastery: mastery,
                correct: correct,
                wrong: wrong,
                lastSeen: lastSeen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemStatsTable, ItemStatRow>(table),
                  BaseReferences<_$AppDatabase, $ItemStatsTable, ItemStatRow>(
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

typedef $$ItemStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemStatsTable,
      ItemStatRow,
      $$ItemStatsTableFilterComposer,
      $$ItemStatsTableOrderingComposer,
      $$ItemStatsTableAnnotationComposer,
      $$ItemStatsTableCreateCompanionBuilder,
      $$ItemStatsTableUpdateCompanionBuilder,
      (
        ItemStatRow,
        BaseReferences<_$AppDatabase, $ItemStatsTable, ItemStatRow>,
      ),
      ItemStatRow,
      PrefetchHooks Function()
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  required String date,
  required String game,
  required DateTime startedAt,
  required int durationSec,
  required int correct,
  required int total,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<String> date,
  Value<String> game,
  Value<DateTime> startedAt,
  Value<int> durationSec,
  Value<int> correct,
  Value<int> total,
});

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get game => $composableBuilder(
    column: $table.game,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get game => $composableBuilder(
    column: $table.game,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get game =>
      $composableBuilder(column: $table.game, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          SessionRow,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (
            SessionRow,
            BaseReferences<_$AppDatabase, $SessionsTable, SessionRow>,
          ),
          SessionRow,
          PrefetchHooks Function()
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> game = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<int> correct = const Value.absent(),
                Value<int> total = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                date: date,
                game: game,
                startedAt: startedAt,
                durationSec: durationSec,
                correct: correct,
                total: total,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String game,
                required DateTime startedAt,
                required int durationSec,
                required int correct,
                required int total,
              }) => SessionsCompanion.insert(
                id: id,
                date: date,
                game: game,
                startedAt: startedAt,
                durationSec: durationSec,
                correct: correct,
                total: total,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, SessionRow>(table),
                  BaseReferences<_$AppDatabase, $SessionsTable, SessionRow>(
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

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      SessionRow,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (SessionRow, BaseReferences<_$AppDatabase, $SessionsTable, SessionRow>),
      SessionRow,
      PrefetchHooks Function()
    >;
typedef $$RewardsTableCreateCompanionBuilder = RewardsCompanion Function({
  Value<int> id,
  Value<int> snowflakesTotal,
  Value<int> castleLevel,
  Value<int> streakDays,
  Value<String?> lastPlayDate,
  Value<String?> dailyQuestDate,
  Value<int> dailyRoundsDone,
});
typedef $$RewardsTableUpdateCompanionBuilder = RewardsCompanion Function({
  Value<int> id,
  Value<int> snowflakesTotal,
  Value<int> castleLevel,
  Value<int> streakDays,
  Value<String?> lastPlayDate,
  Value<String?> dailyQuestDate,
  Value<int> dailyRoundsDone,
});

class $$RewardsTableFilterComposer
    extends Composer<_$AppDatabase, $RewardsTable> {
  $$RewardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snowflakesTotal => $composableBuilder(
    column: $table.snowflakesTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get castleLevel => $composableBuilder(
    column: $table.castleLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPlayDate => $composableBuilder(
    column: $table.lastPlayDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dailyQuestDate => $composableBuilder(
    column: $table.dailyQuestDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyRoundsDone => $composableBuilder(
    column: $table.dailyRoundsDone,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RewardsTableOrderingComposer
    extends Composer<_$AppDatabase, $RewardsTable> {
  $$RewardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snowflakesTotal => $composableBuilder(
    column: $table.snowflakesTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get castleLevel => $composableBuilder(
    column: $table.castleLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPlayDate => $composableBuilder(
    column: $table.lastPlayDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dailyQuestDate => $composableBuilder(
    column: $table.dailyQuestDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyRoundsDone => $composableBuilder(
    column: $table.dailyRoundsDone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RewardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RewardsTable> {
  $$RewardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get snowflakesTotal => $composableBuilder(
    column: $table.snowflakesTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get castleLevel => $composableBuilder(
    column: $table.castleLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastPlayDate => $composableBuilder(
    column: $table.lastPlayDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dailyQuestDate => $composableBuilder(
    column: $table.dailyQuestDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyRoundsDone => $composableBuilder(
    column: $table.dailyRoundsDone,
    builder: (column) => column,
  );
}

class $$RewardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RewardsTable,
          RewardRow,
          $$RewardsTableFilterComposer,
          $$RewardsTableOrderingComposer,
          $$RewardsTableAnnotationComposer,
          $$RewardsTableCreateCompanionBuilder,
          $$RewardsTableUpdateCompanionBuilder,
          (RewardRow, BaseReferences<_$AppDatabase, $RewardsTable, RewardRow>),
          RewardRow,
          PrefetchHooks Function()
        > {
  $$RewardsTableTableManager(_$AppDatabase db, $RewardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RewardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RewardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RewardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> snowflakesTotal = const Value.absent(),
                Value<int> castleLevel = const Value.absent(),
                Value<int> streakDays = const Value.absent(),
                Value<String?> lastPlayDate = const Value.absent(),
                Value<String?> dailyQuestDate = const Value.absent(),
                Value<int> dailyRoundsDone = const Value.absent(),
              }) => RewardsCompanion(
                id: id,
                snowflakesTotal: snowflakesTotal,
                castleLevel: castleLevel,
                streakDays: streakDays,
                lastPlayDate: lastPlayDate,
                dailyQuestDate: dailyQuestDate,
                dailyRoundsDone: dailyRoundsDone,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> snowflakesTotal = const Value.absent(),
                Value<int> castleLevel = const Value.absent(),
                Value<int> streakDays = const Value.absent(),
                Value<String?> lastPlayDate = const Value.absent(),
                Value<String?> dailyQuestDate = const Value.absent(),
                Value<int> dailyRoundsDone = const Value.absent(),
              }) => RewardsCompanion.insert(
                id: id,
                snowflakesTotal: snowflakesTotal,
                castleLevel: castleLevel,
                streakDays: streakDays,
                lastPlayDate: lastPlayDate,
                dailyQuestDate: dailyQuestDate,
                dailyRoundsDone: dailyRoundsDone,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RewardsTable, RewardRow>(table),
                  BaseReferences<_$AppDatabase, $RewardsTable, RewardRow>(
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

typedef $$RewardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RewardsTable,
      RewardRow,
      $$RewardsTableFilterComposer,
      $$RewardsTableOrderingComposer,
      $$RewardsTableAnnotationComposer,
      $$RewardsTableCreateCompanionBuilder,
      $$RewardsTableUpdateCompanionBuilder,
      (RewardRow, BaseReferences<_$AppDatabase, $RewardsTable, RewardRow>),
      RewardRow,
      PrefetchHooks Function()
    >;
typedef $$ProfileTableCreateCompanionBuilder = ProfileCompanion Function({
  Value<int> id,
  required String nameEn,
  required String nameVi,
  required int dailyLimitMin,
  Value<bool> musicOn,
  Value<bool> testMode,
  Value<bool> showFindLetter,
  Value<double> enSpeed,
  Value<double> viSpeed,
  Value<String?> storySetup,
  Value<int> englishLevel,
});
typedef $$ProfileTableUpdateCompanionBuilder = ProfileCompanion Function({
  Value<int> id,
  Value<String> nameEn,
  Value<String> nameVi,
  Value<int> dailyLimitMin,
  Value<bool> musicOn,
  Value<bool> testMode,
  Value<bool> showFindLetter,
  Value<double> enSpeed,
  Value<double> viSpeed,
  Value<String?> storySetup,
  Value<int> englishLevel,
});

class $$ProfileTableFilterComposer
    extends Composer<_$AppDatabase, $ProfileTable> {
  $$ProfileTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameVi => $composableBuilder(
    column: $table.nameVi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyLimitMin => $composableBuilder(
    column: $table.dailyLimitMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get musicOn => $composableBuilder(
    column: $table.musicOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get testMode => $composableBuilder(
    column: $table.testMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showFindLetter => $composableBuilder(
    column: $table.showFindLetter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get enSpeed => $composableBuilder(
    column: $table.enSpeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get viSpeed => $composableBuilder(
    column: $table.viSpeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storySetup => $composableBuilder(
    column: $table.storySetup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get englishLevel => $composableBuilder(
    column: $table.englishLevel,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfileTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfileTable> {
  $$ProfileTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameVi => $composableBuilder(
    column: $table.nameVi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyLimitMin => $composableBuilder(
    column: $table.dailyLimitMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get musicOn => $composableBuilder(
    column: $table.musicOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get testMode => $composableBuilder(
    column: $table.testMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showFindLetter => $composableBuilder(
    column: $table.showFindLetter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get enSpeed => $composableBuilder(
    column: $table.enSpeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get viSpeed => $composableBuilder(
    column: $table.viSpeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storySetup => $composableBuilder(
    column: $table.storySetup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get englishLevel => $composableBuilder(
    column: $table.englishLevel,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfileTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfileTable> {
  $$ProfileTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameVi =>
      $composableBuilder(column: $table.nameVi, builder: (column) => column);

  GeneratedColumn<int> get dailyLimitMin => $composableBuilder(
    column: $table.dailyLimitMin,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get musicOn =>
      $composableBuilder(column: $table.musicOn, builder: (column) => column);

  GeneratedColumn<bool> get testMode =>
      $composableBuilder(column: $table.testMode, builder: (column) => column);

  GeneratedColumn<bool> get showFindLetter => $composableBuilder(
    column: $table.showFindLetter,
    builder: (column) => column,
  );

  GeneratedColumn<double> get enSpeed =>
      $composableBuilder(column: $table.enSpeed, builder: (column) => column);

  GeneratedColumn<double> get viSpeed =>
      $composableBuilder(column: $table.viSpeed, builder: (column) => column);

  GeneratedColumn<String> get storySetup => $composableBuilder(
    column: $table.storySetup,
    builder: (column) => column,
  );

  GeneratedColumn<int> get englishLevel => $composableBuilder(
    column: $table.englishLevel,
    builder: (column) => column,
  );
}

class $$ProfileTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfileTable,
          ProfileRow,
          $$ProfileTableFilterComposer,
          $$ProfileTableOrderingComposer,
          $$ProfileTableAnnotationComposer,
          $$ProfileTableCreateCompanionBuilder,
          $$ProfileTableUpdateCompanionBuilder,
          (
            ProfileRow,
            BaseReferences<_$AppDatabase, $ProfileTable, ProfileRow>,
          ),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfileTableTableManager(_$AppDatabase db, $ProfileTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfileTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfileTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfileTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameVi = const Value.absent(),
                Value<int> dailyLimitMin = const Value.absent(),
                Value<bool> musicOn = const Value.absent(),
                Value<bool> testMode = const Value.absent(),
                Value<bool> showFindLetter = const Value.absent(),
                Value<double> enSpeed = const Value.absent(),
                Value<double> viSpeed = const Value.absent(),
                Value<String?> storySetup = const Value.absent(),
                Value<int> englishLevel = const Value.absent(),
              }) => ProfileCompanion(
                id: id,
                nameEn: nameEn,
                nameVi: nameVi,
                dailyLimitMin: dailyLimitMin,
                musicOn: musicOn,
                testMode: testMode,
                showFindLetter: showFindLetter,
                enSpeed: enSpeed,
                viSpeed: viSpeed,
                storySetup: storySetup,
                englishLevel: englishLevel,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nameEn,
                required String nameVi,
                required int dailyLimitMin,
                Value<bool> musicOn = const Value.absent(),
                Value<bool> testMode = const Value.absent(),
                Value<bool> showFindLetter = const Value.absent(),
                Value<double> enSpeed = const Value.absent(),
                Value<double> viSpeed = const Value.absent(),
                Value<String?> storySetup = const Value.absent(),
                Value<int> englishLevel = const Value.absent(),
              }) => ProfileCompanion.insert(
                id: id,
                nameEn: nameEn,
                nameVi: nameVi,
                dailyLimitMin: dailyLimitMin,
                musicOn: musicOn,
                testMode: testMode,
                showFindLetter: showFindLetter,
                enSpeed: enSpeed,
                viSpeed: viSpeed,
                storySetup: storySetup,
                englishLevel: englishLevel,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfileTable, ProfileRow>(table),
                  BaseReferences<_$AppDatabase, $ProfileTable, ProfileRow>(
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

typedef $$ProfileTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfileTable,
      ProfileRow,
      $$ProfileTableFilterComposer,
      $$ProfileTableOrderingComposer,
      $$ProfileTableAnnotationComposer,
      $$ProfileTableCreateCompanionBuilder,
      $$ProfileTableUpdateCompanionBuilder,
      (ProfileRow, BaseReferences<_$AppDatabase, $ProfileTable, ProfileRow>),
      ProfileRow,
      PrefetchHooks Function()
    >;
typedef $$UserStoriesTableCreateCompanionBuilder =
    UserStoriesCompanion Function({
      required String videoId,
      required String title,
      required String topic,
      Value<int?> durationSec,
      required DateTime addedAt,
      Value<int> rowid,
    });
typedef $$UserStoriesTableUpdateCompanionBuilder =
    UserStoriesCompanion Function({
      Value<String> videoId,
      Value<String> title,
      Value<String> topic,
      Value<int?> durationSec,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

class $$UserStoriesTableFilterComposer
    extends Composer<_$AppDatabase, $UserStoriesTable> {
  $$UserStoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserStoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserStoriesTable> {
  $$UserStoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserStoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserStoriesTable> {
  $$UserStoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get videoId =>
      $composableBuilder(column: $table.videoId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$UserStoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserStoriesTable,
          UserStoryRow,
          $$UserStoriesTableFilterComposer,
          $$UserStoriesTableOrderingComposer,
          $$UserStoriesTableAnnotationComposer,
          $$UserStoriesTableCreateCompanionBuilder,
          $$UserStoriesTableUpdateCompanionBuilder,
          (
            UserStoryRow,
            BaseReferences<_$AppDatabase, $UserStoriesTable, UserStoryRow>,
          ),
          UserStoryRow,
          PrefetchHooks Function()
        > {
  $$UserStoriesTableTableManager(_$AppDatabase db, $UserStoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserStoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserStoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserStoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> videoId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> topic = const Value.absent(),
                Value<int?> durationSec = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserStoriesCompanion(
                videoId: videoId,
                title: title,
                topic: topic,
                durationSec: durationSec,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String videoId,
                required String title,
                required String topic,
                Value<int?> durationSec = const Value.absent(),
                required DateTime addedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserStoriesCompanion.insert(
                videoId: videoId,
                title: title,
                topic: topic,
                durationSec: durationSec,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserStoriesTable, UserStoryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserStoriesTable,
                    UserStoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserStoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserStoriesTable,
      UserStoryRow,
      $$UserStoriesTableFilterComposer,
      $$UserStoriesTableOrderingComposer,
      $$UserStoriesTableAnnotationComposer,
      $$UserStoriesTableCreateCompanionBuilder,
      $$UserStoriesTableUpdateCompanionBuilder,
      (
        UserStoryRow,
        BaseReferences<_$AppDatabase, $UserStoriesTable, UserStoryRow>,
      ),
      UserStoryRow,
      PrefetchHooks Function()
    >;
typedef $$HiddenStoriesTableCreateCompanionBuilder =
    HiddenStoriesCompanion Function({
      required String storyId,
      Value<int> rowid,
    });
typedef $$HiddenStoriesTableUpdateCompanionBuilder =
    HiddenStoriesCompanion Function({Value<String> storyId, Value<int> rowid});

class $$HiddenStoriesTableFilterComposer
    extends Composer<_$AppDatabase, $HiddenStoriesTable> {
  $$HiddenStoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HiddenStoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $HiddenStoriesTable> {
  $$HiddenStoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HiddenStoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HiddenStoriesTable> {
  $$HiddenStoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);
}

class $$HiddenStoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HiddenStoriesTable,
          HiddenStoryRow,
          $$HiddenStoriesTableFilterComposer,
          $$HiddenStoriesTableOrderingComposer,
          $$HiddenStoriesTableAnnotationComposer,
          $$HiddenStoriesTableCreateCompanionBuilder,
          $$HiddenStoriesTableUpdateCompanionBuilder,
          (
            HiddenStoryRow,
            BaseReferences<_$AppDatabase, $HiddenStoriesTable, HiddenStoryRow>,
          ),
          HiddenStoryRow,
          PrefetchHooks Function()
        > {
  $$HiddenStoriesTableTableManager(_$AppDatabase db, $HiddenStoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HiddenStoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HiddenStoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HiddenStoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> storyId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => HiddenStoriesCompanion(storyId: storyId, rowid: rowid),
          createCompanionCallback: ({
            required String storyId,
            Value<int> rowid = const Value.absent(),
          }) => HiddenStoriesCompanion.insert(storyId: storyId, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HiddenStoriesTable, HiddenStoryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HiddenStoriesTable,
                    HiddenStoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HiddenStoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HiddenStoriesTable,
      HiddenStoryRow,
      $$HiddenStoriesTableFilterComposer,
      $$HiddenStoriesTableOrderingComposer,
      $$HiddenStoriesTableAnnotationComposer,
      $$HiddenStoriesTableCreateCompanionBuilder,
      $$HiddenStoriesTableUpdateCompanionBuilder,
      (
        HiddenStoryRow,
        BaseReferences<_$AppDatabase, $HiddenStoriesTable, HiddenStoryRow>,
      ),
      HiddenStoryRow,
      PrefetchHooks Function()
    >;
typedef $$ColoringPagesTableCreateCompanionBuilder =
    ColoringPagesCompanion Function({
      required String pageId,
      required String fills,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ColoringPagesTableUpdateCompanionBuilder =
    ColoringPagesCompanion Function({
      Value<String> pageId,
      Value<String> fills,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ColoringPagesTableFilterComposer
    extends Composer<_$AppDatabase, $ColoringPagesTable> {
  $$ColoringPagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get pageId => $composableBuilder(
    column: $table.pageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fills => $composableBuilder(
    column: $table.fills,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ColoringPagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ColoringPagesTable> {
  $$ColoringPagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get pageId => $composableBuilder(
    column: $table.pageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fills => $composableBuilder(
    column: $table.fills,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ColoringPagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ColoringPagesTable> {
  $$ColoringPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get pageId =>
      $composableBuilder(column: $table.pageId, builder: (column) => column);

  GeneratedColumn<String> get fills =>
      $composableBuilder(column: $table.fills, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ColoringPagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ColoringPagesTable,
          ColoringPageRow,
          $$ColoringPagesTableFilterComposer,
          $$ColoringPagesTableOrderingComposer,
          $$ColoringPagesTableAnnotationComposer,
          $$ColoringPagesTableCreateCompanionBuilder,
          $$ColoringPagesTableUpdateCompanionBuilder,
          (
            ColoringPageRow,
            BaseReferences<_$AppDatabase, $ColoringPagesTable, ColoringPageRow>,
          ),
          ColoringPageRow,
          PrefetchHooks Function()
        > {
  $$ColoringPagesTableTableManager(_$AppDatabase db, $ColoringPagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColoringPagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ColoringPagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ColoringPagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> pageId = const Value.absent(),
                Value<String> fills = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ColoringPagesCompanion(
                pageId: pageId,
                fills: fills,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String pageId,
                required String fills,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ColoringPagesCompanion.insert(
                pageId: pageId,
                fills: fills,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ColoringPagesTable, ColoringPageRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ColoringPagesTable,
                    ColoringPageRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ColoringPagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ColoringPagesTable,
      ColoringPageRow,
      $$ColoringPagesTableFilterComposer,
      $$ColoringPagesTableOrderingComposer,
      $$ColoringPagesTableAnnotationComposer,
      $$ColoringPagesTableCreateCompanionBuilder,
      $$ColoringPagesTableUpdateCompanionBuilder,
      (
        ColoringPageRow,
        BaseReferences<_$AppDatabase, $ColoringPagesTable, ColoringPageRow>,
      ),
      ColoringPageRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ItemStatsTableTableManager get itemStats =>
      $$ItemStatsTableTableManager(_db, _db.itemStats);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$RewardsTableTableManager get rewards =>
      $$RewardsTableTableManager(_db, _db.rewards);
  $$ProfileTableTableManager get profile =>
      $$ProfileTableTableManager(_db, _db.profile);
  $$UserStoriesTableTableManager get userStories =>
      $$UserStoriesTableTableManager(_db, _db.userStories);
  $$HiddenStoriesTableTableManager get hiddenStories =>
      $$HiddenStoriesTableTableManager(_db, _db.hiddenStories);
  $$ColoringPagesTableTableManager get coloringPages =>
      $$ColoringPagesTableTableManager(_db, _db.coloringPages);
}
