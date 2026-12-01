import 'package:flutter/material.dart';

import '../models/workout_models.dart';
import '../state/workout_store.dart';
import '../theme/app_theme.dart';
import '../widgets/routine_manager_sheet.dart';
import '../widgets/workout_common_widgets.dart';
import '../widgets/workout_dialogs.dart';

/// Tab 1: Today's workout summary, completion tracking, and routine loader.
class TodayWorkoutScreen extends StatelessWidget {
  const TodayWorkoutScreen({
    super.key,
    required this.store,
    this.onNavigateToHistory,
  });

  final WorkoutStore store;
  final VoidCallback? onNavigateToHistory;

  Future<void> _showLoadRoutineSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: false,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              const SizedBox(height: 16),
              Text(
                '${store.activeRoutine.dayLabel}에 불러올 루틴 선택',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              for (final routine in store.allRoutines)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  leading: const Icon(
                    Icons.fitness_center,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    '${routine.dayLabel} · ${routine.categoryLabel}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    routine.exercises.isEmpty
                        ? '등록된 종목 없음'
                        : routine.exercises.map((e) => e.name).join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  onTap: () {
                    store.loadRoutineIntoActiveDay(routine.weekday);
                    Navigator.of(sheetContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${routine.dayLabel} 루틴(${routine.categoryLabel})을 불러왔습니다.',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _saveRoutineToHistory(BuildContext context, WorkoutRoutine routine) {
    if (routine.exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('저장할 운동 종목이 없습니다.')),
      );
      return;
    }

    store.saveActiveRoutineAsRecord();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${routine.categoryLabel} 루틴을 운동 기록에 저장했습니다.'),
        action: onNavigateToHistory == null
            ? null
            : SnackBarAction(
                label: '기록 보기',
                onPressed: onNavigateToHistory!,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final routine = store.activeRoutine;
        final completedCount =
            routine.exercises.where((e) => e.isCompleted).length;

        return DarkHeaderPage(
          title: '오늘의 운동',
          leadingIcon: Icons.calendar_today_outlined,
          onLeadingPressed: () => showWeekdayPickerSheet(context, store),
          onSettingsPressed: () => showSettingsSheet(context, store),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
            children: [
              _TodayHeroCard(
                dayLabel: routine.dayLabel,
                completedCount: completedCount,
                totalCount: routine.exercises.length,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${routine.dayLabel} 운동 루틴',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  _LoadRoutineChip(onTap: () => _showLoadRoutineSheet(context)),
                ],
              ),
              const SizedBox(height: 12),
              WorkoutSectionCard(
                headerIcon: Icons.fitness_center,
                headerTitle: routine.categoryLabel,
                trailing: routine.exercises.isEmpty
                    ? null
                    : TextButton.icon(
                        onPressed: () =>
                            _saveRoutineToHistory(context, routine),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.check_circle_outline, size: 16),
                        label: const Text(
                          '기록 저장',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                child: routine.exercises.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          '등록된 운동이 없습니다.\n아래 루틴 관리에서 운동을 추가해 보세요.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < routine.exercises.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.border,
                              ),
                            ExerciseRowTile(
                              exercise: routine.exercises[i],
                              leadingIcon: Icons.fitness_center,
                              showCompletionState: true,
                              onTap: () =>
                                  store.toggleTodayExerciseCompletion(i),
                            ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () => showRoutineManagerSheet(context, store),
                icon: const Icon(Icons.add, size: 22),
                label: const Text('루틴 관리'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TodayHeroCard extends StatelessWidget {
  const _TodayHeroCard({
    required this.dayLabel,
    required this.completedCount,
    required this.totalCount,
  });

  final String dayLabel;
  final int completedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, AppColors.mintSoft],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '오늘은',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dayLabel,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.15,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 4, bottom: 10),
                  width: 82,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.mintSurface,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Text(
                  totalCount > 0 && completedCount > 0
                      ? '오늘 운동 $completedCount / $totalCount 종목 완료!'
                      : '저장된 루틴으로\n오늘의 운동을 시작해 보세요!',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    fontWeight:
                        completedCount > 0 ? FontWeight.w600 : FontWeight.w400,
                    color: completedCount > 0
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.mintSurface.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Transform.rotate(
                angle: -0.45,
                child: const Icon(
                  Icons.fitness_center_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadRoutineChip extends StatelessWidget {
  const _LoadRoutineChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mintSurface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sync, size: 16, color: AppColors.primary),
              SizedBox(width: 4),
              Text(
                '루틴 불러오기',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
