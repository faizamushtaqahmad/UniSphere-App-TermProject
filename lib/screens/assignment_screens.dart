import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../app_theme.dart';
import '../common_widgets.dart';
import '../models.dart';
import '../shared/models/assignment_model.dart';
import '../shared/models/subject_model.dart';
import '../features/assignments/presentation/providers/assignments_provider.dart';
import '../features/subjects/presentation/providers/subjects_provider.dart';

// ══════════════════════════════════════════════════════════════
//                  ASSIGNMENT LIST SCREEN
// ══════════════════════════════════════════════════════════════
class AssignmentListScreen extends ConsumerStatefulWidget {
  const AssignmentListScreen({super.key});

  @override
  ConsumerState<AssignmentListScreen> createState() =>
      _AssignmentListScreenState();
}

class _AssignmentListScreenState extends ConsumerState<AssignmentListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterPriority = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<AssignmentModel> _filterPending(List<AssignmentModel> list) {
    final pending = list.where((a) => !a.isCompleted).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    if (_filterPriority == 'All') return pending;
    return pending
        .where((a) =>
            a.priority.toLowerCase() == _filterPriority.toLowerCase())
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final allAsync = ref.watch(assignmentsStreamProvider);

    return allAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator())),
      error: (e, _) =>
          Scaffold(body: Center(child: Text('Error: $e'))),
      data: (all) {
        final pending = _filterPending(all);
        final completed =
            all.where((a) => a.isCompleted).toList();
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Text('Assignments',
                style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_rounded,
                    color: AppColors.primary, size: 26),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AddAssignmentScreen())),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              labelStyle: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w600),
              unselectedLabelStyle:
                  GoogleFonts.inter(fontSize: 14),
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              indicatorWeight: 2.5,
              tabs: [
                Tab(text: 'Pending (${pending.length})'),
                Tab(text: 'Completed (${completed.length})'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _PendingTab(
                assignments: pending,
                filterPriority: _filterPriority,
                onFilterChanged: (f) =>
                    setState(() => _filterPriority = f),
                onToggle: (a) => ref
                    .read(assignmentsMutationProvider.notifier)
                    .toggleComplete(a),
                onDelete: (a) => ref
                    .read(assignmentsMutationProvider.notifier)
                    .deleteAssignment(a),
              ),
              _CompletedTab(assignments: completed),
            ],
          ),
        );
      },
    );
  }
}

class _PendingTab extends StatelessWidget {
  final List<AssignmentModel> assignments;
  final String filterPriority;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<AssignmentModel> onToggle;
  final ValueChanged<AssignmentModel> onDelete;

