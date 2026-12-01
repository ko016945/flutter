import 'package:flutter/material.dart';

import '../models/workout_models.dart';
import '../theme/app_theme.dart';

/// Shared page frame with a dark forest-green header and rounded body container.
class DarkHeaderPage extends StatelessWidget {
  const DarkHeaderPage({
    super.key,
    required this.title,
    required this.leadingIcon,
    required this.body,
    this.onLeadingPressed,
    this.onSettingsPressed,
  });

  final String title;
  final IconData leadingIcon;
  final Widget body;
  final VoidCallback? onLeadingPressed;
  final VoidCallback? onSettingsPressed;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: onLeadingPressed,
                      icon: Icon(leadingIcon, color: Colors.white, size: 24),
                    ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onSettingsPressed,
                      icon: const Icon(
                        Icons.settings_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                clipBehavior: Clip.antiAlias,
                child: body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tinted card container with a mint header bar matching the routine & log cards.
class WorkoutSectionCard extends StatelessWidget {
  const WorkoutSectionCard({
    super.key,
    required this.headerIcon,
    required this.headerTitle,
    required this.child,
    this.trailing,
  });

  final IconData headerIcon;
  final String headerTitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.mintSurface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(headerIcon, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    headerTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Single row showing an exercise name, optional completion check, and set count.
class ExerciseRowTile extends StatelessWidget {
  const ExerciseRowTile({
    super.key,
    required this.exercise,
    this.leadingIcon,
    this.showCompletionState = false,
    this.onTap,
  });

  final ExerciseItem exercise;
  final IconData? leadingIcon;
  final bool showCompletionState;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final completed = showCompletionState && exercise.isCompleted;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          if (showCompletionState) ...[
            Icon(
              completed ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 20,
              color: completed ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
          ] else if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              exercise.name,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: completed
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
                decoration: completed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          Text(
            '${exercise.sets}세트',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: completed ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }
}

/// Reusable `- | value | +` set stepper control.
class SetStepperControl extends StatelessWidget {
  const SetStepperControl({
    super.key,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
    this.height = 46,
  });

  final int value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onDecrement,
            icon: const Icon(Icons.remove, size: 20, color: AppColors.primary),
          ),
          Expanded(
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: onIncrement,
            icon: const Icon(Icons.add, size: 20, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
