import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../app_theme.dart';
import '../common_widgets.dart';
import '../models.dart';
import '../shared/models/subject_model.dart';
import '../shared/models/assignment_model.dart';
import '../features/subjects/presentation/providers/subjects_provider.dart';
import '../features/assignments/presentation/providers/assignments_provider.dart';
import '../features/gpa/presentation/providers/gpa_provider.dart';
import '../features/auth/presentation/providers/auth_provider.dart';

// ══════════════════════════════════════════════════════════════
//                     DASHBOARD SCREEN
// ══════════════════════════════════════════════════════════════
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  /// Returns subjects that have a class today based on schedule day names
  List<SubjectModel> _todaySubjects(List<SubjectModel> subjects) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = days[DateTime.now().weekday - 1];
    return subjects
        .where((s) => s.schedule.any((slot) => slot.startsWith(today)))
        .toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider).valueOrNull;
    final subjectsAsync = ref.watch(subjectsStreamProvider);
    final assignmentsAsync = ref.watch(assignmentsStreamProvider);
    final cgpaAsync = ref.watch(cgpaStreamProvider);

    final subjects = subjectsAsync.valueOrNull ?? [];
    final allAssignments = assignmentsAsync.valueOrNull ?? [];
    final pending = allAssignments
        .where((a) => !a.isCompleted)
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final todaySubjects = _todaySubjects(subjects);
    final cgpa = cgpaAsync.valueOrNull ?? 0.0;
    final userName = authState?.name ?? 'Student';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Header ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A3070), Color(0xFF1F3C88)],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$_greeting,',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.75),
                                ),
                              ),
                              Text(
                                '$userName 👋',
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const NotificationsScreen()),
                                ),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                      Icons.notifications_outlined,
                                      color: Colors.white,
                                      size: 22),
                                ),
                              ),
                              const SizedBox(width: 8),
                              AvatarWidget(
                                name: userName,
                                size: 40,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Stats row — real data
                      Row(
                        children: [
                          _QuickStat(
                            label: 'CGPA',
                            value: cgpa == 0.0 ? '--' : cgpa.toStringAsFixed(2),
                            icon: Icons.star_rounded,
                          ),
                          const SizedBox(width: 10),
                          _QuickStat(
                            label: 'Subjects',
                            value: '${subjects.length}',
                            icon: Icons.book_rounded,
                          ),
                          const SizedBox(width: 10),
                          _QuickStat(
                            label: 'Pending',
                            value: '${pending.length}',
                            icon: Icons.assignment_late_rounded,
                          ),
                          const SizedBox(width: 10),
                          _QuickStat(
                            label: 'Today',
                            value: '${todaySubjects.length} cls',
                            icon: Icons.today_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SyncStatusBar(isSynced: true, lastSynced: 'just now'),
          ),
          // ── Body ────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Today's Schedule — from real subjects
                SectionHeader(
                  title: "Today's Schedule",
                  actionLabel: 'Full Calendar',
                  onAction: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const CalendarScreen())),
                ),
                const SizedBox(height: 12),
                todaySubjects.isEmpty
                    ? AppCard(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text('No classes today 🎉',
                                style: GoogleFonts.inter(
                                    color: AppColors.textSecondary)),
                          ),
                        ),
                      )
                    : _TodayScheduleFromData(subjects: todaySubjects),
                const SizedBox(height: 20),

                // Upcoming Deadlines — from real assignments
                SectionHeader(
                  title: 'Upcoming Deadlines',
                  actionLabel: 'View All',
                  onAction: () {},
                ),
                const SizedBox(height: 12),
                pending.isEmpty
                    ? AppCard(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text('No pending assignments 🎉',
                                style: GoogleFonts.inter(
                                    color: AppColors.textSecondary)),
                          ),
                        ),
                      )
                    : Column(
                        children: pending
                            .take(3)
                            .map((a) => Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 10),
                                  child: _DeadlineCardNew(assignment: a),
                                ))
                            .toList(),
                      ),
                const SizedBox(height: 20),

                // Subject Progress — from real subjects
                SectionHeader(
                  title: 'Subject Progress',
                  actionLabel: 'All Subjects',
                  onAction: () {},
                ),
                const SizedBox(height: 12),
                subjects.isEmpty
                    ? AppCard(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                                'Add subjects to see progress here',
                                style: GoogleFonts.inter(
                                    color: AppColors.textSecondary)),
                          ),
                        ),
                      )
                    : _SubjectProgressFromData(subjects: subjects),
                const SizedBox(height: 20),

                // Quick Actions
                const SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 12),
                _QuickActionsGrid(context: context),
                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _QuickStat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GpaCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'GPA Overview',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Fall 2023',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Circular GPA
              CircularPercentIndicator(
                radius: 48,
                lineWidth: 8,
                percent: 3.8 / 4.0,
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '3.8',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      'CGPA',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                progressColor: AppColors.primary,
                backgroundColor: AppColors.divider,
                circularStrokeCap: CircularStrokeCap.round,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    _GpaStat(label: 'Current Semester', value: '3.96', color: AppColors.secondary),
                    const SizedBox(height: 10),
                    _GpaStat(label: 'Previous Semester', value: '3.78', color: AppColors.warning),
                    const SizedBox(height: 10),
                    _GpaStat(label: 'Target GPA', value: '3.90', color: AppColors.accent),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GpaStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _GpaStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

// ── Real-data schedule widget ─────────────────────────────────
class _TodayScheduleFromData extends StatelessWidget {
  final List<SubjectModel> subjects;
  const _TodayScheduleFromData({required this.subjects});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: subjects.asMap().entries.map((entry) {
          final s = entry.value;
          final isLast = entry.key == subjects.length - 1;
          final slot = s.schedule.isNotEmpty ? s.schedule.first : '';
          final time = slot.contains(' ') ? slot.substring(4) : slot;
          return Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: s.color, shape: BoxShape.circle),
                  ),
                  if (!isLast)
                    Container(width: 1, height: 36, color: AppColors.divider),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name,
                              style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary)),
                          Text('$time  •  ${s.room}',
                              style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: s.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          entry.key == 0 ? 'Now' : 'Upcoming',
                          style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: s.color),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ── Real-data deadline card ───────────────────────────────────
