import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_theme.dart';
import '../models.dart';
import '../common_widgets.dart';

// ─────────────────────────────────────────────
// INTERNSHIP LISTINGS SCREEN
// ─────────────────────────────────────────────
class InternshipListingsScreen extends StatefulWidget {
  const InternshipListingsScreen({Key? key}) : super(key: key);

  @override
  State<InternshipListingsScreen> createState() =>
      _InternshipListingsScreenState();
}

class _InternshipListingsScreenState
    extends State<InternshipListingsScreen> {
  bool _isLoading = true;
  String _selectedFilter = 'All';
  final List<String> _filters = [
    'All',
    'Tech',
    'Finance',
    'Design',
    'Remote',
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 700),
        () => setState(() => _isLoading = false));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Internship Listings',
        showBack: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search companies, roles...',
                    hintStyle: GoogleFonts.inter(
                        color: AppColors.textSecondary, fontSize: 14),
                    prefixIcon: Icon(Icons.search,
                        color: AppColors.textSecondary, size: 20),
                    suffixIcon: Icon(Icons.tune_outlined,
                        color: AppColors.primary, size: 20),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((f) {
                      final selected = _selectedFilter == f;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedFilter = f),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 7),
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
                          child: Text(f,
                              style: GoogleFonts.inter(
                                  color: selected
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  fontSize: 13)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: 4,
                    itemBuilder: (_, __) => const LoadingCard())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Featured Banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.secondary,
                              AppColors.primary,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text('🎯 New Listings',
                                      style: GoogleFonts.inter(
                                          color: Colors.white70,
                                          fontSize: 12)),
                                  Text('24 roles added\nthis week',
                                      style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 18,
                                          height: 1.3)),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 7),
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    child: Text('Browse All',
                                        style: GoogleFonts.inter(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(Icons.work_outline,
                                color: Colors.white.withOpacity(0.3),
                                size: 80),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      SectionHeader(
                          title: 'Recommended for You', actionText: ''),
                      const SizedBox(height: 8),
                      ...SampleData.internships
                          .map((i) => _InternshipCard(internship: i)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _InternshipCard extends StatefulWidget {
  final Internship internship;
  const _InternshipCard({required this.internship});

  @override
  State<_InternshipCard> createState() => _InternshipCardState();
}

class _InternshipCardState extends State<_InternshipCard> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final i = widget.internship;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Company Logo placeholder
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Center(
                  child: Text(
                    i.company.substring(0, 2).toUpperCase(),
                    style: GoogleFonts.poppins(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(i.displayTitle,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                    Text(i.company,
                        style: GoogleFonts.inter(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _saved = !_saved),
                child: Icon(
                    _saved ? Icons.bookmark : Icons.bookmark_border,
                    color: _saved ? AppColors.primary : AppColors.textSecondary,
                    size: 22),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _chip(Icons.location_on_outlined, i.location),
              _chip(Icons.access_time_outlined, i.duration),
              _chip(Icons.attach_money, i.stipend),
              if (i.isRemote) _chip(Icons.wifi_outlined, 'Remote'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Apply by',
                        style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppColors.textSecondary)),
                    Text(
                        '${i.deadline.day} ${_monthName(i.deadline.month)} ${i.deadline.year}',
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _daysLeft(i.deadline) <= 3
                                ? AppColors.error
                                : AppColors.textPrimary)),
                    Text('${_daysLeft(i.deadline)} days left',
                        style: GoogleFonts.inter(
                            fontSize: 11,
                            color: _daysLeft(i.deadline) <= 3
                                ? AppColors.error
                                : AppColors.textSecondary)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _showApplyDialog(context, i),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                ),
                child: Text('Apply Now',
                    style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      );

  void _showApplyDialog(BuildContext context, Internship i) {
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
              Text('Apply to ${i.company}',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700, fontSize: 18)),
              Text(i.displayTitle,
                  style: GoogleFonts.inter(
                      color: AppColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 20),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Cover Letter (optional)',
                  hintText:
                      'Why are you a good fit for this role?',
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border)),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.attach_file, size: 18),
                  const SizedBox(width: 8),
                  Text('Attach Resume (PDF)',
                      style: GoogleFonts.inter(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500)),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Application submitted!',
                            style: GoogleFonts.inter(
                                color: Colors.white)),
                        backgroundColor: AppColors.success,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text('Submit Application',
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

  int _daysLeft(DateTime deadline) =>
      deadline.difference(DateTime.now()).inDays;

  String _monthName(int m) => const [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ][m];
}

// ─────────────────────────────────────────────
// APPLICATION TRACKING SCREEN
// ─────────────────────────────────────────────
class ApplicationTrackingScreen extends StatefulWidget {
  const ApplicationTrackingScreen({Key? key}) : super(key: key);

  @override
  State<ApplicationTrackingScreen> createState() =>
      _ApplicationTrackingScreenState();
}

class _ApplicationTrackingScreenState
    extends State<ApplicationTrackingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apps = SampleData.applications;
    final pending =
        apps.where((a) => a.status == 'Applied').toList();
    final review =
        apps.where((a) => a.status == 'Under Review').toList();
    final interview =
        apps.where((a) => a.status == 'Interview').toList();
    final rejected =
        apps.where((a) => a.status == 'Rejected').toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
          title: 'Application Tracker', showBack: true),
      body: Column(
        children: [
          // Stats Row
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _statBox('${apps.length}', 'Total', AppColors.primary),
                _statBox('${pending.length}', 'Applied', AppColors.secondary),
                _statBox('${review.length + interview.length}', 'Active',
                    AppColors.warning),
                _statBox('${rejected.length}', 'Rejected', AppColors.error),
              ],
            ),
          ),

          // Pipeline Visual
          Container(
            color: Colors.white,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pipeline',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      _pipeBar(pending.length, apps.length,
                          AppColors.secondary, 'Applied'),
                      _pipeBar(review.length, apps.length,
                          AppColors.warning, 'Review'),
                      _pipeBar(interview.length, apps.length,
                          AppColors.success, 'Interview'),
                      _pipeBar(rejected.length, apps.length,
                          AppColors.error, 'Rejected'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: AppColors.border),

          // Tabs
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelStyle: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 12),
              unselectedLabelStyle:
                  GoogleFonts.inter(fontSize: 12),
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              indicatorWeight: 2.5,
              tabs: [
                Tab(text: 'Applied (${pending.length})'),
                Tab(text: 'Review (${review.length})'),
                Tab(text: 'Interview (${interview.length})'),
                Tab(text: 'Rejected (${rejected.length})'),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _AppList(applications: pending),
                _AppList(applications: review),
                _AppList(applications: interview),
                _AppList(applications: rejected),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/career/internships'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Add Application',
            style: GoogleFonts.inter(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _statBox(String value, String label, Color color) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(value,
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: color)),
              Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
      );

  Widget _pipeBar(int count, int total, Color color, String label) {
    if (total == 0) return const SizedBox.shrink();
    return Expanded(
      flex: count == 0 ? 0 : count,
      child: count == 0
          ? const SizedBox.shrink()
          : Container(
              height: 28,
              color: color,
              alignment: Alignment.center,
              child: Text(count.toString(),
                  style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12)),
            ),
    );
  }
}

