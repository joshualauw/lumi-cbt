// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ThoughtsTable extends Thoughts with TableInfo<$ThoughtsTable, Thought> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThoughtsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _situationMeta = const VerificationMeta(
    'situation',
  );
  @override
  late final GeneratedColumn<String> situation = GeneratedColumn<String>(
    'situation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anxiousThoughtMeta = const VerificationMeta(
    'anxiousThought',
  );
  @override
  late final GeneratedColumn<String> anxiousThought = GeneratedColumn<String>(
    'anxious_thought',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _happenedAtMeta = const VerificationMeta(
    'happenedAt',
  );
  @override
  late final GeneratedColumn<int> happenedAt = GeneratedColumn<int>(
    'happened_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ThoughtPriority?, String>
  priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ThoughtPriority?>($ThoughtsTable.$converterpriorityn);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    situation,
    anxiousThought,
    happenedAt,
    priority,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'thoughts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Thought> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('situation')) {
      context.handle(
        _situationMeta,
        situation.isAcceptableOrUnknown(data['situation']!, _situationMeta),
      );
    } else if (isInserting) {
      context.missing(_situationMeta);
    }
    if (data.containsKey('anxious_thought')) {
      context.handle(
        _anxiousThoughtMeta,
        anxiousThought.isAcceptableOrUnknown(
          data['anxious_thought']!,
          _anxiousThoughtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anxiousThoughtMeta);
    }
    if (data.containsKey('happened_at')) {
      context.handle(
        _happenedAtMeta,
        happenedAt.isAcceptableOrUnknown(data['happened_at']!, _happenedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_happenedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Thought map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Thought(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      situation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}situation'],
      )!,
      anxiousThought: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anxious_thought'],
      )!,
      happenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}happened_at'],
      )!,
      priority: $ThoughtsTable.$converterpriorityn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}priority'],
        ),
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ThoughtsTable createAlias(String alias) {
    return $ThoughtsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ThoughtPriority, String, String>
  $converterpriority = const EnumNameConverter<ThoughtPriority>(
    ThoughtPriority.values,
  );
  static JsonTypeConverter2<ThoughtPriority?, String?, String?>
  $converterpriorityn = JsonTypeConverter2.asNullable($converterpriority);
}

