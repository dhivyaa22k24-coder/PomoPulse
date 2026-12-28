import 'package:material_ui/material_ui.dart';

import '../models/pomodoro_mode.dart';
import '../services/pomodoro_service.dart';
import '../services/task_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/timer_ring.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({
    super.key,
    required this.pomodoro,
    required this.tasks,
    required this.onViewTasks,
  });

  final PomodoroService pomodoro;
  final TaskService tasks;
  final VoidCallback onViewTasks;

  @override
  Widget build(BuildContext context) {
    final mode = pomodoro.mode;
    final currentTask = tasks.currentTask;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 24),
            _ModeSelector(pomodoro: pomodoro),
            const SizedBox(height: 28),
            Center(
              child: TimerRing(
                progress: pomodoro.progress,
                color: mode.color,
                timeLabel: pomodoro.formattedTime,
                statusLabel: mode.label,
              ),
            ),
            const SizedBox(height: 28),
            _TimerControls(pomodoro: pomodoro),
            const SizedBox(height: 28),
            _CurrentTaskCard(
              taskTitle: currentTask?.title,
              onViewTasks: onViewTasks,
              accent: mode.color,
            ),
            const SizedBox(height: 16),
            _QuickStatsRow(pomodoro: pomodoro, tasks: tasks),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FocusFlow',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Stay focused. One session at a time.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({required this.pomodoro});

  final PomodoroService pomodoro;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: PomodoroMode.values.map((mode) {
          final selected = mode == pomodoro.mode;
          return Expanded(
            child: GestureDetector(
              onTap: () => pomodoro.selectMode(mode),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? mode.color.withValues(alpha: 0.16) : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      mode.icon,
                      size: 16,
                      color: selected ? mode.color : AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        mode.label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? mode.color : AppColors.textMuted,
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TimerControls extends StatelessWidget {
  const _TimerControls({required this.pomodoro});

  final PomodoroService pomodoro;

  @override
  Widget build(BuildContext context) {
    final color = pomodoro.mode.color;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _RoundActionButton(
          icon: Icons.refresh_rounded,
          onTap: pomodoro.reset,
          tooltip: 'Reset',
          background: AppColors.surface,
          foreground: AppColors.textSecondary,
        ),
        const SizedBox(width: 20),
        GestureDetector(
          onTap: pomodoro.toggleTimer,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              pomodoro.isRunning
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 38,
            ),
          ),
        ),
        const SizedBox(width: 20),
        _RoundActionButton(
          icon: Icons.skip_next_rounded,
          onTap: pomodoro.skip,
          tooltip: 'Skip',
          background: AppColors.surface,
          foreground: AppColors.textSecondary,
        ),
      ],
    );
  }
}

class _RoundActionButton extends StatelessWidget {
  const _RoundActionButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: CircleBorder(
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, color: foreground, size: 24),
          ),
        ),
      ),
    );
  }
}

class _CurrentTaskCard extends StatelessWidget {
  const _CurrentTaskCard({
    required this.taskTitle,
    required this.onViewTasks,
    required this.accent,
  });

  final String? taskTitle;
  final VoidCallback onViewTasks;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.track_changes_rounded, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CURRENT FOCUS',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  taskTitle ?? 'No active task. Pick one to focus on.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: taskTitle != null
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onViewTasks,
            style: TextButton.styleFrom(
              foregroundColor: accent,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            child: const Text('Tasks'),
          ),
        ],
      ),
    );
  }
}

class _QuickStatsRow extends StatelessWidget {
  const _QuickStatsRow({required this.pomodoro, required this.tasks});

  final PomodoroService pomodoro;
  final TaskService tasks;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MiniStat(
            icon: Icons.local_fire_department_rounded,
            iconColor: const Color(0xFFF59E0B),
            label: 'Sessions',
            value: '${pomodoro.completedFocusSessions}',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MiniStat(
            icon: Icons.schedule_rounded,
            iconColor: AppColors.accent,
            label: 'Focus time',
            value: pomodoro.focusTimeLabel,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MiniStat(
            icon: Icons.check_circle_rounded,
            iconColor: AppColors.success,
            label: 'Tasks done',
            value: '${tasks.completedCount}/${tasks.totalCount}',
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

