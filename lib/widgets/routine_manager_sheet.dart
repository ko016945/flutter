import 'package:flutter/material.dart';

import '../models/workout_models.dart';
import '../state/workout_store.dart';
import '../theme/app_theme.dart';
import 'workout_common_widgets.dart';

/// Opens a modal sheet for editing weekday workout routines.
Future<void> showRoutineManagerSheet(
  BuildContext context,
  WorkoutStore store,
) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: false,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => _RoutineManagerSheet(store: store),
  );
}

class _RoutineManagerSheet extends StatefulWidget {
  const _RoutineManagerSheet({required this.store});

  final WorkoutStore store;

  @override
  State<_RoutineManagerSheet> createState() => _RoutineManagerSheetState();
}

class _RoutineManagerSheetState extends State<_RoutineManagerSheet> {
  late int _selectedWeekday;
  late TextEditingController _categoryController;
  final TextEditingController _newExerciseController = TextEditingController();
  late int _newExerciseSets;
  late List<ExerciseItem> _exercises;

  @override
  void initState() {
    super.initState();
    _selectedWeekday = widget.store.activeWeekday;
    _newExerciseSets = widget.store.defaultSets;
    _categoryController = TextEditingController();
    _loadWeekday(_selectedWeekday);
  }

  void _loadWeekday(int weekday) {
    final routine = widget.store.allRoutines.firstWhere(
      (r) => r.weekday == weekday,
      orElse: () => WorkoutRoutine(
        weekday: weekday,
        categoryLabel: '자유 운동',
        exercises: const [],
      ),
    );
    _selectedWeekday = weekday;
    _categoryController.text = routine.categoryLabel;
    _exercises = List<ExerciseItem>.from(routine.exercises);
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _newExerciseController.dispose();
    super.dispose();
  }

  void _addExercise() {
    final name = _newExerciseController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('추가할 운동 종목 이름을 입력해 주세요.'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    setState(() {
      _exercises.add(ExerciseItem(name: name, sets: _newExerciseSets));
      _newExerciseController.clear();
      _newExerciseSets = widget.store.defaultSets;
    });
  }

  void _saveRoutine() {
    widget.store.updateRoutine(
      weekday: _selectedWeekday,
      categoryLabel: _categoryController.text,
      exercises: _exercises,
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${weekdayLabel(_selectedWeekday)} 루틴이 저장되었습니다.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const shortDays = ['월', '화', '수', '목', '금', '토', '일'];
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SizedBox(
        height: 620,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    '루틴 관리',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var day = 1; day <= 7; day++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ChoiceChip(
                        label: Text(shortDays[day - 1]),
                        selected: _selectedWeekday == day,
                        showCheckmark: false,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.fieldFill,
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _selectedWeekday == day
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                        side: const BorderSide(color: AppColors.border),
                        padding: EdgeInsets.zero,
                        onSelected: (_) => setState(() => _loadWeekday(day)),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _categoryController,
              decoration: InputDecoration(
                labelText: '${weekdayLabel(_selectedWeekday)} 루틴 부위/제목',
                filled: true,
                fillColor: AppColors.fieldFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _exercises.isEmpty
                  ? const Center(
                      child: Text(
                        '등록된 운동이 없습니다. 아래에서 종목을 추가해 보세요.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _exercises.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = _exercises[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.fieldFill,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 124,
                                child: SetStepperControl(
                                  height: 38,
                                  value: item.sets,
                                  onDecrement: () {
                                    if (item.sets <= 1) return;
                                    setState(() {
                                      _exercises[index] = item.copyWith(
                                        sets: item.sets - 1,
                                      );
                                    });
                                  },
                                  onIncrement: () {
                                    setState(() {
                                      _exercises[index] = item.copyWith(
                                        sets: item.sets + 1,
                                      );
                                    });
                                  },
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    setState(() => _exercises.removeAt(index)),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newExerciseController,
                    decoration: InputDecoration(
                      hintText: '새 운동 종목 입력',
                      filled: true,
                      fillColor: AppColors.fieldFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 112,
                  child: SetStepperControl(
                    height: 44,
                    value: _newExerciseSets,
                    onDecrement: () {
                      if (_newExerciseSets > 1) {
                        setState(() => _newExerciseSets--);
                      }
                    },
                    onIncrement: () => setState(() => _newExerciseSets++),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filled(
                  onPressed: _addExercise,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.mintSurface,
                    foregroundColor: AppColors.primary,
                  ),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: _saveRoutine,
              child: const Text('루틴 저장'),
            ),
          ],
        ),
      ),
    );
  }
}
