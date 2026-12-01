import 'package:flutter/material.dart';

import '../models/workout_models.dart';
import '../state/workout_store.dart';
import '../theme/app_theme.dart';
import '../widgets/workout_common_widgets.dart';

/// Tab 2: Form for adding a new workout log entry into [WorkoutStore].
class AddWorkoutScreen extends StatefulWidget {
  const AddWorkoutScreen({
    super.key,
    required this.store,
    required this.onBackPressed,
    required this.onRecordSaved,
  });

  final WorkoutStore store;
  final VoidCallback onBackPressed;
  final VoidCallback onRecordSaved;

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final TextEditingController _exerciseController =
      TextEditingController(text: '바벨로우');

  late DateTime _selectedDate;
  String _selectedBodyPart = SampleWorkoutData.bodyParts.first;
  late int _sets;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.store.activeDate;
    _sets = widget.store.defaultSets;
  }

  @override
  void dispose() {
    _exerciseController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      useRootNavigator: false,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submitRecord() {
    final exerciseName = _exerciseController.text.trim();
    if (exerciseName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('운동 종목을 입력해 주세요.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    widget.store.addRecord(
      date: _selectedDate,
      bodyPart: _selectedBodyPart,
      exerciseName: exerciseName,
      sets: _sets,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$exerciseName $_sets세트가 기록되었습니다.'),
        duration: const Duration(seconds: 2),
      ),
    );

    _exerciseController.clear();
    setState(() {
      _sets = widget.store.defaultSets;
    });
    widget.onRecordSaved();
  }

  @override
  Widget build(BuildContext context) {
    final suggestions =
        SampleWorkoutData.exerciseSuggestions[_selectedBodyPart] ?? const [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        leading: IconButton(
          onPressed: widget.onBackPressed,
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        ),
        title: const Text(
          '운동 기록 추가',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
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
              child: Column(
                children: [
                  _FormRow(
                    icon: Icons.calendar_today_outlined,
                    label: '운동 날짜',
                    control: _InputBox(
                      onTap: _pickDate,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatKoreanDate(_selectedDate),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.textPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _FormRow(
                    icon: Icons.fitness_center,
                    label: '운동 부위',
                    control: _InputBox(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedBodyPart,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.textPrimary,
                          ),
                          items: SampleWorkoutData.bodyParts
                              .map(
                                (part) => DropdownMenuItem(
                                  value: part,
                                  child: Text(
                                    part,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedBodyPart = value);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _FormRow(
                    icon: Icons.sports_gymnastics,
                    label: '운동 종목',
                    control: _InputBox(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: TextField(
                        controller: _exerciseController,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                          hintText: '운동 종목 입력',
                        ),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _FormRow(
                    icon: Icons.layers_outlined,
                    label: '세트 수',
                    control: SetStepperControl(
                      value: _sets,
                      onDecrement: () {
                        if (_sets > 1) {
                          setState(() => _sets--);
                        }
                      },
                      onIncrement: () {
                        if (_sets < 30) {
                          setState(() => _sets++);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final name in suggestions)
                    ActionChip(
                      label: Text(name),
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.border),
                      labelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                      onPressed: () {
                        _exerciseController.text = name;
                      },
                    ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _submitRecord,
              icon: const Icon(Icons.check, size: 22),
              label: const Text('기록 저장'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormRow extends StatelessWidget {
  const _FormRow({
    required this.icon,
    required this.label,
    required this.control,
  });

  final IconData icon;
  final String label;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: control),
        ],
      ),
    );
  }
}

class _InputBox extends StatelessWidget {
  const _InputBox({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.fieldFill,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
