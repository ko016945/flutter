import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/workout_models.dart';
import 'workout_persistence_stub.dart'
    if (dart.library.io) 'workout_persistence_io.dart';

/// Centralized state holder for daily routines, workout records, and settings.
class WorkoutStore extends ChangeNotifier {
  WorkoutStore({
    DateTime? initialDate,
    this.enablePersistence = false,
  }) : _activeDate = _normalizeDate(initialDate ?? DateTime.now()) {
    _routines = SampleWorkoutData.createDefaultRoutines();
    _records = SampleWorkoutData.createDefaultRecords();
    _sortRecords();
  }

  final bool enablePersistence;

  late Map<int, WorkoutRoutine> _routines;
  late List<WorkoutRecord> _records;
  DateTime _activeDate;
  int _defaultSets = 4;
  int _idSeed = 0;

  static DateTime _normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  DateTime get activeDate => _activeDate;
  int get activeWeekday => _activeDate.weekday;
  int get defaultSets => _defaultSets;

  WorkoutRoutine get activeRoutine =>
      _routines[activeWeekday] ??
      WorkoutRoutine(
        weekday: activeWeekday,
        categoryLabel: '자유 운동',
        exercises: const [],
      );

  List<WorkoutRoutine> get allRoutines {
    return [
      for (var day = DateTime.monday; day <= DateTime.sunday; day++)
        _routines[day] ??
            WorkoutRoutine(
              weekday: day,
              categoryLabel: '자유 운동',
              exercises: const [],
            ),
    ];
  }

  List<WorkoutRecord> get records => List.unmodifiable(_records);

  int get totalWorkouts => _records.length;

  int get totalRecordedSets =>
      _records.fold(0, (sum, record) => sum + record.totalSets);

  Map<String, int> get setsByBodyPart {
    final totals = <String, int>{};
    for (final record in _records) {
      totals[record.bodyPart] =
          (totals[record.bodyPart] ?? 0) + record.totalSets;
    }
    return totals;
  }

