import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../models/settings_model.dart';
import '../models/subject_model.dart';
import '../providers/filter_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/subject_provider.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final subjects = ref.watch(subjectListProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          'Pengaturan',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          // 1. Profil Siswa SMK
          _buildSectionHeader(context, title: 'Profil Siswa SMK', icon: Icons.person_rounded),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: () => _showAvatarPickerSheet(context, ref, settings, isDark),
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: settings.avatar.gradient,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: settings.avatar.gradient.first.withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            settings.avatar.icon,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -1,
                        right: -1,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryEmerald,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: cardColor,
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        settings.studentName,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        settings.vocationalMajor,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primaryEmerald,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _showEditProfileDialog(context, ref, settings),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  color: AppColors.primaryEmerald,
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 2. Tampilan Aplikasi (Theme Mode)
          _buildSectionHeader(context, title: 'Tampilan Aplikasi', icon: Icons.palette_rounded),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Tema Layar',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildThemeOptionCard(
                        context,
                        ref: ref,
                        title: 'Mode Gelap',
                        subtitle: 'Deep Slate (#0F172A)',
                        icon: Icons.nightlight_round,
                        isSelected: settings.themeMode == ThemeMode.dark,
                        targetMode: ThemeMode.dark,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildThemeOptionCard(
                        context,
                        ref: ref,
                        title: 'Mode Terang',
                        subtitle: 'Off-White (#F8FAFC)',
                        icon: Icons.wb_sunny_rounded,
                        isSelected: settings.themeMode == ThemeMode.light,
                        targetMode: ThemeMode.light,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 3. Suara & Notifikasi Peringatan Tugas
          _buildSectionHeader(
            context,
            title: 'Suara & Notifikasi Tugas',
            icon: Icons.volume_up_rounded,
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Slider Kekuatan Suara
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          settings.soundVolume == 0 || !settings.enableSound
                              ? Icons.volume_off_rounded
                              : (settings.soundVolume < 0.5
                                  ? Icons.volume_down_rounded
                                  : Icons.volume_up_rounded),
                          size: 20,
                          color: AppColors.primaryEmerald,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Kekuatan Suara Notifikasi',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${(settings.soundVolume * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryEmerald,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primaryEmerald,
                    inactiveTrackColor: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0),
                    thumbColor: AppColors.primaryEmerald,
                    overlayColor: AppColors.primaryEmerald.withValues(alpha: 0.15),
                    trackHeight: 4,
                  ),
                  child: Slider(
                    value: settings.soundVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    onChanged: (val) {
                      ref.read(settingsProvider.notifier).setSoundVolume(val);
                      if (val > 0 && !settings.enableSound) {
                        ref.read(settingsProvider.notifier).toggleSound(true);
                      }
                    },
                  ),
                ),

                const Divider(height: 24),

                // Toggle Bunyi Suara
                _buildSwitchTile(
                  title: 'Bunyikan Alarm Suara',
                  subtitle: 'Mainkan nada dering saat notifikasi tugas muncul',
                  value: settings.enableSound,
                  onChanged: (val) {
                    ref.read(settingsProvider.notifier).toggleSound(val);
                  },
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),

                const SizedBox(height: 12),

                // Toggle Getar
                _buildSwitchTile(
                  title: 'Getar Saat Notifikasi',
                  subtitle: 'Getarkan perangkat ketika batas deadline tiba',
                  value: settings.enableVibration,
                  onChanged: (val) {
                    ref.read(settingsProvider.notifier).toggleVibration(val);
                  },
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),

                const Divider(height: 24),

                // Toggle Notifikasi Harian 24 Jam
                _buildSwitchTile(
                  title: 'Pengingat Harian (Setiap 24 Jam)',
                  subtitle: 'Kirim notifikasi rutin berkala jika tenggat masih lama',
                  value: settings.enableDailyReminder,
                  onChanged: (val) {
                    ref.read(settingsProvider.notifier).toggleDailyReminder(val);
                  },
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),

                const SizedBox(height: 12),

                // Jam Pengingat Harian
                InkWell(
                  onTap: () => _pickDailyReminderTime(context, ref, settings),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceElevated : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              size: 18,
                              color: AppColors.primaryEmerald,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Jam Pengingat Harian',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${settings.dailyReminderHour.toString().padLeft(2, '0')}:${settings.dailyReminderMinute.toString().padLeft(2, '0')} WIB',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryEmerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Toggle Peringatan Mendesak H-2 Jam
                _buildSwitchTile(
                  title: 'Peringatan Darurat (H-2 Jam)',
                  subtitle: 'Alarm darurat dengan prioritas tinggi sebelum pengumpulan',
                  value: settings.enableUrgentReminder,
                  onChanged: (val) {
                    ref.read(settingsProvider.notifier).toggleUrgentReminder(val);
                  },
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),

                const Divider(height: 24),

                // Tombol Uji Coba Notifikasi Pop-Up Langsung
                InkWell(
                  onTap: () async {
                    await NotificationService.showHeadsUpTestNotification();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          '🔔 Notifikasi pop-up & suara berhasil dikirim ke layar HP!',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryEmerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primaryEmerald.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_rounded,
                          size: 20,
                          color: AppColors.primaryEmerald,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Uji Coba Notifikasi Pop-Up & Suara',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Ketuk untuk menguji alarm suara & pop-up banner di HP',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.play_circle_fill_rounded,
                          color: AppColors.primaryEmerald,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 4. Kelola Mata Pelajaran
          _buildSectionHeader(
            context,
            title: 'Kelola Mata Pelajaran',
            icon: Icons.menu_book_rounded,
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: _buildActionTile(
              icon: Icons.delete_sweep_rounded,
              iconColor: AppColors.priorityMedium,
              title: 'Hapus Mata Pelajaran',
              subtitle:
                  '${subjects.length} mapel aktif • Ketuk untuk memilih mapel yang ingin dihapus',
              onTap: () => _showManageSubjectsSheet(context, isDark),
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
          ),

          const SizedBox(height: 22),

          // 5. Manajemen Data & Pemeliharaan
          _buildSectionHeader(
            context,
            title: 'Data & Pemeliharaan',
            icon: Icons.storage_rounded,
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _buildActionTile(
                  icon: Icons.cleaning_services_rounded,
                  iconColor: const Color(0xFF6366F1),
                  title: 'Hapus Tugas yang Sudah Selesai',
                  subtitle: 'Bersihkan riwayat tugas yang telah selesai dikerjakan',
                  onTap: () => _showClearCompletedDialog(context, ref),
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
                const Divider(height: 20),
                _buildActionTile(
                  icon: Icons.refresh_rounded,
                  iconColor: AppColors.priorityUrgent,
                  title: 'Reset Seluruh Data Aplikasi',
                  subtitle: 'Hapus seluruh data tugas, log aktivitas, dan pengaturan',
                  onTap: () => _showResetAllDialog(context, ref),
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 5. Tentang Aplikasi
          Center(
            child: Column(
              children: [
                Text(
                  'TugasKu Mobile • Versi 1.2.0 (SMK Edition)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Penyimpanan Lokal Offline-First (Hive & SQLite)',
                  style: TextStyle(
                    fontSize: 10,
                    color: textSecondary.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primaryEmerald),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOptionCard(
    BuildContext context, {
    required WidgetRef ref,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required ThemeMode targetMode,
    required bool isDark,
  }) {
    return InkWell(
      onTap: () {
        ref.read(settingsProvider.notifier).setThemeMode(targetMode);
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryEmerald.withValues(alpha: 0.12)
              : (isDark ? AppColors.darkSurfaceElevated : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primaryEmerald : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected
                  ? AppColors.primaryEmerald
                  : (isDark ? Colors.white70 : Colors.black54),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? AppColors.primaryEmerald
                    : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 9,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.primaryEmerald,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDailyReminderTime(
    BuildContext context,
    WidgetRef ref,
    AppSettingsModel settings,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.dailyReminderHour,
        minute: settings.dailyReminderMinute,
      ),
      helpText: 'Pilih Waktu Pengingat Harian',
      cancelText: 'Batal',
      confirmText: 'Simpan',
    );

    if (picked != null) {
      ref
          .read(settingsProvider.notifier)
          .setDailyReminderTime(picked.hour, picked.minute);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Waktu pengingat harian diatur ke ${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')} WIB',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
    AppSettingsModel settings,
  ) {
    final nameController = TextEditingController(text: settings.studentName);
    final majorController = TextEditingController(text: settings.vocationalMajor);

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Edit Profil Siswa SMK'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap Siswa',
                prefixIcon: Icon(Icons.badge_rounded, size: 18),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: majorController,
              decoration: const InputDecoration(
                labelText: 'Program Keahlian / Jurusan',
                prefixIcon: Icon(Icons.school_rounded, size: 18),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryEmerald,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final newName = nameController.text.trim();
              final newMajor = majorController.text.trim();
              if (newName.isNotEmpty) {
                ref.read(settingsProvider.notifier).updateProfile(
                      newName,
                      newMajor.isNotEmpty ? newMajor : settings.vocationalMajor,
                    );
              }
              Navigator.pop(dialogCtx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showClearCompletedDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Bersihkan Tugas Selesai?'),
        content: const Text(
          'Semua tugas yang telah Anda tandai selesai akan dihapus permanen untuk merapikan daftar tugas.',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await ref.read(taskListProvider.notifier).clearCompletedTasks();

              if (!dialogCtx.mounted) return;
              Navigator.pop(dialogCtx);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tugas yang selesai berhasil dibersihkan!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Bersihkan'),
          ),
        ],
      ),
    );
  }

  void _showResetAllDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Reset Seluruh Data?'),
        content: const Text(
          'Perhatian: Seluruh data tugas, jadwal notifikasi, dan pengaturan akan dihapus dan dikembalikan ke kondisi awal.',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.priorityUrgent,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await NotificationService.cancelAllNotifications();
              await StorageService.resetAllData();
              await ref.read(taskListProvider.notifier).resetAllTasks();
              await ref.read(subjectListProvider.notifier).restoreDefaultSubjects();
              ref.read(selectedSubjectProvider.notifier).state = null;
              ref.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark);

              if (context.mounted) {
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Seluruh data berhasil di-reset ke kondisi awal.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showAvatarPickerSheet(
    BuildContext context,
    WidgetRef ref,
    AppSettingsModel settings,
    bool isDark,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetCtx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pilih Foto Profil Kejuruan',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(bottomSheetCtx),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Sesuaikan ikon profil dengan bidang keahlian SMK kamu.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
              ),
              const SizedBox(height: 18),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: SMKAvatars.presets.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemBuilder: (ctx, index) {
                  final preset = SMKAvatars.presets[index];
                  final isSelected = settings.avatarIndex == preset.id;

                  return GestureDetector(
                    onTap: () {
                      ref.read(settingsProvider.notifier).setAvatarIndex(preset.id);
                      Navigator.pop(bottomSheetCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Foto profil berhasil diubah: ${preset.label}'),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: preset.gradient,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? Colors.white : Colors.transparent,
                              width: isSelected ? 2.5 : 0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: preset.gradient.first.withValues(
                                  alpha: isSelected ? 0.5 : 0.25,
                                ),
                                blurRadius: isSelected ? 10 : 4,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(preset.icon, color: Colors.white, size: 26),
                              if (isSelected)
                                Positioned(
                                  top: 3,
                                  right: 3,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      size: 10,
                                      color: AppColors.primaryEmeraldDark,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          preset.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primaryEmerald
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showManageSubjectsSheet(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Consumer(
              builder: (consumerCtx, ref, _) {
                final allSubjects = ref.watch(subjectListProvider);
                final produktif = allSubjects
                    .where((s) => s.category == SubjectCategory.produktif)
                    .toList();
                final umum = allSubjects
                    .where((s) => s.category == SubjectCategory.umum)
                    .toList();

                final defaultIds =
                    SubjectModel.defaultSubjects.map((s) => s.id).toSet();
                final currentIds = allSubjects.map((s) => s.id).toSet();
                final hasMissingDefaults =
                    defaultIds.any((id) => !currentIds.contains(id));

                final textPrimary = isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary;
                final textSecondary = isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary;
                final borderColor =
                    isDark ? AppColors.darkBorder : AppColors.lightBorder;

                return Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.priorityMedium
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              color: AppColors.priorityMedium,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kelola Mata Pelajaran',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: textPrimary,
                                  ),
                                ),
                                Text(
                                  'Pilih mapel yang tidak diperlukan untuk dihapus',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetCtx),
                            icon: Icon(
                              Icons.close_rounded,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (hasMissingDefaults)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () async {
                              await ref
                                  .read(subjectListProvider.notifier)
                                  .restoreDefaultSubjects();
                              if (!consumerCtx.mounted) return;
                              ScaffoldMessenger.of(consumerCtx).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Mapel bawaan yang terhapus berhasil dipulihkan.'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: const Icon(Icons.restore_rounded, size: 16),
                            label: const Text(
                              'Pulihkan Mapel Bawaan',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryEmerald,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                            ),
                          ),
                        ),
                      ),
                    const Divider(height: 1),
                    Expanded(
                      child: allSubjects.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  'Semua mata pelajaran telah dihapus.\nKetuk "Pulihkan Mapel Bawaan" di atas atau tambahkan mapel baru saat membuat tugas.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondary,
                                  ),
                                ),
                              ),
                            )
                          : ListView(
                              controller: scrollController,
                              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                              children: [
                                if (produktif.isNotEmpty) ...[
                                  _buildSubjectGroupTitle(
                                    'Produktif Kejuruan',
                                    produktif.length,
                                    AppColors.subjectProduktif,
                                  ),
                                  const SizedBox(height: 8),
                                  ...produktif.map(
                                    (subject) => _buildSubjectDeleteTile(
                                      context: consumerCtx,
                                      ref: ref,
                                      subject: subject,
                                      isDark: isDark,
                                      textPrimary: textPrimary,
                                      borderColor: borderColor,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                if (umum.isNotEmpty) ...[
                                  _buildSubjectGroupTitle(
                                    'Mata Pelajaran Umum',
                                    umum.length,
                                    const Color(0xFF8B5CF6),
                                  ),
                                  const SizedBox(height: 8),
                                  ...umum.map(
                                    (subject) => _buildSubjectDeleteTile(
                                      context: consumerCtx,
                                      ref: ref,
                                      subject: subject,
                                      isDark: isDark,
                                      textPrimary: textPrimary,
                                      borderColor: borderColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildSubjectGroupTitle(String title, int count, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          '$title ($count)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: color,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectDeleteTile({
    required BuildContext context,
    required WidgetRef ref,
    required SubjectModel subject,
    required bool isDark,
    required Color textPrimary,
    required Color borderColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: subject.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(subject.icon, size: 18, color: subject.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.name,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                Text(
                  subject.isDefault ? 'Mapel bawaan' : 'Mapel kustom',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Hapus ${subject.name}',
            onPressed: () {
              showDialog(
                context: context,
                builder: (dialogCtx) => AlertDialog(
                  title: Text('Hapus Mapel ${subject.name}?'),
                  content: Text(
                    'Mata pelajaran "${subject.name}" akan dihapus dari daftar filter dan form tambah tugas.',
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.priorityUrgent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        await ref
                            .read(subjectListProvider.notifier)
                            .deleteSubject(subject.id);
                        if (ref.read(selectedSubjectProvider) == subject.name) {
                          ref.read(selectedSubjectProvider.notifier).state =
                              null;
                        }
                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Mapel "${subject.name}" berhasil dihapus.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.priorityUrgent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