class _AppList extends StatelessWidget {
  final List<Application> applications;
  const _AppList({required this.applications});

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) {
      return EmptyState(
          icon: Icons.work_outline,
          title: 'No applications here',
          subtitle: 'Applications in this stage will appear here');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: applications.length,
      itemBuilder: (_, i) => _AppCard(application: applications[i]),
    );
  }
}

class _AppCard extends StatelessWidget {
  final Application application;
  const _AppCard({required this.application});

  Color get _statusColor {
    switch (application.status) {
      case 'Applied':
        return AppColors.secondary;
      case 'Under Review':
        return AppColors.warning;
      case 'Interview':
        return AppColors.success;
      case 'Rejected':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData get _statusIcon {
    switch (application.status) {
      case 'Applied':
        return Icons.send_outlined;
      case 'Under Review':
        return Icons.pending_outlined;
      case 'Interview':
        return Icons.calendar_today_outlined;
      case 'Rejected':
        return Icons.cancel_outlined;
      default:
        return Icons.circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    application.company.substring(0, 2).toUpperCase(),
                    style: GoogleFonts.poppins(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(application.displayPosition,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    Text(application.company,
                        style: GoogleFonts.inter(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_statusIcon, size: 12, color: _statusColor),
                    const SizedBox(width: 4),
                    Text(application.status,
                        style: GoogleFonts.inter(
                            fontSize: 11,
                            color: _statusColor,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                _infoCol('Applied',
                    '${application.appliedDate.day}/${application.appliedDate.month}/${application.appliedDate.year}'),
                _divider(),
                _infoCol('Type', application.type ?? application.role),
                _divider(),
                _infoCol('Stipend', application.stipend ?? 'N/A'),
              ],
            ),
          ),
          if (application.nextStep != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.arrow_forward_ios,
                    size: 12, color: AppColors.primary),
                const SizedBox(width: 6),
                Text('Next: ${application.nextStep!}',
                    style: GoogleFonts.inter(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                        fontSize: 12)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoCol(String label, String value) => Expanded(
        child: Column(
          children: [
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 10, color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 12, fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      );

  Widget _divider() => Container(
      width: 1, height: 30, color: AppColors.border);
}
