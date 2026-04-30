import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../app_theme.dart';
import '../models.dart';
import '../common_widgets.dart';
import '../features/gpa/presentation/providers/gpa_provider.dart';
import '../features/subjects/presentation/providers/subjects_provider.dart';

// ─────────────────────────────────────────────
// ADD MARKS SCREEN
// ─────────────────────────────────────────────
class AddMarksScreen extends ConsumerStatefulWidget {
  const AddMarksScreen({super.key});

  @override
  ConsumerState<AddMarksScreen> createState() => _AddMarksScreenState();
}

class _AddMarksScreenState extends ConsumerState<AddMarksScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedSubjectId;
  String _examType = 'Midterm';
  final _marksController = TextEditingController();
  final _totalController = TextEditingController(text: '100');
  bool _isSaving = false;

  final List<String> _examTypes = [
    'Quiz',
    'Assignment',
    'Midterm',
    'Final',
    'Lab',
    'Project',
  ];

  @override
  void dispose() {
    _marksController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  double get _percentage {
    final marks = double.tryParse(_marksController.text) ?? 0;
    final total = double.tryParse(_totalController.text) ?? 100;
    if (total == 0) return 0;
    return (marks / total) * 100;
  }

  String get _grade {
    final pct = _percentage;
    if (pct >= 85) return 'A';
    if (pct >= 80) return 'A-';
    if (pct >= 75) return 'B+';
    if (pct >= 70) return 'B';
    if (pct >= 65) return 'B-';
    if (pct >= 60) return 'C+';
    if (pct >= 55) return 'C';
    if (pct >= 50) return 'D';
    return 'F';
  }

  Color get _gradeColor {
    final pct = _percentage;
    if (pct >= 80) return AppColors.success;
    if (pct >= 60) return AppColors.warning;
    return AppColors.error;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSubjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a subject')),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      final subjects = ref.read(subjectsStreamProvider).valueOrNull ?? [];
      final subject = subjects.firstWhere(
        (s) => s.id == _selectedSubjectId,
        orElse: () => subjects.first,
      );
      await ref.read(gradesMutationProvider.notifier).addGrade(
            subjectId: subject.id,
            subjectName: subject.name,
            subjectColorValue: subject.colorValue,
            marksObtained: double.parse(_marksController.text),
            totalMarks: double.parse(_totalController.text),
            examType: _examType,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Marks saved successfully!',
                style: GoogleFonts.inter(color: Colors.white)),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving marks: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Add Marks', showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Live Preview Card
              if (_marksController.text.isNotEmpty &&
                  _totalController.text.isNotEmpty)
                AppCard(
                  child: Row(
                    children: [
                      CircularPercentIndicator(
                        radius: 40,
                        lineWidth: 7,
                        percent: (_percentage / 100).clamp(0.0, 1.0),
                        center: Text(
                          '${_percentage.toStringAsFixed(0)}%',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: _gradeColor),
                        ),
                        progressColor: _gradeColor,
                        backgroundColor: _gradeColor.withValues(alpha: 0.1),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Live Preview',
                                style: GoogleFonts.inter(
                                    color: AppColors.textSecondary,
                                    fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(
                              '${_marksController.text} / ${_totalController.text} marks',
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600, fontSize: 16),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                  color: _gradeColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8)),
                              child: Text(
                                'Grade: $_grade',
                                style: GoogleFonts.poppins(
                                    color: _gradeColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (_marksController.text.isNotEmpty) const SizedBox(height: 16),

              // Subject
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Subject *',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 12),
                    Builder(builder: (context) {
                      final subjects =
                          ref.watch(subjectsStreamProvider).valueOrNull ?? [];
                      return DropdownButtonFormField<String>(
                        value: _selectedSubjectId,
                        decoration: _inputDecoration('Select subject'),
                        items: subjects
                            .map((s) => DropdownMenuItem(
                                value: s.id,
                                child: Text(s.name,
                                    style: GoogleFonts.inter(fontSize: 14))))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedSubjectId = v),
                        validator: (v) =>
                            v == null ? 'Please select a subject' : null,
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Exam Type
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Exam Type *',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _examTypes.map((type) {
                        final selected = _examType == type;
                        return GestureDetector(
                          onTap: () => setState(() => _examType = type),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.border),
                            ),
                            child: Text(
                              type,
                              style: GoogleFonts.inter(
                                color: selected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Marks
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Marks Obtained *',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _marksController,
                            keyboardType: TextInputType.number,
                            decoration:
                                _inputDecoration('Obtained marks (e.g. 78)'),
                            style: GoogleFonts.inter(fontSize: 14),
                            onChanged: (_) => setState(() {}),
                            validator: (v) {
                              if (v == null || v.isEmpty)
                                return 'Required';
                              final n = double.tryParse(v);
                              if (n == null) return 'Enter a number';
                              final total =
                                  double.tryParse(_totalController.text) ?? 0;
                              if (n > total)
                                return 'Cannot exceed total';
                              return null;
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('/',
                              style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w300,
                                  color: AppColors.textSecondary)),
                        ),
                        Expanded(
                          child: TextFormField(
                            controller: _totalController,
                            keyboardType: TextInputType.number,
                            decoration: _inputDecoration('Total marks'),
                            style: GoogleFonts.inter(fontSize: 14),
                            onChanged: (_) => setState(() {}),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Required';
                              final n = double.tryParse(v);
                              if (n == null || n <= 0) return 'Invalid';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              const SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text('Save Marks',
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle:
            GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: AppColors.primary, width: 2)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      );
}

// ─────────────────────────────────────────────
// GPA CALCULATOR SCREEN
// ─────────────────────────────────────────────
class GpaCalculatorScreen extends StatefulWidget {
  const GpaCalculatorScreen({Key? key}) : super(key: key);

  @override
  State<GpaCalculatorScreen> createState() => _GpaCalculatorScreenState();
}

class _GpaCalculatorScreenState extends State<GpaCalculatorScreen> {
  final List<Map<String, dynamic>> _courses = [
    {'name': 'Data Structures', 'credits': 3, 'grade': 'A'},
    {'name': 'Calculus II', 'credits': 3, 'grade': 'B+'},
    {'name': 'Software Engineering', 'credits': 3, 'grade': 'A-'},
  ];

  final Map<String, double> _gradePoints = {
    'A+': 4.0,
    'A': 4.0,
    'A-': 3.7,
    'B+': 3.3,
    'B': 3.0,
    'B-': 2.7,
    'C+': 2.3,
    'C': 2.0,
    'C-': 1.7,
    'D+': 1.3,
    'D': 1.0,
    'F': 0.0,
  };

  double get _gpa {
    double totalPoints = 0;
    int totalCredits = 0;
    for (final c in _courses) {
      final credits = c['credits'] as int;
      final grade = c['grade'] as String;
      totalPoints += (_gradePoints[grade] ?? 0) * credits;
      totalCredits += credits;
    }
    if (totalCredits == 0) return 0;
    return totalPoints / totalCredits;
  }

  Color _gpaColor(double gpa) {
    if (gpa >= 3.5) return AppColors.success;
    if (gpa >= 2.5) return AppColors.warning;
    return AppColors.error;
  }

  String _gpaLabel(double gpa) {
    if (gpa >= 3.7) return 'Excellent';
    if (gpa >= 3.3) return 'Very Good';
    if (gpa >= 3.0) return 'Good';
    if (gpa >= 2.7) return 'Above Average';
    if (gpa >= 2.0) return 'Average';
    return 'Below Average';
  }

  void _addCourse() {
    setState(() {
      _courses.add({'name': 'New Course', 'credits': 3, 'grade': 'B'});
    });
  }

  void _removeCourse(int index) {
    setState(() => _courses.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final gpa = _gpa;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'GPA Calculator',
        showBack: true,
        actions: [
          TextButton.icon(
            onPressed: _addCourse,
            icon:
                const Icon(Icons.add, color: Colors.white, size: 18),
            label: Text('Add',
                style: GoogleFonts.inter(
                    color: Colors.white, fontSize: 13)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // GPA Result Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8))
                ],
              ),
              child: Column(
                children: [
                  Text('Calculated GPA',
                      style: GoogleFonts.inter(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(
                    gpa.toStringAsFixed(2),
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 52,
                        fontWeight: FontWeight.w700),
                  ),
                  Text(
                    _gpaLabel(gpa),
                    style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 16,
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statPill('Courses',
                          '${_courses.length}'),
                      _statPill('Credits',
                          '${_courses.fold<int>(0, (s, c) => s + (c['credits'] as int))}'),
                      _statPill('Scale', '4.0'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Previous Semester GPA
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Semester History',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 12),
                  ...[
                    ('Fall 2023', 3.62),
                    ('Spring 2024', 3.75),
                    ('Fall 2024', 3.58),
                  ].map((e) => _semesterRow(e.$1, e.$2)),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Cumulative GPA',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      Text('3.65',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: AppColors.success)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Course List
            SectionHeader(title: 'Current Semester Courses', actionText: ''),
            const SizedBox(height: 8),
            ..._courses.asMap().entries.map((entry) {
              final i = entry.key;
              final course = entry.value;
              return _CourseRow(
                course: course,
                gradePoints: _gradePoints,
                onGradeChanged: (g) =>
                    setState(() => _courses[i]['grade'] = g),
                onCreditsChanged: (c) =>
                    setState(() => _courses[i]['credits'] = c),
                onNameChanged: (n) =>
                    setState(() => _courses[i]['name'] = n),
                onRemove: () => _removeCourse(i),
              );
            }),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _addCourse,
              icon: const Icon(Icons.add_circle_outline),
              label: Text('Add Another Course',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 20),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _statPill(String label, String value) => Column(
        children: [
          Text(value,
              style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18)),
          Text(label,
              style: GoogleFonts.inter(
                  color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
        ],
      );

  Widget _semesterRow(String semester, double gpa) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(semester,
                style: GoogleFonts.inter(
                    fontSize: 13, color: AppColors.textSecondary)),
            Row(
              children: [
                Container(
                  width: 100,
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: AppColors.background,
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: gpa / 4.0,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: _gpaColor(gpa),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(gpa.toStringAsFixed(2),
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: _gpaColor(gpa))),
              ],
            ),
          ],
        ),
      );
}

class _CourseRow extends StatefulWidget {
  final Map<String, dynamic> course;
  final Map<String, double> gradePoints;
  final ValueChanged<String> onGradeChanged;
  final ValueChanged<int> onCreditsChanged;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onRemove;

  const _CourseRow({
    required this.course,
    required this.gradePoints,
    required this.onGradeChanged,
    required this.onCreditsChanged,
    required this.onNameChanged,
    required this.onRemove,
  });

  @override
  State<_CourseRow> createState() => _CourseRowState();
}

class _CourseRowState extends State<_CourseRow> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.course['name'] as String);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  onChanged: widget.onNameChanged,
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600, fontSize: 14),
                  decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Course name'),
                ),
              ),
              IconButton(
                onPressed: widget.onRemove,
                icon: Icon(Icons.remove_circle_outline,
                    color: AppColors.error, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Credits
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Credits',
                        style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _creditBtn(Icons.remove, () {
                          final c = widget.course['credits'] as int;
                          if (c > 1) widget.onCreditsChanged(c - 1);
                        }),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '${widget.course['credits']}',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 16),
                          ),
                        ),
                        _creditBtn(Icons.add, () {
                          final c = widget.course['credits'] as int;
                          if (c < 6) widget.onCreditsChanged(c + 1);
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Grade
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Grade',
                        style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    DropdownButton<String>(
                      value: widget.course['grade'] as String,
                      isDense: true,
                      underline: Container(
                          height: 1, color: AppColors.border),
                      items: widget.gradePoints.keys
                          .map((g) => DropdownMenuItem(
                              value: g,
                              child: Text(g,
                                  style: GoogleFonts.inter(
                                      fontWeight:
                                          FontWeight.w600))))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) widget.onGradeChanged(v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Points
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Points',
                      style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text(
                    '${((widget.gradePoints[widget.course['grade']] ?? 0) * (widget.course['credits'] as int)).toStringAsFixed(1)}',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.primary),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _creditBtn(IconData icon, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
      );
}

// ─────────────────────────────────────────────
// PERFORMANCE ANALYTICS SCREEN
// ─────────────────────────────────────────────
class PerformanceAnalyticsScreen extends ConsumerStatefulWidget {
  const PerformanceAnalyticsScreen({super.key});

  @override
  ConsumerState<PerformanceAnalyticsScreen> createState() =>
      _PerformanceAnalyticsScreenState();
}

class _PerformanceAnalyticsScreenState
    extends ConsumerState<PerformanceAnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Performance Analytics', showBack: true),
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            child: TabBar(
              controller: _tabController,
              labelStyle: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 13),
              unselectedLabelStyle:
                  GoogleFonts.inter(fontSize: 13),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              indicatorColor: AppColors.accent,
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Subjects'),
                Tab(text: 'Trends'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _OverviewTab(touchedIndex: _touchedIndex,
                    onTouch: (i) => setState(() => _touchedIndex = i)),
                const _SubjectsTab(),
                const _TrendsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  final int touchedIndex;
  final ValueChanged<int> onTouch;

  const _OverviewTab(
      {required this.touchedIndex, required this.onTouch});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cgpa = ref.watch(cgpaStreamProvider).valueOrNull ?? 0.0;
    final grades = ref.watch(gradesStreamProvider).valueOrNull ?? [];
    final subjects = ref.watch(subjectsStreamProvider).valueOrNull ?? [];

    final aCount = grades.where((g) => g.gradePoints >= 3.7).length.toDouble();
    final bCount = grades.where((g) => g.gradePoints >= 3.0 && g.gradePoints < 3.7).length.toDouble();
    final cCount = grades.where((g) => g.gradePoints >= 2.0 && g.gradePoints < 3.0).length.toDouble();
    final fCount = grades.where((g) => g.gradePoints < 2.0).length.toDouble();
    final totalGrades = grades.length.toDouble();

    final bestGrade = grades.isEmpty
        ? 'N/A'
        : grades.reduce((a, b) => a.gradePoints > b.gradePoints ? a : b).grade;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Stats
          Row(
            children: [
              Expanded(
                  child: StatCard(
                      title: 'CGPA',
                      value: cgpa.toStringAsFixed(2),
                      icon: Icons.school_outlined,
                      color: AppColors.primary)),
              const SizedBox(width: 12),
              Expanded(
                  child: StatCard(
                      title: 'Grades',
                      value: '${grades.length}',
                      icon: Icons.assignment_outlined,
                      color: AppColors.secondary)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: StatCard(
                      title: 'Best Grade',
                      value: bestGrade,
                      icon: Icons.star_outline,
                      color: AppColors.warning)),
              const SizedBox(width: 12),
              Expanded(
                  child: StatCard(
                      title: 'Subjects',
                      value: '${subjects.length}',
                      icon: Icons.book_outlined,
                      color: AppColors.success)),
            ],
          ),
          const SizedBox(height: 20),

          // Pie Chart
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Grade Distribution',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 4),
                Text('Current semester',
                    style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 20),
                if (grades.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No grades recorded yet'),
                    ),
                  )
                else
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback:
                              (FlTouchEvent event, pieTouchResponse) {
                            if (!event.isInterestedForInteractions ||
                                pieTouchResponse == null ||
                                pieTouchResponse.touchedSection == null) {
                              onTouch(-1);
                              return;
                            }
                            onTouch(pieTouchResponse
                                .touchedSection!.touchedSectionIndex);
                          },
                        ),
                        sections: _buildPieSections(
                          touchedIndex,
                          aCount: aCount,
                          bCount: bCount,
                          cCount: cCount,
                          fCount: fCount,
                          total: totalGrades,
                        ),
                        centerSpaceRadius: 50,
                        sectionsSpace: 2,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _legendDot('A Grade', AppColors.success),
                    _legendDot('B Grade', AppColors.primary),
                    _legendDot('C Grade', AppColors.warning),
                    _legendDot('Below C', AppColors.error),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Attendance Summary
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Attendance Overview',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 16),
                if (subjects.isEmpty)
                  const Center(child: Text('No subjects added yet'))
                else
                  ...subjects.take(4).map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(s.code,
                                    style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500)),
                                Text(
                                    '${s.attendancePercentage.toStringAsFixed(0)}%',
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: s.attendancePercentage >= 75
                                            ? AppColors.success
                                            : AppColors.error)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            LinearPercentIndicator(
                              percent: (s.attendancePercentage / 100)
                                  .clamp(0.0, 1.0),
                              lineHeight: 7,
                              barRadius: const Radius.circular(4),
                              backgroundColor: AppColors.background,
                              progressColor:
                                  s.attendancePercentage >= 75
                                      ? AppColors.success
                                      : AppColors.error,
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections(
    int touchedIndex, {
    required double aCount,
    required double bCount,
    required double cCount,
    required double fCount,
    required double total,
  }) {
    if (total == 0) {
      return [
        PieChartSectionData(
          value: 1,
          color: AppColors.divider,
          title: 'No data',
          radius: 50,
          titleStyle: GoogleFonts.inter(fontSize: 10, color: Colors.white),
        ),
      ];
    }
    final data = [
      (aCount / total * 100, AppColors.success, 'A'),
      (bCount / total * 100, AppColors.primary, 'B'),
      (cCount / total * 100, AppColors.warning, 'C'),
      (fCount / total * 100, AppColors.error, 'F'),
    ].where((e) => e.$1 > 0).toList();

    return data.asMap().entries.map((entry) {
      final i = entry.key;
      final d = entry.value;
      final isTouched = i == touchedIndex;
      return PieChartSectionData(
        value: d.$1,
        color: d.$2,
        title: '${d.$1.toInt()}%',
        radius: isTouched ? 60 : 50,
        titleStyle: GoogleFonts.poppins(
            fontSize: isTouched ? 14 : 12,
            fontWeight: FontWeight.w700,
            color: Colors.white),
      );
    }).toList();
  }

  Widget _legendDot(String label, Color color) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 10,
              height: 10,
              decoration:
                  BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(label,
              style: GoogleFonts.inter(
                  fontSize: 12, color: AppColors.textSecondary)),
        ],
      );
}

class _SubjectsTab extends ConsumerWidget {
  const _SubjectsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectsStreamProvider).valueOrNull ?? [];
    final grades = ref.watch(gradesStreamProvider).valueOrNull ?? [];

    if (subjects.isEmpty) {
      return const EmptyState(
        icon: Icons.book_outlined,
        title: 'No Subjects Yet',
        subtitle: 'Add subjects to track your performance per course.',
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ...subjects.map((s) {
            final subjectGrades = grades
                .where((g) => g.subjectId == s.id)
                .toList();
            final avg = subjectGrades.isEmpty
                ? 0.0
                : subjectGrades.fold<double>(0,
                        (sum, g) => sum + g.percentage) /
                    subjectGrades.length;
            return AppCard(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 40,
                        decoration: BoxDecoration(
                            color: s.color,
                            borderRadius: BorderRadius.circular(5)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(s.name,
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                            Text(s.code,
                                style: GoogleFonts.inter(
                                    color: AppColors.textSecondary,
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            subjectGrades.isEmpty
                                ? 'No data'
                                : '${avg.toStringAsFixed(1)}%',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: subjectGrades.isEmpty
                                    ? AppColors.textSecondary
                                    : avg >= 80
                                        ? AppColors.success
                                        : avg >= 60
                                            ? AppColors.warning
                                            : AppColors.error),
                          ),
                          if (subjectGrades.isNotEmpty)
                            Text(_percentToGrade(avg),
                                style: GoogleFonts.inter(
                                    color: AppColors.textSecondary,
                                    fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  if (subjectGrades.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: subjectGrades.take(4).map((g) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Column(
                              children: [
                                Container(
                                  height: 40,
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    heightFactor:
                                        (g.percentage / 100).clamp(0.0, 1.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                          color: s.color.withValues(alpha: 0.7),
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                    g.examType.length >= 2
                                        ? g.examType.substring(0, 2)
                                        : g.examType,
                                    style: GoogleFonts.inter(
                                        fontSize: 10,
                                        color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _percentToGrade(double pct) {
    if (pct >= 90) return 'A+';
    if (pct >= 85) return 'A';
    if (pct >= 80) return 'A-';
    if (pct >= 75) return 'B+';
    if (pct >= 70) return 'B';
    if (pct >= 65) return 'B-';
    if (pct >= 60) return 'C+';
    return 'C';
  }
}

class _TrendsTab extends StatelessWidget {
  const _TrendsTab();

  @override
  Widget build(BuildContext context) {
    final spots = [
      FlSpot(0, 3.45),
      FlSpot(1, 3.62),
      FlSpot(2, 3.55),
      FlSpot(3, 3.75),
      FlSpot(4, 3.58),
      FlSpot(5, 3.72),
    ];
    final labels = ['F\'22', 'S\'23', 'F\'23', 'S\'24', 'F\'24', 'S\'25'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // GPA Trend
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GPA Trend',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600, fontSize: 15)),
                Text('Last 6 semesters',
                    style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 20),
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      minY: 2.5,
                      maxY: 4.0,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (v) => FlLine(
                            color: AppColors.border, strokeWidth: 1),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 35,
                            getTitlesWidget: (v, m) => Text(
                                v.toStringAsFixed(1),
                                style: GoogleFonts.inter(
                                    fontSize: 10,
                                    color: AppColors.textSecondary)),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (v, m) {
                              final i = v.toInt();
                              if (i < 0 || i >= labels.length)
                                return const SizedBox.shrink();
                              return Text(labels[i],
                                  style: GoogleFonts.inter(
                                      fontSize: 10,
                                      color: AppColors.textSecondary));
                            },
                          ),
                        ),
                        rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: AppColors.primary,
                          barWidth: 3,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (s, x, b, i) =>
                                FlDotCirclePainter(
                                    radius: 5,
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                    strokeColor: AppColors.primary),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.primary.withValues(alpha: 0.1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Bar Chart: Exam-wise performance
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Exam Performance',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600, fontSize: 15)),
                Text('Current semester',
                    style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 20),
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      maxY: 100,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (v) => FlLine(
                            color: AppColors.border, strokeWidth: 1),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (v, m) => Text(
                                '${v.toInt()}',
                                style: GoogleFonts.inter(
                                    fontSize: 10,
                                    color: AppColors.textSecondary)),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (v, m) {
                              const names = [
                                'Quiz 1',
                                'Mid',
                                'Quiz 2',
                                'Final'
                              ];
                              final i = v.toInt();
                              if (i < 0 || i >= names.length)
                                return const SizedBox.shrink();
                              return Text(names[i],
                                  style: GoogleFonts.inter(
                                      fontSize: 10,
                                      color: AppColors.textSecondary));
                            },
                          ),
                        ),
                        rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      barGroups: [
                        _barGroup(0, 88),
                        _barGroup(1, 72),
                        _barGroup(2, 91),
                        _barGroup(3, 79),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Insights
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Insights',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 12),
                ...[
                  (Icons.trending_up_outlined, AppColors.success,
                      'Your GPA has improved by 0.17 points this semester.'),
                  (Icons.warning_amber_outlined, AppColors.warning,
                      'Calculus II attendance is at 68% — risk of penalty.'),
                  (Icons.lightbulb_outlined, AppColors.primary,
                      'Focus on Database Systems — only 2 weeks until finals.'),
                  (Icons.check_circle_outline, AppColors.success,
                      'All quizzes submitted on time this semester.'),
                ].map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                                color: item.$2.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10)),
                            child: Icon(item.$1,
                                color: item.$2, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(item.$3,
                                style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                    height: 1.4)),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _barGroup(int x, double y) => BarChartGroupData(
        x: x,
        barRods: [
          BarChartRodData(
            toY: y,
            width: 28,
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6)),
            gradient: LinearGradient(
              colors: [AppColors.secondary, AppColors.primary],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
        ],
      );
}