class _DeadlineCardNew extends StatelessWidget {
  final AssignmentModel assignment;
  const _DeadlineCardNew({required this.assignment});

  String get _dueLabel {
    final diff = assignment.dueDate.difference(DateTime.now()).inDays;
    if (diff == 0) return 'Due Today';
    if (diff == 1) return 'Due Tomorrow';
    if (diff < 0) return 'Overdue';
    return 'Due in $diff days';
  }

  bool get _isUrgent =>
      assignment.dueDate.difference(DateTime.now()).inDays <= 1;

  String _typeEmoji(String type) {
    switch (type) {
      case 'project': return '💻';
      case 'quiz': return '📝';
      case 'essay': return '✍️';
      case 'lab': return '🔬';
      default: return '📄';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      border: _isUrgent
          ? Border.all(color: AppColors.accent.withOpacity(0.3))
          : null,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: assignment.subjectColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(_typeEmoji(assignment.type),
                  style: const TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(assignment.title,
                    style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Text(assignment.subjectName,
                    style: GoogleFonts.inter(
                        fontSize: 11,
                        color: assignment.subjectColor,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PriorityBadge(priority: assignment.priority, compact: true),
              const SizedBox(height: 4),
              Text(_dueLabel,
                  style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _isUrgent
                          ? AppColors.accent
                          : AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Real-data subject progress ────────────────────────────────
class _SubjectProgressFromData extends StatelessWidget {
  final List<SubjectModel> subjects;
  const _SubjectProgressFromData({required this.subjects});

  @override
  Widget build(BuildContext context) {
    final display = subjects.take(4).toList();
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: display.asMap().entries.map((entry) {
          final s = entry.value;
          final isLast = entry.key == display.length - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(s.name,
                          style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                          overflow: TextOverflow.ellipsis),
                    ),
                    Text('${(s.progress * 100).toInt()}%',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: s.color)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: s.progress,
                    backgroundColor: s.color.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(s.color),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  final BuildContext context;
  const _QuickActionsGrid({required this.context});

  @override
  Widget build(BuildContext outerContext) {
    final actions = [
      {'icon': '⏱️', 'label': 'Pomodoro', 'route': '/productivity/pomodoro', 'color': AppColors.accent},
      {'icon': '📊', 'label': 'Analytics', 'route': '/gpa/analytics', 'color': AppColors.primary},
      {'icon': '💼', 'label': 'Internships', 'route': '/career/internships', 'color': const Color(0xFF6C63FF)},
      {'icon': '🔄', 'label': 'Sync', 'route': '/sync', 'color': AppColors.secondary},
    ];
    return Row(
      children: actions.map((a) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(outerContext, a['route'] as String),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: (a['color'] as Color).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: (a['color'] as Color).withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Text(a['icon'] as String,
                        style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 6),
                    Text(a['label'] as String,
                        style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: a['color'] as Color)),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//                  NOTIFICATIONS SCREEN
// ══════════════════════════════════════════════════════════════
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifications = List.from(SampleData.notifications);

  IconData _notifIcon(String type) {
    switch (type) {
      case 'assignment': return Icons.assignment_outlined;
      case 'grade': return Icons.grade_outlined;
      case 'group': return Icons.group_outlined;
      case 'reminder': return Icons.alarm_outlined;
      default: return Icons.info_outline_rounded;
    }
  }

  Color _notifColor(String type) {
    switch (type) {
      case 'assignment': return AppColors.accent;
      case 'grade': return AppColors.success;
      case 'group': return AppColors.secondary;
      case 'reminder': return AppColors.warning;
      default: return AppColors.primary;
    }
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final unread = _notifications.where((n) => !n.isRead).toList();
    final read = _notifications.where((n) => n.isRead).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Notifications',
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                for (var n in _notifications) {
                  // mark all read
                }
              });
            },
            child: Text(
              'Mark all read',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (unread.isNotEmpty) ...[
            Row(
              children: [
                Text(
                  'New',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${unread.length}',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...unread.map((n) => _NotificationCard(
                  notification: n,
                  notifIcon: _notifIcon(n.type),
                  notifColor: _notifColor(n.type),
                  timeLabel: _timeAgo(n.time),
                )),
            const SizedBox(height: 20),
          ],
          if (read.isNotEmpty) ...[
            Text(
              'Earlier',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...read.map((n) => _NotificationCard(
                  notification: n,
                  notifIcon: _notifIcon(n.type),
                  notifColor: _notifColor(n.type),
                  timeLabel: _timeAgo(n.time),
                  isRead: true,
                )),
          ],
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final IconData notifIcon;
  final Color notifColor;
  final String timeLabel;
  final bool isRead;

  const _NotificationCard({
    required this.notification,
    required this.notifIcon,
    required this.notifColor,
    required this.timeLabel,
    this.isRead = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        color: isRead ? AppColors.cardBg : Colors.white,
        border: !isRead ? Border.all(color: notifColor.withOpacity(0.2)) : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: notifColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(notifIcon, color: notifColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        timeLabel,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.body,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (!isRead) ...[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: notifColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//                    CALENDAR SCREEN
// ══════════════════════════════════════════════════════════════
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();

  Map<DateTime, List<Map<String, dynamic>>> _buildEvents(
      List<AssignmentModel> assignments) {
    final events = <DateTime, List<Map<String, dynamic>>>{};
    for (final a in assignments) {
      final key = DateTime(a.dueDate.year, a.dueDate.month, a.dueDate.day);
      events[key] = (events[key] ?? [])
        ..add({'title': a.title, 'color': a.subjectColor});
    }
    return events;
  }

  List<Map<String, dynamic>> _getEventsForDay(
      DateTime day, Map<DateTime, List<Map<String, dynamic>>> events) {
    final key = DateTime(day.year, day.month, day.day);
    return events[key] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final assignments = ref.watch(assignmentsStreamProvider).valueOrNull ?? [];
    final events = _buildEvents(assignments);
    final selectedEvents = _getEventsForDay(
        _selectedDay ?? _focusedDay, events);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Academic Calendar'),
      body: Column(
        children: [
          AppCard(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            borderRadius: 0,
            child: TableCalendar(
              firstDay: DateTime.utc(2024, 1, 1),
              lastDay: DateTime.utc(2026, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              eventLoader: (day) => _getEventsForDay(day, events),
              startingDayOfWeek: StartingDayOfWeek.monday,
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                selectedDecoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
                markerDecoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
                markerSize: 6,
                weekendTextStyle: const TextStyle(color: AppColors.accent),
                defaultTextStyle: TextStyle(
                  fontFamily: GoogleFonts.inter().fontFamily,
                  color: AppColors.textPrimary,
                  fontSize: 13,
                ),
                selectedTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                titleTextStyle: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                formatButtonTextStyle: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
                formatButtonDecoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                  borderRadius: BorderRadius.circular(8),
                ),
                leftChevronIcon: const Icon(Icons.chevron_left_rounded,
                    color: AppColors.textPrimary, size: 22),
                rightChevronIcon: const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textPrimary, size: 22),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
                weekendStyle: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onFormatChanged: (format) {
                setState(() => _calendarFormat = format);
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedDay != null
                        ? 'Events for ${DateFormat('MMM dd, yyyy').format(_selectedDay!)}'
                        : 'Select a date',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: selectedEvents.isEmpty
                        ? const EmptyState(
                            icon: '📅',
                            title: 'No events on this day',
                            subtitle: 'Your schedule is clear for this date.',
                          )
                        : ListView.separated(
                            itemCount: selectedEvents.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final event = selectedEvents[index];
                              return AppCard(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 4,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: event['color'] as Color,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        event['title'] as String,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
