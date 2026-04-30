import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../app_theme.dart';
import '../models.dart';
import '../common_widgets.dart';

// ─────────────────────────────────────────────
// POMODORO TIMER SCREEN
// ─────────────────────────────────────────────
class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({Key? key}) : super(key: key);

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen>
    with TickerProviderStateMixin {
  static const int _focusMins = 25;
  static const int _shortBreakMins = 5;
  static const int _longBreakMins = 15;

  int _currentMode = 0; // 0=focus, 1=short, 2=long
  int _secondsLeft = _focusMins * 60;
  bool _isRunning = false;
  int _sessionsCompleted = 0;
  int _totalFocusMinutes = 47; // example stat
  String? _selectedTask;
  Timer? _timer;
  late AnimationController _pulseController;

  final List<Map<String, dynamic>> _modes = [
    {'label': 'Focus', 'mins': _focusMins, 'color': null},
    {'label': 'Short Break', 'mins': _shortBreakMins, 'color': null},
    {'label': 'Long Break', 'mins': _longBreakMins, 'color': null},
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Color get _modeColor {
    switch (_currentMode) {
      case 0:
        return AppColors.primary;
      case 1:
        return AppColors.success;
      case 2:
        return AppColors.secondary;
      default:
        return AppColors.primary;
    }
  }

  int get _totalSeconds {
    final mins = (_modes[_currentMode]['mins'] as int);
    return mins * 60;
  }

  double get _progress => _secondsLeft / _totalSeconds;

  String get _timeDisplay {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_secondsLeft <= 0) {
          t.cancel();
          setState(() {
            _isRunning = false;
            if (_currentMode == 0) _sessionsCompleted++;
          });
          _onTimerComplete();
        } else {
          setState(() => _secondsLeft--);
        }
      });
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _secondsLeft = _totalSeconds;
    });
  }

  void _switchMode(int mode) {
    _timer?.cancel();
    setState(() {
      _currentMode = mode;
      _isRunning = false;
      _secondsLeft = (_modes[mode]['mins'] as int) * 60;
    });
  }

  void _onTimerComplete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
            _currentMode == 0 ? '🎉 Focus Complete!' : '⏰ Break Over!',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(
          _currentMode == 0
              ? 'Great work! You completed a 25-minute focus session. Take a short break.'
              : 'Break time is over. Ready to focus again?',
          style: GoogleFonts.inter(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _switchMode(_currentMode == 0 ? 1 : 0);
            },
            child: Text(_currentMode == 0 ? 'Take Break' : 'Start Focus',
                style: GoogleFonts.inter(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _modeColor.withOpacity(0.05),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Pomodoro Timer',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: AppColors.textPrimary)),
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined,
                color: AppColors.textSecondary),
            onPressed: () => _showSettingsSheet(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 8),

              // Mode Selector
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Row(
                  children: _modes.asMap().entries.map((e) {
                    final selected = _currentMode == e.key;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => _switchMode(e.key),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected ? _modeColor : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            e.value['label'] as String,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                                color: selected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                fontSize: 13),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 40),

              // Timer Circle
              AnimatedBuilder(
                animation: _pulseController,
                builder: (ctx, child) {
                  return Transform.scale(
                    scale: _isRunning
                        ? 1.0 + _pulseController.value * 0.02
                        : 1.0,
                    child: child,
                  );
                },
                child: CircularPercentIndicator(
                  radius: 130,
                  lineWidth: 12,
                  percent: _progress.clamp(0.0, 1.0),
                  progressColor: _modeColor,
                  backgroundColor: _modeColor.withOpacity(0.15),
                  circularStrokeCap: CircularStrokeCap.round,
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_selectedTask != null)
                        Text(
                          _selectedTask!,
                          style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      Text(
                        _timeDisplay,
                        style: GoogleFonts.poppins(
                            fontSize: 52,
                            fontWeight: FontWeight.w700,
                            color: _modeColor,
                            letterSpacing: -2),
                      ),
                      Text(
                        _modes[_currentMode]['label'] as String,
                        style: GoogleFonts.inter(
                            fontSize: 14,
                            color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _controlBtn(Icons.replay_rounded, AppColors.textSecondary,
                      _reset, 52),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: _toggleTimer,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _modeColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: _modeColor.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8))
                        ],
                      ),
                      child: Icon(
                        _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  _controlBtn(Icons.skip_next_rounded,
                      AppColors.textSecondary, () {
                    _timer?.cancel();
                    _switchMode((_currentMode + 1) % 3);
                  }, 52),
                ],
              ),
              const SizedBox(height: 32),

              // Session Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _sessionsCompleted;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: filled ? _modeColor : _modeColor.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 6),
              Text('$_sessionsCompleted / 4 sessions',
                  style: GoogleFonts.inter(
                      color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 32),

              // Task Selector
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Focus Task',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 12),
                    ...SampleData.assignments
                        .where((a) => !a.isCompleted)
                        .take(4)
                        .map((a) {
                      final selected = _selectedTask == a.title;
                      return GestureDetector(
                        onTap: () => setState(() =>
                            _selectedTask = selected ? null : a.title),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? _modeColor.withOpacity(0.1)
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: selected
                                    ? _modeColor
                                    : AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                  selected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  color: selected
                                      ? _modeColor
                                      : AppColors.textSecondary,
                                  size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(a.title,
                                    style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: selected
                                            ? FontWeight.w600
                                            : FontWeight.w400)),
                              ),
                              PriorityBadge(priority: a.priority),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Today Stats
              Row(
                children: [
                  Expanded(
                    child: _statCard('Today', '$_sessionsCompleted', 'sessions',
                        Icons.timer_outlined, _modeColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                        'Total',
                        '$_totalFocusMinutes',
                        'minutes',
                        Icons.local_fire_department_outlined,
                        AppColors.accent),
                  ),
                ],
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _controlBtn(
          IconData icon, Color color, VoidCallback onTap, double size) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Icon(icon, color: color, size: size * 0.4),
        ),
      );

  Widget _statCard(String label, String value, String unit, IconData icon,
          Color color) =>
      AppCard(
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.inter(
                        fontSize: 11, color: AppColors.textSecondary)),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: color),
                      ),
                      TextSpan(
                        text: ' $unit',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 20),
            Text('Timer Settings',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700, fontSize: 18)),
            const SizedBox(height: 16),
            _settingRow('Focus Duration', '25 minutes'),
            _settingRow('Short Break', '5 minutes'),
            _settingRow('Long Break', '15 minutes'),
            _settingRow('Sessions until Long Break', '4'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _settingRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.inter(fontSize: 14)),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border)),
              child: Text(value,
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────
// STUDY HABIT TRACKER SCREEN
// ─────────────────────────────────────────────
class StudyHabitScreen extends StatefulWidget {
  const StudyHabitScreen({Key? key}) : super(key: key);

  @override
  State<StudyHabitScreen> createState() => _StudyHabitScreenState();
}

class _StudyHabitScreenState extends State<StudyHabitScreen> {
  late List<StudyHabit> _habits;

  @override
  void initState() {
    super.initState();
    _habits = List.from(SampleData.habits);
  }

  double get _completionRate {
    if (_habits.isEmpty) return 0;
    final done = _habits.where((h) => h.completedToday).length;
    return done / _habits.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Study Habits',
        showBack: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showAddHabitSheet(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Today Progress Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8))
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Today's Progress",
                            style: GoogleFonts.inter(
                                color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(
                          '${(_completionRate * 100).toInt()}%',
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _completionRate,
                            backgroundColor:
                                Colors.white.withOpacity(0.3),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                            '${_habits.where((h) => h.completedToday).length} of ${_habits.length} habits done',
                            style: GoogleFonts.inter(
                                color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    children: [
                      _streakBadge(
                          '🔥', '12', 'Day Streak'),
                      const SizedBox(height: 12),
                      _streakBadge('⭐', '89', 'Best Day %'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Weekly Heatmap
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Weekly Activity',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                        .asMap()
                        .entries
                        .map((e) {
                      final intensities = [1.0, 0.8, 1.0, 0.6, 0.9, 0.4, 0.0];
                      final isToday = e.key == 4; // Friday = today
                      return Column(
                        children: [
                          Text(e.value,
                              style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: AppColors.textSecondary)),
                          const SizedBox(height: 6),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.primary
                                  .withOpacity(intensities[e.key] * 0.8 + 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: isToday
                                  ? Border.all(
                                      color: AppColors.accent, width: 2)
                                  : null,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Habits List
            SectionHeader(
                title: "Today's Habits (${_habits.length})",
                actionText: ''),
            const SizedBox(height: 8),
            ..._habits.asMap().entries.map((entry) {
              final i = entry.key;
              final habit = entry.value;
              return _HabitTile(
                habit: habit,
                onToggle: () {
                  setState(() {
                    _habits[i] = StudyHabit(
                      id: habit.id,
                      name: habit.name,
                      icon: habit.icon,
                      targetMinutes: habit.targetMinutes,
                      completedToday: !habit.completedToday,
                      currentStreak: habit.currentStreak,
                      color: habit.color,
                      weeklyCompletion: habit.weeklyCompletion,
                    );
                  });
                },
              );
            }),

            const SizedBox(height: 20),

            // Stats Row
            Row(
              children: [
                Expanded(
                    child: StatCard(
                        title: 'Total Hours',
                        value: '284h',
                        icon: Icons.schedule_outlined,
                        color: AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(
                    child: StatCard(
                        title: 'Best Streak',
                        value: '21d',
                        icon: Icons.local_fire_department_outlined,
                        color: AppColors.accent)),
              ],
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _streakBadge(String emoji, String value, String label) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            Text(value,
                style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16)),
            Text(label,
                style: GoogleFonts.inter(
                    color: Colors.white70, fontSize: 10)),
          ],
        ),
      );

  void _showAddHabitSheet() {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 20),
              Text('Add New Habit',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700, fontSize: 18)),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'e.g. Read Textbook for 30 mins',
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (controller.text.trim().isEmpty) return;
                    setState(() {
                      _habits.add(StudyHabit(
                        id: 'h_${DateTime.now().millisecondsSinceEpoch}',
                        name: controller.text.trim(),
                        icon: '📚',
                        targetMinutes: 30,
                        completedToday: false,
                        currentStreak: 0,
                        color: AppColors.primary,
                        weeklyCompletion: List.filled(7, false),
                      ));
                    });
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text('Add Habit',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  final StudyHabit habit;
  final VoidCallback onToggle;

  const _HabitTile({required this.habit, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          // Emoji Icon
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: habit.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(
              child: Text(habit.icon,
                  style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(habit.name,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        decoration: habit.completedToday
                            ? TextDecoration.lineThrough
                            : null,
                        color: habit.completedToday
                            ? AppColors.textSecondary
                            : AppColors.textPrimary)),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.local_fire_department_outlined,
                        size: 13, color: AppColors.accent),
                    const SizedBox(width: 3),
                    Text('${habit.currentStreak} day streak',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary)),
                    const SizedBox(width: 10),
                    Icon(Icons.schedule_outlined,
                        size: 13, color: AppColors.textSecondary),
                    const SizedBox(width: 3),
                    Text('${habit.targetMinutes} min/day',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: habit.completedToday
                    ? AppColors.success
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                    color: habit.completedToday
                        ? AppColors.success
                        : AppColors.border,
                    width: 2),
              ),
              child: habit.completedToday
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