class Thought extends DataClass implements Insertable<Thought> {
  final int id;
  final String situation;
  final String anxiousThought;
  final int happenedAt;
  final ThoughtPriority? priority;
  final int createdAt;
  final int updatedAt;
  const Thought({
    required this.id,
    required this.situation,
    required this.anxiousThought,
    required this.happenedAt,
    this.priority,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['situation'] = Variable<String>(situation);
    map['anxious_thought'] = Variable<String>(anxiousThought);
    map['happened_at'] = Variable<int>(happenedAt);
    if (!nullToAbsent || priority != null) {
      map['priority'] = Variable<String>(
        $ThoughtsTable.$converterpriorityn.toSql(priority),
      );
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ThoughtsCompanion toCompanion(bool nullToAbsent) {
    return ThoughtsCompanion(
      id: Value(id),
      situation: Value(situation),
      anxiousThought: Value(anxiousThought),
      happenedAt: Value(happenedAt),
      priority: priority == null && nullToAbsent
          ? const Value.absent()
          : Value(priority),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Thought.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Thought(
      id: serializer.fromJson<int>(json['id']),
      situation: serializer.fromJson<String>(json['situation']),
      anxiousThought: serializer.fromJson<String>(json['anxiousThought']),
      happenedAt: serializer.fromJson<int>(json['happenedAt']),
      priority: $ThoughtsTable.$converterpriorityn.fromJson(
        serializer.fromJson<String?>(json['priority']),
      ),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'situation': serializer.toJson<String>(situation),
      'anxiousThought': serializer.toJson<String>(anxiousThought),
      'happenedAt': serializer.toJson<int>(happenedAt),
      'priority': serializer.toJson<String?>(
        $ThoughtsTable.$converterpriorityn.toJson(priority),
      ),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  Thought copyWith({
    int? id,
    String? situation,
    String? anxiousThought,
    int? happenedAt,
    Value<ThoughtPriority?> priority = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => Thought(
    id: id ?? this.id,
    situation: situation ?? this.situation,
    anxiousThought: anxiousThought ?? this.anxiousThought,
    happenedAt: happenedAt ?? this.happenedAt,
    priority: priority.present ? priority.value : this.priority,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Thought copyWithCompanion(ThoughtsCompanion data) {
    return Thought(
      id: data.id.present ? data.id.value : this.id,
      situation: data.situation.present ? data.situation.value : this.situation,
      anxiousThought: data.anxiousThought.present
          ? data.anxiousThought.value
          : this.anxiousThought,
      happenedAt: data.happenedAt.present
          ? data.happenedAt.value
          : this.happenedAt,
      priority: data.priority.present ? data.priority.value : this.priority,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Thought(')
          ..write('id: $id, ')
          ..write('situation: $situation, ')
          ..write('anxiousThought: $anxiousThought, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('priority: $priority, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    situation,
    anxiousThought,
    happenedAt,
    priority,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Thought &&
          other.id == this.id &&
          other.situation == this.situation &&
          other.anxiousThought == this.anxiousThought &&
          other.happenedAt == this.happenedAt &&
          other.priority == this.priority &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ThoughtsCompanion extends UpdateCompanion<Thought> {
  final Value<int> id;
  final Value<String> situation;
  final Value<String> anxiousThought;
  final Value<int> happenedAt;
  final Value<ThoughtPriority?> priority;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const ThoughtsCompanion({
    this.id = const Value.absent(),
    this.situation = const Value.absent(),
    this.anxiousThought = const Value.absent(),
    this.happenedAt = const Value.absent(),
    this.priority = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ThoughtsCompanion.insert({
    this.id = const Value.absent(),
    required String situation,
    required String anxiousThought,
    required int happenedAt,
    this.priority = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : situation = Value(situation),
       anxiousThought = Value(anxiousThought),
       happenedAt = Value(happenedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Thought> custom({
    Expression<int>? id,
    Expression<String>? situation,
    Expression<String>? anxiousThought,
    Expression<int>? happenedAt,
    Expression<String>? priority,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (situation != null) 'situation': situation,
      if (anxiousThought != null) 'anxious_thought': anxiousThought,
      if (happenedAt != null) 'happened_at': happenedAt,
      if (priority != null) 'priority': priority,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ThoughtsCompanion copyWith({
    Value<int>? id,
    Value<String>? situation,
    Value<String>? anxiousThought,
    Value<int>? happenedAt,
    Value<ThoughtPriority?>? priority,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return ThoughtsCompanion(
      id: id ?? this.id,
      situation: situation ?? this.situation,
      anxiousThought: anxiousThought ?? this.anxiousThought,
      happenedAt: happenedAt ?? this.happenedAt,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (situation.present) {
      map['situation'] = Variable<String>(situation.value);
    }
    if (anxiousThought.present) {
      map['anxious_thought'] = Variable<String>(anxiousThought.value);
    }
    if (happenedAt.present) {
      map['happened_at'] = Variable<int>(happenedAt.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(
        $ThoughtsTable.$converterpriorityn.toSql(priority.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ThoughtsCompanion(')
          ..write('id: $id, ')
          ..write('situation: $situation, ')
          ..write('anxiousThought: $anxiousThought, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('priority: $priority, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BeliefRatingsTable extends BeliefRatings
    with TableInfo<$BeliefRatingsTable, BeliefRating> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BeliefRatingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _thoughtIdMeta = const VerificationMeta(
    'thoughtId',
  );
  @override
  late final GeneratedColumn<int> thoughtId = GeneratedColumn<int>(
    'thought_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES thoughts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    check: () => ComparableExpr(value).isBetweenValues(0, 10),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, thoughtId, value, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'belief_ratings';
  @override
  VerificationContext validateIntegrity(
    Insertable<BeliefRating> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('thought_id')) {
      context.handle(
        _thoughtIdMeta,
        thoughtId.isAcceptableOrUnknown(data['thought_id']!, _thoughtIdMeta),
      );
    } else if (isInserting) {
      context.missing(_thoughtIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BeliefRating map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BeliefRating(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      thoughtId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}thought_id'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BeliefRatingsTable createAlias(String alias) {
    return $BeliefRatingsTable(attachedDatabase, alias);
  }
}

class BeliefRating extends DataClass implements Insertable<BeliefRating> {
  final int id;
  final int thoughtId;
  final int value;
  final int createdAt;
  const BeliefRating({
    required this.id,
    required this.thoughtId,
    required this.value,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['thought_id'] = Variable<int>(thoughtId);
    map['value'] = Variable<int>(value);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  BeliefRatingsCompanion toCompanion(bool nullToAbsent) {
    return BeliefRatingsCompanion(
      id: Value(id),
      thoughtId: Value(thoughtId),
      value: Value(value),
      createdAt: Value(createdAt),
    );
  }

  factory BeliefRating.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BeliefRating(
      id: serializer.fromJson<int>(json['id']),
      thoughtId: serializer.fromJson<int>(json['thoughtId']),
      value: serializer.fromJson<int>(json['value']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'thoughtId': serializer.toJson<int>(thoughtId),
      'value': serializer.toJson<int>(value),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  BeliefRating copyWith({
    int? id,
    int? thoughtId,
    int? value,
    int? createdAt,
  }) => BeliefRating(
    id: id ?? this.id,
    thoughtId: thoughtId ?? this.thoughtId,
    value: value ?? this.value,
    createdAt: createdAt ?? this.createdAt,
  );
  BeliefRating copyWithCompanion(BeliefRatingsCompanion data) {
    return BeliefRating(
      id: data.id.present ? data.id.value : this.id,
      thoughtId: data.thoughtId.present ? data.thoughtId.value : this.thoughtId,
      value: data.value.present ? data.value.value : this.value,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BeliefRating(')
          ..write('id: $id, ')
          ..write('thoughtId: $thoughtId, ')
          ..write('value: $value, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, thoughtId, value, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BeliefRating &&
          other.id == this.id &&
          other.thoughtId == this.thoughtId &&
          other.value == this.value &&
          other.createdAt == this.createdAt);
}

class BeliefRatingsCompanion extends UpdateCompanion<BeliefRating> {
  final Value<int> id;
  final Value<int> thoughtId;
  final Value<int> value;
  final Value<int> createdAt;
  const BeliefRatingsCompanion({
    this.id = const Value.absent(),
    this.thoughtId = const Value.absent(),
    this.value = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BeliefRatingsCompanion.insert({
    this.id = const Value.absent(),
    required int thoughtId,
    required int value,
    required int createdAt,
  }) : thoughtId = Value(thoughtId),
       value = Value(value),
       createdAt = Value(createdAt);
  static Insertable<BeliefRating> custom({
    Expression<int>? id,
    Expression<int>? thoughtId,
    Expression<int>? value,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (thoughtId != null) 'thought_id': thoughtId,
      if (value != null) 'value': value,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BeliefRatingsCompanion copyWith({
    Value<int>? id,
    Value<int>? thoughtId,
    Value<int>? value,
    Value<int>? createdAt,
  }) {
    return BeliefRatingsCompanion(
      id: id ?? this.id,
      thoughtId: thoughtId ?? this.thoughtId,
      value: value ?? this.value,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (thoughtId.present) {
      map['thought_id'] = Variable<int>(thoughtId.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BeliefRatingsCompanion(')
          ..write('id: $id, ')
          ..write('thoughtId: $thoughtId, ')
          ..write('value: $value, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ExerciseRecordsTable extends ExerciseRecords
    with TableInfo<$ExerciseRecordsTable, ExerciseRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _thoughtIdMeta = const VerificationMeta(
    'thoughtId',
  );
  @override
  late final GeneratedColumn<int> thoughtId = GeneratedColumn<int>(
    'thought_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES thoughts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseMeta = const VerificationMeta(
    'exercise',
  );
  @override
  late final GeneratedColumn<String> exercise = GeneratedColumn<String>(
    'exercise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answersMeta = const VerificationMeta(
    'answers',
  );
  @override
  late final GeneratedColumn<String> answers = GeneratedColumn<String>(
    'answers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    thoughtId,
    exercise,
    answers,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('thought_id')) {
      context.handle(
        _thoughtIdMeta,
        thoughtId.isAcceptableOrUnknown(data['thought_id']!, _thoughtIdMeta),
      );
    } else if (isInserting) {
      context.missing(_thoughtIdMeta);
    }
    if (data.containsKey('exercise')) {
      context.handle(
        _exerciseMeta,
        exercise.isAcceptableOrUnknown(data['exercise']!, _exerciseMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseMeta);
    }
    if (data.containsKey('answers')) {
      context.handle(
        _answersMeta,
        answers.isAcceptableOrUnknown(data['answers']!, _answersMeta),
      );
    } else if (isInserting) {
      context.missing(_answersMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      thoughtId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}thought_id'],
      )!,
      exercise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise'],
      )!,
      answers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answers'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ExerciseRecordsTable createAlias(String alias) {
    return $ExerciseRecordsTable(attachedDatabase, alias);
  }
}

class ExerciseRecord extends DataClass implements Insertable<ExerciseRecord> {
  final int id;
  final int thoughtId;
  final String exercise;
  final String answers;
  final int createdAt;
  final int updatedAt;
  const ExerciseRecord({
    required this.id,
    required this.thoughtId,
    required this.exercise,
    required this.answers,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['thought_id'] = Variable<int>(thoughtId);
    map['exercise'] = Variable<String>(exercise);
    map['answers'] = Variable<String>(answers);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ExerciseRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExerciseRecordsCompanion(
      id: Value(id),
      thoughtId: Value(thoughtId),
      exercise: Value(exercise),
      answers: Value(answers),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ExerciseRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseRecord(
      id: serializer.fromJson<int>(json['id']),
      thoughtId: serializer.fromJson<int>(json['thoughtId']),
      exercise: serializer.fromJson<String>(json['exercise']),
      answers: serializer.fromJson<String>(json['answers']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'thoughtId': serializer.toJson<int>(thoughtId),
      'exercise': serializer.toJson<String>(exercise),
      'answers': serializer.toJson<String>(answers),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ExerciseRecord copyWith({
    int? id,
    int? thoughtId,
    String? exercise,
    String? answers,
    int? createdAt,
    int? updatedAt,
  }) => ExerciseRecord(
    id: id ?? this.id,
    thoughtId: thoughtId ?? this.thoughtId,
    exercise: exercise ?? this.exercise,
    answers: answers ?? this.answers,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ExerciseRecord copyWithCompanion(ExerciseRecordsCompanion data) {
    return ExerciseRecord(
      id: data.id.present ? data.id.value : this.id,
      thoughtId: data.thoughtId.present ? data.thoughtId.value : this.thoughtId,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      answers: data.answers.present ? data.answers.value : this.answers,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRecord(')
          ..write('id: $id, ')
          ..write('thoughtId: $thoughtId, ')
          ..write('exercise: $exercise, ')
          ..write('answers: $answers, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, thoughtId, exercise, answers, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseRecord &&
          other.id == this.id &&
          other.thoughtId == this.thoughtId &&
          other.exercise == this.exercise &&
          other.answers == this.answers &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ExerciseRecordsCompanion extends UpdateCompanion<ExerciseRecord> {
  final Value<int> id;
  final Value<int> thoughtId;
  final Value<String> exercise;
  final Value<String> answers;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const ExerciseRecordsCompanion({
    this.id = const Value.absent(),
    this.thoughtId = const Value.absent(),
    this.exercise = const Value.absent(),
    this.answers = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ExerciseRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int thoughtId,
    required String exercise,
    required String answers,
    required int createdAt,
    required int updatedAt,
  }) : thoughtId = Value(thoughtId),
       exercise = Value(exercise),
       answers = Value(answers),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ExerciseRecord> custom({
    Expression<int>? id,
    Expression<int>? thoughtId,
    Expression<String>? exercise,
    Expression<String>? answers,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (thoughtId != null) 'thought_id': thoughtId,
      if (exercise != null) 'exercise': exercise,
      if (answers != null) 'answers': answers,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ExerciseRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? thoughtId,
    Value<String>? exercise,
    Value<String>? answers,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return ExerciseRecordsCompanion(
      id: id ?? this.id,
      thoughtId: thoughtId ?? this.thoughtId,
      exercise: exercise ?? this.exercise,
      answers: answers ?? this.answers,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (thoughtId.present) {
      map['thought_id'] = Variable<int>(thoughtId.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(exercise.value);
    }
    if (answers.present) {
      map['answers'] = Variable<String>(answers.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRecordsCompanion(')
          ..write('id: $id, ')
          ..write('thoughtId: $thoughtId, ')
          ..write('exercise: $exercise, ')
          ..write('answers: $answers, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ThoughtsTable thoughts = $ThoughtsTable(this);
  late final $BeliefRatingsTable beliefRatings = $BeliefRatingsTable(this);
  late final $ExerciseRecordsTable exerciseRecords = $ExerciseRecordsTable(
    this,
  );
  late final Index beliefRatingsThoughtCreatedIdx = Index(
    'belief_ratings_thought_created_idx',
    'CREATE INDEX belief_ratings_thought_created_idx ON belief_ratings (thought_id, created_at)',
  );
  late final Index exerciseRecordsThoughtExerciseIdx = Index(
    'exercise_records_thought_exercise_idx',
    'CREATE UNIQUE INDEX exercise_records_thought_exercise_idx ON exercise_records (thought_id, exercise)',
  );
  late final ThoughtsDao thoughtsDao = ThoughtsDao(this as AppDatabase);
  late final ExerciseRecordsDao exerciseRecordsDao = ExerciseRecordsDao(
    this as AppDatabase,
  );
  late final BackupDao backupDao = BackupDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    thoughts,
    beliefRatings,
    exerciseRecords,
    beliefRatingsThoughtCreatedIdx,
    exerciseRecordsThoughtExerciseIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'thoughts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('belief_ratings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'thoughts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exercise_records', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ThoughtsTableCreateCompanionBuilder = ThoughtsCompanion Function({
  Value<int> id,
  required String situation,
  required String anxiousThought,
  required int happenedAt,
  Value<ThoughtPriority?> priority,
  required int createdAt,
  required int updatedAt,
});
typedef $$ThoughtsTableUpdateCompanionBuilder = ThoughtsCompanion Function({
  Value<int> id,
  Value<String> situation,
  Value<String> anxiousThought,
  Value<int> happenedAt,
  Value<ThoughtPriority?> priority,
  Value<int> createdAt,
  Value<int> updatedAt,
});

final class $$ThoughtsTableReferences
    extends BaseReferences<_$AppDatabase, $ThoughtsTable, Thought> {
  $$ThoughtsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BeliefRatingsTable, List<BeliefRating>>
  _beliefRatingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.beliefRatings,
    aliasName: 'thoughts__id__belief_ratings__thought_id',
  );

  $$BeliefRatingsTableProcessedTableManager get beliefRatingsRefs {
    final manager = $$BeliefRatingsTableTableManager(
      $_db,
      $_db.beliefRatings,
    ).filter((f) => f.thoughtId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_beliefRatingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExerciseRecordsTable, List<ExerciseRecord>>
  _exerciseRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.exerciseRecords,
    aliasName: 'thoughts__id__exercise_records__thought_id',
  );

  $$ExerciseRecordsTableProcessedTableManager get exerciseRecordsRefs {
    final manager = $$ExerciseRecordsTableTableManager(
      $_db,
      $_db.exerciseRecords,
    ).filter((f) => f.thoughtId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _exerciseRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ThoughtsTableFilterComposer
    extends Composer<_$AppDatabase, $ThoughtsTable> {
  $$ThoughtsTableFilterComposer({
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

  ColumnFilters<String> get situation => $composableBuilder(
    column: $table.situation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anxiousThought => $composableBuilder(
    column: $table.anxiousThought,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get happenedAt => $composableBuilder(
    column: $table.happenedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ThoughtPriority?, ThoughtPriority, String>
  get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> beliefRatingsRefs(
    Expression<bool> Function($$BeliefRatingsTableFilterComposer f) f,
  ) {
    final $$BeliefRatingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beliefRatings,
      getReferencedColumn: (t) => t.thoughtId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeliefRatingsTableFilterComposer(
            $db: $db,
            $table: $db.beliefRatings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> exerciseRecordsRefs(
    Expression<bool> Function($$ExerciseRecordsTableFilterComposer f) f,
  ) {
    final $$ExerciseRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exerciseRecords,
      getReferencedColumn: (t) => t.thoughtId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseRecordsTableFilterComposer(
            $db: $db,
            $table: $db.exerciseRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ThoughtsTableOrderingComposer
    extends Composer<_$AppDatabase, $ThoughtsTable> {
  $$ThoughtsTableOrderingComposer({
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

  ColumnOrderings<String> get situation => $composableBuilder(
    column: $table.situation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anxiousThought => $composableBuilder(
    column: $table.anxiousThought,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get happenedAt => $composableBuilder(
    column: $table.happenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ThoughtsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ThoughtsTable> {
  $$ThoughtsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get situation =>
      $composableBuilder(column: $table.situation, builder: (column) => column);

  GeneratedColumn<String> get anxiousThought => $composableBuilder(
    column: $table.anxiousThought,
    builder: (column) => column,
  );

  GeneratedColumn<int> get happenedAt => $composableBuilder(
    column: $table.happenedAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ThoughtPriority?, String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> beliefRatingsRefs<T extends Object>(
    Expression<T> Function($$BeliefRatingsTableAnnotationComposer a) f,
  ) {
    final $$BeliefRatingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beliefRatings,
      getReferencedColumn: (t) => t.thoughtId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeliefRatingsTableAnnotationComposer(
            $db: $db,
            $table: $db.beliefRatings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> exerciseRecordsRefs<T extends Object>(
    Expression<T> Function($$ExerciseRecordsTableAnnotationComposer a) f,
  ) {
    final $$ExerciseRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exerciseRecords,
      getReferencedColumn: (t) => t.thoughtId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.exerciseRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ThoughtsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ThoughtsTable,
          Thought,
          $$ThoughtsTableFilterComposer,
          $$ThoughtsTableOrderingComposer,
          $$ThoughtsTableAnnotationComposer,
          $$ThoughtsTableCreateCompanionBuilder,
          $$ThoughtsTableUpdateCompanionBuilder,
          (Thought, $$ThoughtsTableReferences),
          Thought,
          PrefetchHooks Function({
            bool beliefRatingsRefs,
            bool exerciseRecordsRefs,
          })
        > {
  $$ThoughtsTableTableManager(_$AppDatabase db, $ThoughtsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ThoughtsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ThoughtsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ThoughtsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> situation = const Value.absent(),
                Value<String> anxiousThought = const Value.absent(),
                Value<int> happenedAt = const Value.absent(),
                Value<ThoughtPriority?> priority = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => ThoughtsCompanion(
                id: id,
                situation: situation,
                anxiousThought: anxiousThought,
                happenedAt: happenedAt,
                priority: priority,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String situation,
                required String anxiousThought,
                required int happenedAt,
                Value<ThoughtPriority?> priority = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => ThoughtsCompanion.insert(
                id: id,
                situation: situation,
                anxiousThought: anxiousThought,
                happenedAt: happenedAt,
                priority: priority,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ThoughtsTable, Thought>(table),
                  $$ThoughtsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({beliefRatingsRefs = false, exerciseRecordsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (beliefRatingsRefs) db.beliefRatings,
                    if (exerciseRecordsRefs) db.exerciseRecords,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (beliefRatingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Thought,
                          $ThoughtsTable,
                          BeliefRating,
                          $BeliefRatingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ThoughtsTableReferences
                              ._beliefRatingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ThoughtsTableReferences(
                                db,
                                table,
                                p0,
                              ).beliefRatingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'thought_id',
                          typedResults: items,
                        ),
                      if (exerciseRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Thought,
                          $ThoughtsTable,
                          ExerciseRecord,
                          $ExerciseRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ThoughtsTableReferences
                              ._exerciseRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ThoughtsTableReferences(
                                db,
                                table,
                                p0,
                              ).exerciseRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'thought_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ThoughtsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ThoughtsTable,
      Thought,
      $$ThoughtsTableFilterComposer,
      $$ThoughtsTableOrderingComposer,
      $$ThoughtsTableAnnotationComposer,
      $$ThoughtsTableCreateCompanionBuilder,
      $$ThoughtsTableUpdateCompanionBuilder,
      (Thought, $$ThoughtsTableReferences),
      Thought,
      PrefetchHooks Function({bool beliefRatingsRefs, bool exerciseRecordsRefs})
    >;
typedef $$BeliefRatingsTableCreateCompanionBuilder =
    BeliefRatingsCompanion Function({
      Value<int> id,
      required int thoughtId,
      required int value,
      required int createdAt,
    });
typedef $$BeliefRatingsTableUpdateCompanionBuilder =
    BeliefRatingsCompanion Function({
      Value<int> id,
      Value<int> thoughtId,
      Value<int> value,
      Value<int> createdAt,
    });

final class $$BeliefRatingsTableReferences
    extends BaseReferences<_$AppDatabase, $BeliefRatingsTable, BeliefRating> {
  $$BeliefRatingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ThoughtsTable _thoughtIdTable(_$AppDatabase db) =>
      db.thoughts.createAlias('belief_ratings__thought_id__thoughts__id');

  $$ThoughtsTableProcessedTableManager get thoughtId {
    final $_column = $_itemColumn<int>('thought_id')!;

    final manager = $$ThoughtsTableTableManager(
      $_db,
      $_db.thoughts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_thoughtIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BeliefRatingsTableFilterComposer
    extends Composer<_$AppDatabase, $BeliefRatingsTable> {
  $$BeliefRatingsTableFilterComposer({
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

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ThoughtsTableFilterComposer get thoughtId {
    final $$ThoughtsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.thoughtId,
      referencedTable: $db.thoughts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThoughtsTableFilterComposer(
            $db: $db,
            $table: $db.thoughts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeliefRatingsTableOrderingComposer
    extends Composer<_$AppDatabase, $BeliefRatingsTable> {
  $$BeliefRatingsTableOrderingComposer({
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

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ThoughtsTableOrderingComposer get thoughtId {
    final $$ThoughtsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.thoughtId,
      referencedTable: $db.thoughts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThoughtsTableOrderingComposer(
            $db: $db,
            $table: $db.thoughts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeliefRatingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BeliefRatingsTable> {
  $$BeliefRatingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ThoughtsTableAnnotationComposer get thoughtId {
    final $$ThoughtsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.thoughtId,
      referencedTable: $db.thoughts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThoughtsTableAnnotationComposer(
            $db: $db,
            $table: $db.thoughts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeliefRatingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BeliefRatingsTable,
          BeliefRating,
          $$BeliefRatingsTableFilterComposer,
          $$BeliefRatingsTableOrderingComposer,
          $$BeliefRatingsTableAnnotationComposer,
          $$BeliefRatingsTableCreateCompanionBuilder,
          $$BeliefRatingsTableUpdateCompanionBuilder,
          (BeliefRating, $$BeliefRatingsTableReferences),
          BeliefRating,
          PrefetchHooks Function({bool thoughtId})
        > {
  $$BeliefRatingsTableTableManager(_$AppDatabase db, $BeliefRatingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BeliefRatingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BeliefRatingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BeliefRatingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> thoughtId = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => BeliefRatingsCompanion(
                id: id,
                thoughtId: thoughtId,
                value: value,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int thoughtId,
                required int value,
                required int createdAt,
              }) => BeliefRatingsCompanion.insert(
                id: id,
                thoughtId: thoughtId,
                value: value,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BeliefRatingsTable, BeliefRating>(table),
                  $$BeliefRatingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({thoughtId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (thoughtId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.thoughtId,
                        referencedTable: $$BeliefRatingsTableReferences
                            ._thoughtIdTable(db),
                        referencedColumn: $$BeliefRatingsTableReferences
                            ._thoughtIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BeliefRatingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BeliefRatingsTable,
      BeliefRating,
      $$BeliefRatingsTableFilterComposer,
      $$BeliefRatingsTableOrderingComposer,
      $$BeliefRatingsTableAnnotationComposer,
      $$BeliefRatingsTableCreateCompanionBuilder,
      $$BeliefRatingsTableUpdateCompanionBuilder,
      (BeliefRating, $$BeliefRatingsTableReferences),
      BeliefRating,
      PrefetchHooks Function({bool thoughtId})
    >;
typedef $$ExerciseRecordsTableCreateCompanionBuilder =
    ExerciseRecordsCompanion Function({
      Value<int> id,
      required int thoughtId,
      required String exercise,
      required String answers,
      required int createdAt,
      required int updatedAt,
    });
typedef $$ExerciseRecordsTableUpdateCompanionBuilder =
    ExerciseRecordsCompanion Function({
      Value<int> id,
      Value<int> thoughtId,
      Value<String> exercise,
      Value<String> answers,
      Value<int> createdAt,
      Value<int> updatedAt,
    });

final class $$ExerciseRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ExerciseRecordsTable, ExerciseRecord> {
  $$ExerciseRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ThoughtsTable _thoughtIdTable(_$AppDatabase db) =>
      db.thoughts.createAlias('exercise_records__thought_id__thoughts__id');

  $$ThoughtsTableProcessedTableManager get thoughtId {
    final $_column = $_itemColumn<int>('thought_id')!;

    final manager = $$ThoughtsTableTableManager(
      $_db,
      $_db.thoughts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_thoughtIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExerciseRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseRecordsTable> {
  $$ExerciseRecordsTableFilterComposer({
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

  ColumnFilters<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ThoughtsTableFilterComposer get thoughtId {
    final $$ThoughtsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.thoughtId,
      referencedTable: $db.thoughts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThoughtsTableFilterComposer(
            $db: $db,
            $table: $db.thoughts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseRecordsTable> {
  $$ExerciseRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ThoughtsTableOrderingComposer get thoughtId {
    final $$ThoughtsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.thoughtId,
      referencedTable: $db.thoughts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThoughtsTableOrderingComposer(
            $db: $db,
            $table: $db.thoughts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseRecordsTable> {
  $$ExerciseRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumn<String> get answers =>
      $composableBuilder(column: $table.answers, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ThoughtsTableAnnotationComposer get thoughtId {
    final $$ThoughtsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.thoughtId,
      referencedTable: $db.thoughts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThoughtsTableAnnotationComposer(
            $db: $db,
            $table: $db.thoughts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseRecordsTable,
          ExerciseRecord,
          $$ExerciseRecordsTableFilterComposer,
          $$ExerciseRecordsTableOrderingComposer,
          $$ExerciseRecordsTableAnnotationComposer,
          $$ExerciseRecordsTableCreateCompanionBuilder,
          $$ExerciseRecordsTableUpdateCompanionBuilder,
          (ExerciseRecord, $$ExerciseRecordsTableReferences),
          ExerciseRecord,
          PrefetchHooks Function({bool thoughtId})
        > {
  $$ExerciseRecordsTableTableManager(
    _$AppDatabase db,
    $ExerciseRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> thoughtId = const Value.absent(),
                Value<String> exercise = const Value.absent(),
                Value<String> answers = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => ExerciseRecordsCompanion(
                id: id,
                thoughtId: thoughtId,
                exercise: exercise,
                answers: answers,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int thoughtId,
                required String exercise,
                required String answers,
                required int createdAt,
                required int updatedAt,
              }) => ExerciseRecordsCompanion.insert(
                id: id,
                thoughtId: thoughtId,
                exercise: exercise,
                answers: answers,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseRecordsTable, ExerciseRecord>(table),
                  $$ExerciseRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({thoughtId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (thoughtId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.thoughtId,
                        referencedTable: $$ExerciseRecordsTableReferences
                            ._thoughtIdTable(db),
                        referencedColumn: $$ExerciseRecordsTableReferences
                            ._thoughtIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ExerciseRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseRecordsTable,
      ExerciseRecord,
      $$ExerciseRecordsTableFilterComposer,
      $$ExerciseRecordsTableOrderingComposer,
      $$ExerciseRecordsTableAnnotationComposer,
      $$ExerciseRecordsTableCreateCompanionBuilder,
      $$ExerciseRecordsTableUpdateCompanionBuilder,
      (ExerciseRecord, $$ExerciseRecordsTableReferences),
      ExerciseRecord,
      PrefetchHooks Function({bool thoughtId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ThoughtsTableTableManager get thoughts =>
      $$ThoughtsTableTableManager(_db, _db.thoughts);
  $$BeliefRatingsTableTableManager get beliefRatings =>
      $$BeliefRatingsTableTableManager(_db, _db.beliefRatings);
  $$ExerciseRecordsTableTableManager get exerciseRecords =>
      $$ExerciseRecordsTableTableManager(_db, _db.exerciseRecords);
}