  const _PendingTab({
    required this.assignments,
    required this.filterPriority,
    required this.onFilterChanged,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Row(
            children: ['All', 'High', 'Medium', 'Low'].map((f) {
              final isSelected = filterPriority == f;
              final color = f == 'High'
                  ? AppColors.accent
                  : f == 'Medium'
                      ? AppColors.warning
                      : f == 'Low'
                          ? AppColors.success
                          : AppColors.primary;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => onFilterChanged(f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color
                          : color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: color.withOpacity(isSelected ? 1 : 0.3)),
                    ),
                    child: Text(f,
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : color)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: assignments.isEmpty
              ? const EmptyState(
                  icon: '🎉',
                  title: 'All caught up!',
                  subtitle: 'No pending assignments.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
                  itemCount: assignments.length,
                  itemBuilder: (ctx, i) {
                    final a = assignments[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AssignmentCardNew(
                        assignment: a,
                        onComplete: () => onToggle(a),
                        onDelete: () => onDelete(a),
                        onTap: () => Navigator.push(
                          ctx,
                          MaterialPageRoute(
                            builder: (_) =>
                                AssignmentDetailScreen(assignment: a),
                          ),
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

class _CompletedTab extends StatelessWidget {
  final List<AssignmentModel> assignments;
  const _CompletedTab({required this.assignments});

  @override
  Widget build(BuildContext context) {
    if (assignments.isEmpty) {
      return const EmptyState(
        icon: '📝',
        title: 'No completed assignments',
        subtitle: 'Your completed work will appear here.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 80),
      itemCount: assignments.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _CompletedCardNew(assignment: assignments[i]),
      ),
    );
  }
}

class _AssignmentCardNew extends StatelessWidget {
  final AssignmentModel assignment;
  final VoidCallback onComplete;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _AssignmentCardNew({
    required this.assignment,
    required this.onComplete,
    required this.onDelete,
    required this.onTap,
  });

  String get _dueLabel {
    final diff = assignment.dueDate.difference(DateTime.now());
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Tomorrow';
    if (diff.inDays < 0) return 'Overdue';
    return '${diff.inDays}d left';
  }

  Color get _dueColor {
    final d = assignment.dueDate.difference(DateTime.now()).inDays;
    if (d < 0) return AppColors.error;
    if (d <= 1) return AppColors.accent;
    if (d <= 3) return AppColors.warning;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: assignment.subjectColor.withOpacity(0.15)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x08000000),
                blurRadius: 10,
                offset: Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 90,
              decoration: BoxDecoration(
                color: assignment.subjectColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(assignment.title,
                              style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        PriorityBadge(
                            priority: assignment.priority, compact: true),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(assignment.subjectName,
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: assignment.subjectColor,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 13, color: _dueColor),
                        const SizedBox(width: 4),
                        Text(_dueLabel,
                            style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _dueColor)),
                        const SizedBox(width: 4),
                        Text(
                            '· ${DateFormat('MMM d').format(assignment.dueDate)}',
                            style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.textSecondary)),
                        const Spacer(),
                        GestureDetector(
                          onTap: onComplete,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.check_rounded,
                                size: 16, color: AppColors.success),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: onDelete,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.error.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.delete_outline,
                                size: 16, color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletedCardNew extends StatelessWidget {
  final AssignmentModel assignment;
  const _CompletedCardNew({required this.assignment});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.check_circle_outline_rounded,
                color: AppColors.success, size: 20),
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
                        color: AppColors.textSecondary,
                        decoration: TextDecoration.lineThrough),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Text(assignment.subjectName,
                    style: GoogleFonts.inter(
                        fontSize: 11,
                        color: assignment.subjectColor.withOpacity(0.7))),
              ],
            ),
          ),
          const StatusBadge(
              status: 'Done',
              color: AppColors.success,
              bgColor: AppColors.successLight),
        ],
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final Assignment assignment;
  final VoidCallback onComplete;
  final VoidCallback onTap;

  const _AssignmentCard({
    required this.assignment,
    required this.onComplete,
    required this.onTap,
  });

  String get _dueLabelShort {
    final diff = assignment.dueDate.difference(DateTime.now());
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Tomorrow';
    if (diff.inDays < 0) return 'Overdue';
    return '${diff.inDays}d left';
  }

  Color get _dueColor {
    final diff = assignment.dueDate.difference(DateTime.now()).inDays;
    if (diff < 0) return AppColors.error;
    if (diff <= 1) return AppColors.accent;
    if (diff <= 3) return AppColors.warning;
    return AppColors.success;
  }

  String _typeEmoji(String type) {
    switch (type) {
      case 'project': return '💻';
      case 'quiz': return '📝';
      case 'essay': return '✍️';
      case 'lab': return '🔬';
      case 'presentation': return '🎤';
      default: return '📄';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: assignment.subjectColor.withOpacity(0.15),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left color bar
            Container(
              width: 4,
              height: 90,
              decoration: BoxDecoration(
                color: assignment.subjectColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(_typeEmoji(assignment.type),
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            assignment.title,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        PriorityBadge(priority: assignment.priority, compact: true),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      assignment.subjectName,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: assignment.subjectColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 13, color: _dueColor),
                        const SizedBox(width: 4),
                        Text(
                          _dueLabelShort,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _dueColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '· ${DateFormat('MMM d').format(assignment.dueDate)}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: onComplete,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.check_rounded,
                                size: 16, color: AppColors.success),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletedAssignmentCard extends StatelessWidget {
  final Assignment assignment;
  const _CompletedAssignmentCard({required this.assignment});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.check_circle_outline_rounded,
                color: AppColors.success, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.title,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    decoration: TextDecoration.lineThrough,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  assignment.subjectName,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: assignment.subjectColor.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const StatusBadge(
                status: 'Done',
                color: AppColors.success,
                bgColor: AppColors.successLight,
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('MMM d').format(assignment.dueDate),
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//                  ADD ASSIGNMENT SCREEN
// ══════════════════════════════════════════════════════════════
class AddAssignmentScreen extends ConsumerStatefulWidget {
  const AddAssignmentScreen({super.key});

  @override
  ConsumerState<AddAssignmentScreen> createState() =>
      _AddAssignmentScreenState();
}

class _AddAssignmentScreenState extends ConsumerState<AddAssignmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedSubjectId;
  String _selectedPriority = 'medium';
  String _selectedType = 'project';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 3));
  TimeOfDay _dueTime = const TimeOfDay(hour: 23, minute: 59);
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dueTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSubjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select a subject')));
      return;
    }
    setState(() => _isLoading = true);
    final subjects = ref.read(subjectsStreamProvider).valueOrNull ?? [];
    final subject = subjects.firstWhere((s) => s.id == _selectedSubjectId!,
        orElse: () => subjects.first);
    try {
      await ref.read(assignmentsMutationProvider.notifier).addAssignment(
            title: _titleController.text.trim(),
            subjectId: subject.id,
            subjectName: subject.name,
            subjectColorValue: subject.colorValue,
            dueDate: _dueDate,
            priority: _selectedPriority,
            description: _descriptionController.text.trim(),
            type: _selectedType,
          );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjectsAsync = ref.watch(subjectsStreamProvider);
    final subjects = subjectsAsync.valueOrNull ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'New Assignment',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _isLoading ? null : _save,
              child: Text(
                'Save',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Title
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Assignment Title', style: _labelStyle),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Binary Search Tree Implementation',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: GoogleFonts.inter(fontSize: 15, color: AppColors.textPrimary),
                    maxLines: 2,
                    validator: (v) => v!.isEmpty ? 'Title is required' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Subject
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Subject', style: _labelStyle),
                  const SizedBox(height: 8),
                  subjects.isEmpty
                      ? Text('No subjects yet — add one first',
                          style: GoogleFonts.inter(
                              color: AppColors.textSecondary, fontSize: 13))
                      : DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSubjectId,
                            hint: Text('Select subject',
                                style: GoogleFonts.inter(
                                    color: AppColors.textSecondary)),
                            isExpanded: true,
                            style: GoogleFonts.inter(
                                fontSize: 14, color: AppColors.textPrimary),
                            items: subjects
                                .map((s) => DropdownMenuItem(
                                      value: s.id,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: s.color,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(s.name,
                                              overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                    ))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedSubjectId = v),
                          ),
                        ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Type + Priority
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Type', style: _labelStyle),
                        const SizedBox(height: 8),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedType,
                            isExpanded: true,
                            style: GoogleFonts.inter(
                                fontSize: 14, color: AppColors.textPrimary),
                            items: ['project', 'quiz', 'essay', 'lab', 'presentation']
                                .map((t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(t.capitalize()),
                                    ))
                                .toList(),
                            onChanged: (v) => setState(() => _selectedType = v!),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Priority', style: _labelStyle),
                        const SizedBox(height: 8),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedPriority,
                            isExpanded: true,
                            style: GoogleFonts.inter(
                                fontSize: 14, color: AppColors.textPrimary),
                            items: ['high', 'medium', 'low']
                                .map((p) => DropdownMenuItem(
                                      value: p,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: p == 'high'
                                                  ? AppColors.accent
                                                  : p == 'medium'
                                                      ? AppColors.warning
                                                      : AppColors.success,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(p.capitalize()),
                                        ],
                                      ),
                                    ))
                                .toList(),
                            onChanged: (v) => setState(() => _selectedPriority = v!),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Due date and time
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Due Date & Time', style: _labelStyle),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _pickDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded,
                                    size: 16, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('MMM dd, yyyy').format(_dueDate),
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: _pickTime,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time_rounded,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 8),
                              Text(
                                _dueTime.format(context),
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Description
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Description (Optional)', style: _labelStyle),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Add details, requirements, or notes...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _selectedSubjectId != null && subjects.isNotEmpty
                    ? subjects
                        .firstWhere((s) => s.id == _selectedSubjectId,
                            orElse: () => subjects.first)
                        .color
                    : AppColors.primary,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                    )
                  : const Text('Create Assignment'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  TextStyle get _labelStyle => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 0.3,
      );
}

extension StringExtension on String {
  String capitalize() => isNotEmpty ? '${this[0].toUpperCase()}${substring(1)}' : '';
}

// ══════════════════════════════════════════════════════════════
//                 ASSIGNMENT DETAIL SCREEN
// ══════════════════════════════════════════════════════════════
class AssignmentDetailScreen extends StatefulWidget {
  final AssignmentModel assignment;
  const AssignmentDetailScreen({super.key, required this.assignment});

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  late AssignmentModel _assignment;

  @override
  void initState() {
    super.initState();
    _assignment = widget.assignment;
  }

  String _typeEmoji(String type) {
    switch (type) {
      case 'project': return '💻';
      case 'quiz': return '📝';
      case 'essay': return '✍️';
      case 'lab': return '🔬';
      case 'presentation': return '🎤';
      default: return '📄';
    }
  }

  String get _daysLabel {
    final diff = _assignment.dueDate.difference(DateTime.now()).inDays;
    if (diff < 0) return 'Overdue by ${-diff} day(s)';
    if (diff == 0) return 'Due Today';
    if (diff == 1) return 'Due Tomorrow';
    return 'Due in $diff days';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: _assignment.subjectColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 20),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: _assignment.subjectColor,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 50, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Text(_typeEmoji(_assignment.type),
                                style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _assignment.type.toUpperCase(),
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _assignment.title,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Subject + priority + status
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _assignment.subjectColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _assignment.subjectName,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _assignment.subjectColor,
                        ),
                      ),
                    ),
                    PriorityBadge(priority: _assignment.priority),
                    const SizedBox(width: 8),
                    if (_assignment.isCompleted)
                      const StatusBadge(
                        status: 'Completed',
                        color: AppColors.success,
                        bgColor: AppColors.successLight,
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                // Due date card
                AppCard(
                  border: Border.all(
                    color: _assignment.subjectColor.withOpacity(0.2),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _assignment.subjectColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.event_rounded,
                            color: _assignment.subjectColor, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Due Date',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            DateFormat('EEEE, MMMM d, yyyy')
                                .format(_assignment.dueDate),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _assignment.subjectColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _daysLabel,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _assignment.subjectColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Description
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Description',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _assignment.description,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Mark complete button
                if (!_assignment.isCompleted)
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => _assignment = _assignment.copyWith(isCompleted: true));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('🎉 Assignment marked as complete!',
                              style: GoogleFonts.inter(fontSize: 13)),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Mark as Complete'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => _assignment = _assignment.copyWith(isCompleted: false));
                    },
                    icon: const Icon(Icons.undo_rounded),
                    label: const Text('Mark as Incomplete'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.textSecondary),
                  ),
                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//                COMPLETED TASKS SCREEN
// ══════════════════════════════════════════════════════════════
class CompletedTasksScreen extends StatelessWidget {
  const CompletedTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final completed = SampleData.assignments.where((a) => a.isCompleted).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Completed Tasks'),
      body: completed.isEmpty
          ? const EmptyState(
              icon: '📋',
              title: 'No completed tasks',
              subtitle: 'Complete assignments will appear here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: completed.length,
              itemBuilder: (context, index) {
                final a = completed[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.task_alt_rounded,
                              color: AppColors.success, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.title,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: a.subjectColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    a.subjectName,
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          DateFormat('MMM d').format(a.dueDate),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
