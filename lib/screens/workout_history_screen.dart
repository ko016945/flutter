import 'package:flutter/material.dart';

import '../models/workout_models.dart';
import '../state/workout_store.dart';
import '../theme/app_theme.dart';
import '../widgets/edit_record_sheet.dart';
import '../widgets/workout_common_widgets.dart';
import '../widgets/workout_dialogs.dart';

/// Tab 3: Workout log history with date-grouped & filtered all-records views.
class WorkoutHistoryScreen extends StatefulWidget {
  const WorkoutHistoryScreen({
    super.key,
    required this.store,
    required this.onNavigateToAdd,
  });

  final WorkoutStore store;
  final VoidCallback onNavigateToAdd;

  @override
  State<WorkoutHistoryScreen> createState() => _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends State<WorkoutHistoryScreen> {
  bool _showByDate = true;
  String _selectedBodyFilter = '전체';

  Future<void> _confirmDeleteRecord(
    BuildContext context,
    WorkoutRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('기록 삭제'),
          content: Text(
            '${record.dateLabel} (${record.bodyPart}) 기록을 삭제할까요?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('취소'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('삭제'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      widget.store.deleteRecord(record.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${record.dateLabel} 기록을 삭제했습니다.'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final records = widget.store.records;

        return DarkHeaderPage(
          title: '운동 기록',
          leadingIcon: Icons.bar_chart_rounded,
          onLeadingPressed: () => showStatsSheet(context, widget.store),
          onSettingsPressed: () => showSettingsSheet(context, widget.store),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                child: _HistorySegmentedControl(
                  showByDate: _showByDate,
                  onChanged: (byDate) => setState(() => _showByDate = byDate),
                ),
              ),
              Expanded(
                child: records.isEmpty
                    ? _EmptyHistoryState(onAddPressed: widget.onNavigateToAdd)
                    : _showByDate
                        ? _DateGroupedList(
                            records: records,
                            onEdit: (record) => showEditRecordSheet(
                              context,
                              widget.store,
                              record,
                            ),
                            onDelete: (record) =>
                                _confirmDeleteRecord(context, record),
                          )
                        : _AllRecordsList(
                            records: records,
                            selectedFilter: _selectedBodyFilter,
                            onFilterChanged: (filter) =>
                                setState(() => _selectedBodyFilter = filter),
                            onEditRecord: (record) => showEditRecordSheet(
                              context,
                              widget.store,
                              record,
                            ),
                            onDeleteExercise: (recordId, index) {
                              widget.store.deleteExerciseFromRecord(
                                recordId,
                                index,
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HistorySegmentedControl extends StatelessWidget {
  const _HistorySegmentedControl({
    required this.showByDate,
    required this.onChanged,
  });

  final bool showByDate;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.segmentedBg,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: '날짜별 기록',
              selected: showByDate,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: '전체 기록',
              selected: !showByDate,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _DateGroupedList extends StatelessWidget {
  const _DateGroupedList({
    required this.records,
    required this.onEdit,
    required this.onDelete,
  });

  final List<WorkoutRecord> records;
  final ValueChanged<WorkoutRecord> onEdit;
  final ValueChanged<WorkoutRecord> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
      itemCount: records.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final record = records[index];
        return WorkoutSectionCard(
          headerIcon: Icons.calendar_today_outlined,
          headerTitle: record.dateLabel,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => onEdit(record),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: () => onDelete(record),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.fitness_center,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      record.bodyPart,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.fieldFill,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < record.exercises.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.border,
                          ),
                        ExerciseRowTile(exercise: record.exercises[i]),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AllRecordsList extends StatelessWidget {
  const _AllRecordsList({
    required this.records,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.onEditRecord,
    required this.onDeleteExercise,
  });

  final List<WorkoutRecord> records;
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<WorkoutRecord> onEditRecord;
  final void Function(String recordId, int exerciseIndex) onDeleteExercise;

  @override
  Widget build(BuildContext context) {
    final filters = ['전체', ...SampleWorkoutData.bodyParts];
    final entries = [
      for (final record in records)
        if (selectedFilter == '전체' || record.bodyPart == selectedFilter)
          for (var i = 0; i < record.exercises.length; i++)
            (
              record: record,
              exerciseIndex: i,
              exercise: record.exercises[i],
            ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            itemCount: filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = filters[index];
              final selected = filter == selectedFilter;
              return ChoiceChip(
                label: Text(filter),
                selected: selected,
                showCheckmark: false,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surface,
                side: const BorderSide(color: AppColors.border),
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
                onSelected: (_) => onFilterChanged(filter),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: entries.isEmpty
              ? const Center(
                  child: Text(
                    '선택한 부위의 운동 기록이 없습니다.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = entries[index];
                    return InkWell(
                      onTap: () => onEditRecord(item.record),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.exercise.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.record.dateLabel} · ${item.record.bodyPart}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${item.exercise.sets}세트',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              onPressed: () => onDeleteExercise(
                                item.record.id,
                                item.exerciseIndex,
                              ),
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(4),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState({required this.onAddPressed});

  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.event_note_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            const Text(
              '저장된 운동 기록이 없습니다.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '오늘의 운동을 기록하고 성장 내역을 확인해 보세요.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 180,
              child: ElevatedButton.icon(
                onPressed: onAddPressed,
                icon: const Icon(Icons.add),
                label: const Text('기록 추가하기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
