import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_theme.dart';
import '../common_widgets.dart';

class OfflineSyncScreen extends StatefulWidget {
  const OfflineSyncScreen({Key? key}) : super(key: key);

  @override
  State<OfflineSyncScreen> createState() => _OfflineSyncScreenState();
}

class _OfflineSyncScreenState extends State<OfflineSyncScreen>
    with SingleTickerProviderStateMixin {
  bool _isSyncing = false;
  bool _isOnline = true;
  DateTime _lastSync = DateTime.now().subtract(const Duration(minutes: 18));
  double _syncProgress = 0;
  late AnimationController _rotateController;

  final List<Map<String, dynamic>> _syncItems = [
    {
      'label': 'Assignments',
      'count': 8,
      'status': 'synced',
      'icon': Icons.assignment_outlined
    },
    {
      'label': 'Subjects',
      'count': 6,
      'status': 'synced',
      'icon': Icons.book_outlined
    },
    {
      'label': 'GPA Records',
      'count': 7,
      'status': 'synced',
      'icon': Icons.bar_chart_outlined
    },
    {
      'label': 'Group Chats',
      'count': 24,
      'status': 'pending',
      'icon': Icons.chat_outlined
    },
    {
      'label': 'Notifications',
      'count': 3,
      'status': 'pending',
      'icon': Icons.notifications_outlined
    },
    {
      'label': 'Study Habits',
      'count': 5,
      'status': 'synced',
      'icon': Icons.checklist_outlined
    },
  ];

  @override
  void initState() {
    super.initState();
    _rotateController = AnimationController(
        vsync: this, duration: const Duration(seconds: 1))
      ..repeat();
  }

  @override
  void dispose() {
    _rotateController.dispose();
    super.dispose();
  }

  Future<void> _startSync() async {
    if (_isSyncing || !_isOnline) return;
    setState(() {
      _isSyncing = true;
      _syncProgress = 0;
    });

    for (int i = 0; i <= 100; i += 5) {
      await Future.delayed(const Duration(milliseconds: 60));
      if (mounted) setState(() => _syncProgress = i / 100);
    }

    // Mark pending as synced
    for (int i = 0; i < _syncItems.length; i++) {
      if (_syncItems[i]['status'] == 'pending') {
        await Future.delayed(const Duration(milliseconds: 200));
        if (mounted) setState(() => _syncItems[i]['status'] = 'synced');
      }
    }

    if (mounted) {
      setState(() {
        _isSyncing = false;
        _lastSync = DateTime.now();
      });
    }
  }

  String get _lastSyncText {
    final diff = DateTime.now().difference(_lastSync);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount =
        _syncItems.where((i) => i['status'] == 'pending').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Offline & Sync', showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Connection Status Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _isOnline
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: _isOnline
                        ? AppColors.success.withOpacity(0.3)
                        : AppColors.error.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _isOnline
                              ? AppColors.success
                              : AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isOnline ? Icons.wifi : Icons.wifi_off,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isOnline ? 'Connected' : 'Offline Mode',
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                  color: _isOnline
                                      ? AppColors.success
                                      : AppColors.error),
                            ),
                            Text(
                              _isOnline
                                  ? 'All features available'
                                  : 'Working from local cache',
                              style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isOnline,
                        onChanged: (v) => setState(() => _isOnline = v),
                        activeColor: AppColors.success,
                      ),
                    ],
                  ),
                  if (_isOnline) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _connectionStat(
                            'Last Sync', _lastSyncText, Icons.sync),
                        _connectionStat(
                            'Pending', '$pendingCount items', Icons.pending),
                        _connectionStat(
                            'Storage', '24 MB', Icons.storage_outlined),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Sync Progress
            if (_isSyncing)
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        RotationTransition(
                          turns: _rotateController,
                          child: Icon(Icons.sync,
                              color: AppColors.primary, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text('Syncing...',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.primary)),
                        const Spacer(),
                        Text(
                            '${(_syncProgress * 100).toInt()}%',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: _syncProgress,
                        minHeight: 8,
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Syncing your latest changes to Firebase...',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary)),
                  ],
                ),
              ),

            // Sync Now Button
            if (!_isSyncing) ...[
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isOnline ? _startSync : null,
                  icon: const Icon(Icons.sync, color: Colors.white),
                  label: Text(
                    _isOnline ? 'Sync Now' : 'Unavailable Offline',
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isOnline ? AppColors.primary : AppColors.textSecondary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Sync Items
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sync Status',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                      '$pendingCount item${pendingCount != 1 ? 's' : ''} pending sync',
                      style: GoogleFonts.inter(
                          fontSize: 12,
                          color: pendingCount > 0
                              ? AppColors.warning
                              : AppColors.success)),
                  const SizedBox(height: 14),
                  ..._syncItems.map((item) => _SyncItem(item: item)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Offline Data Info
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Local Storage',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 12),
                  _storageBar('SQLite Database', 18.4, 100, AppColors.primary),
                  const SizedBox(height: 10),
                  _storageBar(
                      'Cached Images', 4.2, 100, AppColors.secondary),
                  const SizedBox(height: 10),
                  _storageBar(
                      'Downloaded Files', 1.8, 100, AppColors.accent),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Used',
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600)),
                      Text('24.4 MB',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _showClearCacheDialog(),
                    icon: Icon(Icons.delete_outline,
                        color: AppColors.error, size: 18),
                    label: Text('Clear Cache',
                        style: GoogleFonts.inter(
                            color: AppColors.error,
                            fontWeight: FontWeight.w500)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.error),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Auto Sync Info
            AppCard(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.info_outline,
                        color: AppColors.secondary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Auto-Sync Enabled',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                        Text(
                            'Your data syncs every 30 minutes when connected to the internet.',
                            style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _connectionStat(String label, String value, IconData icon) =>
      Column(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(height: 4),
          Text(value,
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600, fontSize: 13)),
          Text(label,
              style: GoogleFonts.inter(
                  fontSize: 11, color: AppColors.textSecondary)),
        ],
      );

  Widget _storageBar(String label, double used, double total, Color color) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: GoogleFonts.inter(fontSize: 13)),
              Text('${used.toStringAsFixed(1)} MB',
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: color)),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: used / total,
              minHeight: 6,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      );

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text('Clear Cache?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(
            'This will remove all cached images and temporary files. Your data will remain safe.',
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
            child: Text('Clear',
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _SyncItem extends StatelessWidget {
  final Map<String, dynamic> item;
  const _SyncItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final isSynced = item['status'] == 'synced';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10)),
            child: Icon(item['icon'] as IconData,
                color: AppColors.textSecondary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['label'] as String,
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.w500, fontSize: 13)),
                Text('${item['count']} records',
                    style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isSynced
                  ? AppColors.success.withOpacity(0.1)
                  : AppColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                    isSynced
                        ? Icons.check_circle_outline
                        : Icons.pending_outlined,
                    size: 12,
                    color: isSynced ? AppColors.success : AppColors.warning),
                const SizedBox(width: 4),
                Text(
                    isSynced ? 'Synced' : 'Pending',
                    style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSynced
                            ? AppColors.success
                            : AppColors.warning)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