  /// Loads persisted routines and records from local storage when enabled.
  Future<void> initialize() async {
    if (!enablePersistence) return;
    final raw = await readWorkoutJson();
    if (raw == null || raw.isEmpty) return;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final rawRoutines = decoded['routines'] as List<dynamic>?;
      final rawRecords = decoded['records'] as List<dynamic>?;

      if (rawRoutines != null && rawRoutines.isNotEmpty) {
        final loadedRoutines = <int, WorkoutRoutine>{};
        for (final entry in rawRoutines.whereType<Map<String, dynamic>>()) {
          final routine = WorkoutRoutine.fromJson(entry);
          loadedRoutines[routine.weekday] = routine;
        }
        if (loadedRoutines.isNotEmpty) {
          _routines = {..._routines, ...loadedRoutines};
        }
      }

      if (rawRecords != null) {
        _records = rawRecords
            .whereType<Map<String, dynamic>>()
            .map(WorkoutRecord.fromJson)
            .toList();
        _sortRecords();
      }

      final savedDefaultSets = decoded['defaultSets'] as int?;
      if (savedDefaultSets != null && savedDefaultSets >= 1) {
        _defaultSets = savedDefaultSets;
      }

      notifyListeners();
    } catch (_) {
      // Keep default in-memory state if persisted data is malformed.
    }
  }

  Future<void> _persist() async {
    if (!enablePersistence) return;
    final payload = jsonEncode({
      'defaultSets': _defaultSets,
      'routines': allRoutines.map((r) => r.toJson()).toList(),
      'records': _records.map((r) => r.toJson()).toList(),
    });
    await writeWorkoutJson(payload);
  }

  void setActiveDate(DateTime date) {
    _activeDate = _normalizeDate(date);
    notifyListeners();
  }

  void setDefaultSets(int sets) {
    _defaultSets = sets.clamp(1, 30);
    notifyListeners();
    _persist();
  }

  /// Toggles completion state for an exercise in today's routine.
  void toggleTodayExerciseCompletion(int index) {
    final routine = activeRoutine;
    if (index < 0 || index >= routine.exercises.length) return;

    final updated = List<ExerciseItem>.from(routine.exercises);
    updated[index] = updated[index].copyWith(
      isCompleted: !updated[index].isCompleted,
    );
    _routines[routine.weekday] = routine.copyWith(exercises: updated);
    notifyListeners();
    _persist();
  }

  /// Copies another weekday's saved routine into the active weekday.
  void loadRoutineIntoActiveDay(int sourceWeekday) {
    final source = _routines[sourceWeekday];
    if (source == null) return;

    _routines[activeWeekday] = WorkoutRoutine(
      weekday: activeWeekday,
      categoryLabel: source.categoryLabel,
      exercises: source.exercises
          .map((e) => ExerciseItem(name: e.name, sets: e.sets))
          .toList(),
    );
    notifyListeners();
    _persist();
  }

  /// Saves edits to a specific weekday routine.
  void updateRoutine({
    required int weekday,
    required String categoryLabel,
    required List<ExerciseItem> exercises,
  }) {
    final trimmedCategory = categoryLabel.trim();
    _routines[weekday] = WorkoutRoutine(
      weekday: weekday,
      categoryLabel: trimmedCategory.isEmpty ? '자유 운동' : trimmedCategory,
      exercises: exercises,
    );
    notifyListeners();
    _persist();
  }

  /// Logs all exercises from the active routine as a workout record for [activeDate].
  void saveActiveRoutineAsRecord() {
    final routine = activeRoutine;
    if (routine.exercises.isEmpty) return;

    final bodyPart = _inferBodyPart(routine.categoryLabel);
    for (final exercise in routine.exercises) {
      _upsertExercise(
        date: _activeDate,
        bodyPart: bodyPart,
        exercise: ExerciseItem(name: exercise.name, sets: exercise.sets),
      );
    }
    _sortRecords();
    notifyListeners();
    _persist();
  }

  String _inferBodyPart(String categoryLabel) {
    for (final part in SampleWorkoutData.bodyParts) {
      if (categoryLabel.contains(part)) return part;
    }
    return SampleWorkoutData.bodyParts.first;
  }

  /// Adds a single exercise entry to [date] + [bodyPart], grouping with any matching session.
  void addRecord({
    required DateTime date,
    required String bodyPart,
    required String exerciseName,
    required int sets,
  }) {
    final normalizedDate = _normalizeDate(date);
    final trimmedName = exerciseName.trim();
    if (trimmedName.isEmpty) return;

    _upsertExercise(
      date: normalizedDate,
      bodyPart: bodyPart,
      exercise: ExerciseItem(name: trimmedName, sets: sets.clamp(1, 30)),
    );
    _sortRecords();
    notifyListeners();
    _persist();
  }

  void _upsertExercise({
    required DateTime date,
    required String bodyPart,
    required ExerciseItem exercise,
  }) {
    final existingIndex = _records.indexWhere(
      (r) =>
          r.date.year == date.year &&
          r.date.month == date.month &&
          r.date.day == date.day &&
          r.bodyPart == bodyPart,
    );

    if (existingIndex != -1) {
      final existing = _records[existingIndex];
      _records[existingIndex] = existing.copyWith(
        exercises: [...existing.exercises, exercise],
      );
      return;
    }

    _idSeed++;
    _records.insert(
      0,
      WorkoutRecord(
        id: 'rec-${date.millisecondsSinceEpoch}-$_idSeed',
        date: date,
        bodyPart: bodyPart,
        exercises: [exercise],
      ),
    );
  }

  /// Updates an existing workout record by ID.
  void updateRecord({
    required String id,
    required DateTime date,
    required String bodyPart,
    required List<ExerciseItem> exercises,
  }) {
    final index = _records.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final cleaned =
        exercises.where((e) => e.name.trim().isNotEmpty).toList();
    if (cleaned.isEmpty) {
      _records.removeAt(index);
    } else {
      _records[index] = _records[index].copyWith(
        date: _normalizeDate(date),
        bodyPart: bodyPart,
        exercises: cleaned,
      );
    }
    _sortRecords();
    notifyListeners();
    _persist();
  }

  /// Deletes a workout record by ID.
  void deleteRecord(String id) {
    _records.removeWhere((r) => r.id == id);
    notifyListeners();
    _persist();
  }

  /// Deletes a single exercise from a record, removing the record if empty.
  void deleteExerciseFromRecord(String recordId, int exerciseIndex) {
    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) return;

    final record = _records[index];
    if (exerciseIndex < 0 || exerciseIndex >= record.exercises.length) return;

    final updated = List<ExerciseItem>.from(record.exercises)
      ..removeAt(exerciseIndex);
    if (updated.isEmpty) {
      _records.removeAt(index);
    } else {
      _records[index] = record.copyWith(exercises: updated);
    }
    notifyListeners();
    _persist();
  }

  /// Restores sample routines and records.
  void resetToSampleData() {
    _routines = SampleWorkoutData.createDefaultRoutines();
    _records = SampleWorkoutData.createDefaultRecords();
    _defaultSets = 4;
    _sortRecords();
    notifyListeners();
    _persist();
  }

  void _sortRecords() {
    _records.sort((a, b) => b.date.compareTo(a.date));
  }
}
