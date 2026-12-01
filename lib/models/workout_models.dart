/// Formats a [DateTime] as `YYYY.MM.DD (요일)`.
String formatKoreanDate(DateTime date) {
  const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  final weekday = weekdays[date.weekday - 1];
  return '${date.year}.$month.$day ($weekday)';
}

/// Returns the Korean weekday label (`월요일`..`일요일`) for `1..7`.
String weekdayLabel(int weekday) {
  const labels = [
    '월요일',
    '화요일',
    '수요일',
    '목요일',
    '금요일',
    '토요일',
    '일요일',
  ];
  return labels[(weekday - 1).clamp(0, 6)];
}

/// Represents a single exercise entry with its set count and completion state.
class ExerciseItem {
  const ExerciseItem({
    required this.name,
    required this.sets,
    this.isCompleted = false,
  });

  final String name;
  final int sets;
  final bool isCompleted;

  ExerciseItem copyWith({
    String? name,
    int? sets,
    bool? isCompleted,
  }) {
    return ExerciseItem(
      name: name ?? this.name,
      sets: sets ?? this.sets,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'sets': sets,
        'isCompleted': isCompleted,
      };

  factory ExerciseItem.fromJson(Map<String, dynamic> json) {
    return ExerciseItem(
      name: json['name'] as String? ?? '',
      sets: json['sets'] as int? ?? 1,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

/// Represents a daily workout routine grouped by weekday and body part.
class WorkoutRoutine {
  const WorkoutRoutine({
    required this.weekday,
    required this.categoryLabel,
    required this.exercises,
  });

  /// ISO weekday (`1` = Monday .. `7` = Sunday).
  final int weekday;
  final String categoryLabel;
  final List<ExerciseItem> exercises;

  String get dayLabel => weekdayLabel(weekday);

  WorkoutRoutine copyWith({
    int? weekday,
    String? categoryLabel,
    List<ExerciseItem>? exercises,
  }) {
    return WorkoutRoutine(
      weekday: weekday ?? this.weekday,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      exercises: exercises ?? this.exercises,
    );
  }

  Map<String, dynamic> toJson() => {
        'weekday': weekday,
        'categoryLabel': categoryLabel,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory WorkoutRoutine.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'] as List<dynamic>? ?? const [];
    return WorkoutRoutine(
      weekday: json['weekday'] as int? ?? DateTime.tuesday,
      categoryLabel: json['categoryLabel'] as String? ?? '상체 (등)',
      exercises: rawExercises
          .whereType<Map<String, dynamic>>()
          .map(ExerciseItem.fromJson)
          .toList(),
    );
  }
}

/// Represents a saved workout session for a specific date and body part.
class WorkoutRecord {
  const WorkoutRecord({
    required this.id,
    required this.date,
    required this.bodyPart,
    required this.exercises,
  });

  final String id;
  final DateTime date;
  final String bodyPart;
  final List<ExerciseItem> exercises;

  String get dateLabel => formatKoreanDate(date);

  int get totalSets => exercises.fold(0, (sum, item) => sum + item.sets);

  WorkoutRecord copyWith({
    String? id,
    DateTime? date,
    String? bodyPart,
    List<ExerciseItem>? exercises,
  }) {
    return WorkoutRecord(
      id: id ?? this.id,
      date: date ?? this.date,
      bodyPart: bodyPart ?? this.bodyPart,
      exercises: exercises ?? this.exercises,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'bodyPart': bodyPart,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory WorkoutRecord.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'] as List<dynamic>? ?? const [];
    final parsedDate = DateTime.tryParse(json['date'] as String? ?? '') ??
        DateTime(2026, 11, 3);
    return WorkoutRecord(
      id: json['id'] as String? ?? '',
      date: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      bodyPart: json['bodyPart'] as String? ?? '등',
      exercises: rawExercises
          .whereType<Map<String, dynamic>>()
          .map(ExerciseItem.fromJson)
          .toList(),
    );
  }
}

/// Default sample data and exercise presets.
abstract final class SampleWorkoutData {
  static const List<String> bodyParts = [
    '등',
    '가슴',
    '하체',
    '어깨',
    '팔',
    '코어',
  ];

  static const Map<String, List<String>> exerciseSuggestions = {
    '등': ['풀업', '바벨로우', '랫풀다운', '시티드로우', '데드리프트'],
    '가슴': ['벤치프레스', '인클라인 프레스', '케이블 플라이', '딥스', '덤벨 플라이'],
    '하체': ['스쿼트', '레그프레스', '레그컬', '런지', '카프레이즈'],
    '어깨': ['오버헤드 프레스', '사이드 레터럴 레이즈', '페이스풀', '덤벨 숄더프레스'],
    '팔': ['바벨 컬', '해머 컬', '트라이셉스 푸시다운', '오버헤드 익스텐션'],
    '코어': ['행잉 레그레이즈', '플랭크', '케이블 크런치', '러시안 트위스트'],
  };

  static Map<int, WorkoutRoutine> createDefaultRoutines() => {
        DateTime.monday: const WorkoutRoutine(
          weekday: DateTime.monday,
          categoryLabel: '상체 (가슴)',
          exercises: [
            ExerciseItem(name: '벤치프레스', sets: 4),
            ExerciseItem(name: '인클라인 프레스', sets: 3),
            ExerciseItem(name: '케이블 플라이', sets: 3),
            ExerciseItem(name: '딥스', sets: 3),
          ],
        ),
        DateTime.tuesday: const WorkoutRoutine(
          weekday: DateTime.tuesday,
          categoryLabel: '상체 (등)',
          exercises: [
            ExerciseItem(name: '풀업', sets: 4),
            ExerciseItem(name: '바벨로우', sets: 4),
            ExerciseItem(name: '랫풀다운', sets: 3),
            ExerciseItem(name: '시티드로우', sets: 3),
          ],
        ),
        DateTime.wednesday: const WorkoutRoutine(
          weekday: DateTime.wednesday,
          categoryLabel: '하체',
          exercises: [
            ExerciseItem(name: '스쿼트', sets: 4),
            ExerciseItem(name: '레그프레스', sets: 4),
            ExerciseItem(name: '레그컬', sets: 3),
            ExerciseItem(name: '카프레이즈', sets: 3),
          ],
        ),
        DateTime.thursday: const WorkoutRoutine(
          weekday: DateTime.thursday,
          categoryLabel: '상체 (어깨)',
          exercises: [
            ExerciseItem(name: '오버헤드 프레스', sets: 4),
            ExerciseItem(name: '사이드 레터럴 레이즈', sets: 4),
            ExerciseItem(name: '페이스풀', sets: 3),
          ],
        ),
        DateTime.friday: const WorkoutRoutine(
          weekday: DateTime.friday,
          categoryLabel: '팔 · 코어',
          exercises: [
            ExerciseItem(name: '바벨 컬', sets: 3),
            ExerciseItem(name: '트라이셉스 푸시다운', sets: 3),
            ExerciseItem(name: '행잉 레그레이즈', sets: 3),
          ],
        ),
        DateTime.saturday: const WorkoutRoutine(
          weekday: DateTime.saturday,
          categoryLabel: '전신 보강',
          exercises: [
            ExerciseItem(name: '데드리프트', sets: 3),
            ExerciseItem(name: '덤벨 숄더프레스', sets: 3),
            ExerciseItem(name: '플랭크', sets: 3),
          ],
        ),
        DateTime.sunday: const WorkoutRoutine(
          weekday: DateTime.sunday,
          categoryLabel: '회복 · 코어',
          exercises: [
            ExerciseItem(name: '플랭크', sets: 3),
            ExerciseItem(name: '케이블 크런치', sets: 3),
          ],
        ),
      };

  static List<WorkoutRecord> createDefaultRecords() => [
        WorkoutRecord(
          id: 'rec-20261103-back',
          date: DateTime(2026, 11, 3),
          bodyPart: '등',
          exercises: const [
            ExerciseItem(name: '바벨로우', sets: 4),
            ExerciseItem(name: '랫풀다운', sets: 3),
            ExerciseItem(name: '시티드로우', sets: 3),
          ],
        ),
        WorkoutRecord(
          id: 'rec-20261101-chest',
          date: DateTime(2026, 11, 1),
          bodyPart: '가슴',
          exercises: const [
            ExerciseItem(name: '벤치프레스', sets: 4),
            ExerciseItem(name: '인클라인 프레스', sets: 3),
            ExerciseItem(name: '케이블 플라이', sets: 3),
          ],
        ),
      ];
}
