import 'package:material_ui/material_ui.dart';

enum PomodoroMode {
  focus('Focus', 25 * 60, Color(0xFF7C5CFC), Icons.center_focus_strong_rounded),
  shortBreak('Short Break', 5 * 60, Color(0xFF2DD4BF), Icons.coffee_rounded),
  longBreak('Long Break', 15 * 60, Color(0xFF38BDF8), Icons.self_improvement_rounded);

  const PomodoroMode(this.label, this.seconds, this.color, this.icon);

  final String label;
  final int seconds;
  final Color color;
  final IconData icon;
}

