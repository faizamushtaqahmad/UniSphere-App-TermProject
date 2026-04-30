import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_theme.dart';
import '../common_widgets.dart';

// ─────────────────────────────────────────────
// PROFILE SCREEN
// ─────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  final _nameController =
      TextEditingController(text: 'Faiza Mushtaq');
  final _emailController =
      TextEditingController(text: 'faizamushtaqahmad@gmail.com');
  final _programController =
      TextEditingController(text: 'BS Software Engineering ');
  final _universityController =
      TextEditingController(text: 'Superior University ');
  final _batchController =
      TextEditingController(text: '2023–2027');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _programController.dispose();
    _universityController.dispose();
    _batchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Profile Header
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: Icon(
                    _isEditing ? Icons.check_rounded : Icons.edit_outlined,
                    color: Colors.white),
                onPressed: () => setState(() => _isEditing = !_isEditing),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Stack(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.accent,
                                  AppColors.accent.withOpacity(0.6)
                                ],
                              ),
                              border: Border.all(
                                  color: Colors.white, width: 3),
                            ),
                            child: Center(
                              child: Text('FM',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                          if (_isEditing)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: AppColors.primary,
                                        width: 2)),
                                child: Icon(Icons.camera_alt,
                                    size: 14,
                                    color: AppColors.primary),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text('Faiza Mushtaq',
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700)),
                      Text('BS Software Engineering • Semester 6',
                          style: GoogleFonts.inter(
                              color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Stats Row
                  Row(
                    children: [
                      Expanded(
                          child: _quickStat('3.8', 'CGPA',
                              Icons.school_outlined, AppColors.primary)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _quickStat('83', 'Credits',
                              Icons.check_circle_outline, AppColors.secondary)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _quickStat('6', 'Subjects',
                              Icons.book_outlined, AppColors.accent)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Personal Info
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Personal Information',
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15)),
                            if (_isEditing)
                              Text('Tap fields to edit',
                                  style: GoogleFonts.inter(
                                      color: AppColors.secondary,
                                      fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _infoField(Icons.person_outline, 'Full Name',
                            _nameController, _isEditing),
                        AppDivider(),
                        _infoField(Icons.email_outlined, 'Email',
                            _emailController, _isEditing),
                        AppDivider(),
                        _infoField(Icons.school_outlined, 'Program',
                            _programController, _isEditing),
                        AppDivider(),
                        _infoField(Icons.account_balance_outlined,
                            'University', _universityController, _isEditing),
                        AppDivider(),
                        _infoField(Icons.calendar_today_outlined, 'Batch',
                            _batchController, _isEditing),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Achievements
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Achievements',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 15)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _badge('🏆', 'Dean\'s List', AppColors.warning),
                            _badge('🔥', '30-Day Streak', AppColors.accent),
                            _badge('📚', '100 Hours Study', AppColors.primary),
                            _badge('⭐', 'Perfect Attendance', AppColors.success),
                            _badge('🚀', 'Early Submitter', AppColors.secondary),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Links
                  AppCard(
                    child: Column(
                      children: [
                        _profileLink(Icons.settings_outlined, 'Settings',
                            () => Navigator.pushNamed(context, '/settings')),
                        AppDivider(),
                        _profileLink(Icons.help_outline, 'Help & Support',
                            () {}),
                        AppDivider(),
                        _profileLink(Icons.privacy_tip_outlined,
                            'Privacy Policy', () {}),
                        AppDivider(),
                        _profileLink(
                          Icons.logout_outlined,
                          'Sign Out',
                          () => _showLogoutDialog(context),
                          color: AppColors.error,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('UniSphere v1.0.0',
                      style: GoogleFonts.inter(
                          color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickStat(
          String value, String label, IconData icon, Color color) =>
      AppCard(
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(value,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: color)),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      );

  Widget _infoField(IconData icon, String label,
      TextEditingController controller, bool editing) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.textSecondary)),
                  editing
                      ? TextField(
                          controller: controller,
                          style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500),
                          decoration: const InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero),
                        )
                      : Text(controller.text,
                          style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            if (editing)
              Icon(Icons.edit, size: 14, color: AppColors.secondary),
          ],
        ),
      );

  Widget _badge(String emoji, String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color)),
          ],
        ),
      );

  Widget _profileLink(IconData icon, String label, VoidCallback onTap,
          {Color? color}) =>
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(icon,
                  size: 20,
                  color: color ?? AppColors.textSecondary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label,
                    style: GoogleFonts.inter(
                        fontSize: 14,
                        color: color ?? AppColors.textPrimary,
                        fontWeight: FontWeight.w500)),
              ),
              Icon(Icons.chevron_right,
                  size: 18, color: AppColors.textSecondary),
            ],
          ),
        ),
      );

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text('Sign Out',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(
            'Are you sure you want to sign out? Your offline data will remain.',
            style: GoogleFonts.inter(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.inter(
                    color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login', (_) => false);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: Text('Sign Out',
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SETTINGS SCREEN
// ─────────────────────────────────────────────
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _assignmentReminders = true;
  bool _classReminders = true;
  bool _darkMode = false;
  bool _offlineMode = false;
  bool _autoSync = true;
  String _syncFrequency = 'Every 30 minutes';
  String _language = 'English';
  String _dateFormat = 'DD/MM/YYYY';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Settings', showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Account Section
          _sectionHeader('Account'),
          AppCard(
            child: Column(
              children: [
                _settingNavItem(
                  Icons.person_outline,
                  'Edit Profile',
                  'Update your personal information',
                  () => Navigator.pushNamed(context, '/profile'),
                ),
                AppDivider(),
                _settingNavItem(
                  Icons.lock_outline,
                  'Change Password',
                  'Update your account password',
                  () {},
                ),
                AppDivider(),
                _settingNavItem(
                  Icons.security_outlined,
                  'Two-Factor Authentication',
                  'Add extra security to your account',
                  () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Notifications
          _sectionHeader('Notifications'),
          AppCard(
            child: Column(
              children: [
                _switchTile(
                  Icons.notifications_outlined,
                  'Push Notifications',
                  'Get notified on your device',
                  _pushNotifications,
                  (v) => setState(() => _pushNotifications = v),
                ),
                AppDivider(),
                _switchTile(
                  Icons.email_outlined,
                  'Email Notifications',
                  'Receive summary emails',
                  _emailNotifications,
                  (v) => setState(() => _emailNotifications = v),
                ),
                AppDivider(),
                _switchTile(
                  Icons.assignment_outlined,
                  'Assignment Reminders',
                  'Alert before deadline approaches',
                  _assignmentReminders,
                  (v) => setState(() => _assignmentReminders = v),
                ),
                AppDivider(),
                _switchTile(
                  Icons.class_outlined,
                  'Class Reminders',
                  'Notify before class starts',
                  _classReminders,
                  (v) => setState(() => _classReminders = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Appearance
          _sectionHeader('Appearance'),
          AppCard(
            child: Column(
              children: [
                _switchTile(
                  Icons.dark_mode_outlined,
                  'Dark Mode',
                  'Switch to dark theme',
                  _darkMode,
                  (v) => setState(() => _darkMode = v),
                ),
                AppDivider(),
                _dropdownTile(
                  Icons.language_outlined,
                  'Language',
                  _language,
                  ['English', 'Urdu', 'Arabic', 'French'],
                  (v) => setState(() => _language = v!),
                ),
                AppDivider(),
                _dropdownTile(
                  Icons.date_range_outlined,
                  'Date Format',
                  _dateFormat,
                  ['DD/MM/YYYY', 'MM/DD/YYYY', 'YYYY-MM-DD'],
                  (v) => setState(() => _dateFormat = v!),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Data & Sync
          _sectionHeader('Data & Sync'),
          AppCard(
            child: Column(
              children: [
                _switchTile(
                  Icons.cloud_off_outlined,
                  'Offline Mode',
                  'Work without internet connection',
                  _offlineMode,
                  (v) => setState(() => _offlineMode = v),
                ),
                AppDivider(),
                _switchTile(
                  Icons.sync_outlined,
                  'Auto Sync',
                  'Automatically sync when online',
                  _autoSync,
                  (v) => setState(() => _autoSync = v),
                ),
                AppDivider(),
                _dropdownTile(
                  Icons.schedule_outlined,
                  'Sync Frequency',
                  _syncFrequency,
                  [
                    'Every 15 minutes',
                    'Every 30 minutes',
                    'Every hour',
                    'Manual only'
                  ],
                  (v) => setState(() => _syncFrequency = v!),
                ),
                AppDivider(),
                _settingNavItem(
                  Icons.storage_outlined,
                  'Manage Offline Data',
                  'View and clear cached data',
                  () => Navigator.pushNamed(context, '/sync'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // About
          _sectionHeader('About'),
          AppCard(
            child: Column(
              children: [
                _settingNavItem(Icons.info_outline, 'App Version',
                    'UniSphere v1.0.0', () {}),
                AppDivider(),
                _settingNavItem(Icons.description_outlined, 'Terms of Service',
                    'Read our terms', () {}),
                AppDivider(),
                _settingNavItem(Icons.privacy_tip_outlined, 'Privacy Policy',
                    'How we handle your data', () {}),
                AppDivider(),
                _settingNavItem(
                    Icons.star_outline, 'Rate the App', 'Share your feedback', () {}),
                AppDivider(),
                _settingNavItem(Icons.bug_report_outlined, 'Report a Bug',
                    'Help us improve', () {}),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Danger Zone
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Danger Zone',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppColors.error)),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => _showDeleteDialog(),
                  child: Row(
                    children: [
                      Icon(Icons.delete_forever_outlined,
                          color: AppColors.error, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Delete Account',
                                style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.error)),
                            Text('Permanently remove your data',
                                style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(title.toUpperCase(),
            style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.8)),
      );

  Widget _switchTile(IconData icon, String title, String subtitle,
      bool value, ValueChanged<bool> onChanged) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.inter(
                          fontWeight: FontWeight.w500, fontSize: 14)),
                  Text(subtitle,
                      style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.textSecondary)),
                ],
              ),
            ),
            Switch(
                value: value,
                onChanged: onChanged,
                activeColor: AppColors.primary),
          ],
        ),
      );

  Widget _settingNavItem(
      IconData icon, String title, String subtitle, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10)),
                child:
                    Icon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: GoogleFonts.inter(
                            fontWeight: FontWeight.w500,
                            fontSize: 14)),
                    Text(subtitle,
                        style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  size: 18, color: AppColors.textSecondary),
            ],
          ),
        ),
      );

  Widget _dropdownTile(IconData icon, String title, String value,
      List<String> options, ValueChanged<String?> onChanged) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title,
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w500, fontSize: 14)),
            ),
            DropdownButton<String>(
              value: value,
              underline: const SizedBox.shrink(),
              style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600),
              items: options
                  .map((o) => DropdownMenuItem(
                      value: o,
                      child: Text(o, style: GoogleFonts.inter(fontSize: 13))))
                  .toList(),
              onChanged: onChanged,
            ),
          ],
        ),
      );

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Account?',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.error)),
        content: Text(
            'This will permanently delete all your data, grades, assignments, and progress. This action cannot be undone.',
            style:
                GoogleFonts.inter(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.inter(
                    color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: Text('Delete',
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
