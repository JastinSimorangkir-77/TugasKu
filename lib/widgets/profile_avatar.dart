import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../constants/app_colors.dart';
import '../models/settings_model.dart';
import '../providers/settings_provider.dart';
import '../providers/theme_provider.dart';

/// Widget foto profil siswa SMK: menampilkan foto galeri jika ada,
/// atau fallback ke avatar ikon jurusan gradien.
class ProfileAvatarBox extends StatelessWidget {
  final AppSettingsModel settings;
  final Color badgeBorderColor;
  final VoidCallback onTap;
  final double size;

  const ProfileAvatarBox({
    super.key,
    required this.settings,
    required this.badgeBorderColor,
    required this.onTap,
    this.size = 52,
  });

  @override
  Widget build(BuildContext context) {
    final imagePath = settings.profileImagePath;
    final hasFile =
        imagePath != null && imagePath.isNotEmpty && File(imagePath).existsSync();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: hasFile
                  ? null
                  : LinearGradient(
                      colors: settings.avatar.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.circular(16),
              border: hasFile
                  ? Border.all(
                      color: AppColors.primaryEmerald.withValues(alpha: 0.55),
                      width: 1.5,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: (hasFile
                          ? AppColors.primaryEmerald
                          : settings.avatar.gradient.first)
                      .withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: hasFile
                  ? Image.file(
                      File(imagePath),
                      fit: BoxFit.cover,
                      width: size,
                      height: size,
                      errorBuilder: (_, __, ___) => Center(
                        child: Icon(
                          settings.avatar.icon,
                          color: Colors.white,
                          size: size * 0.5,
                        ),
                      ),
                    )
                  : Center(
                      child: Icon(
                        settings.avatar.icon,
                        color: Colors.white,
                        size: size * 0.5,
                      ),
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
                  color: badgeBorderColor,
                  width: 2,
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
    );
  }
}

/// Membuka bottom sheet untuk memilih foto profil dari galeri HP
/// atau memilih avatar ikon jurusan SMK.
void showProfilePhotoPickerSheet(BuildContext context, WidgetRef ref) {
  final isDark = ref.read(themeProvider) == ThemeMode.dark;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (bottomSheetCtx) {
      return Consumer(
        builder: (consumerCtx, sheetRef, _) {
          final settings = sheetRef.watch(settingsProvider);
          final hasPhoto = settings.hasCustomPhoto &&
              File(settings.profileImagePath!).existsSync();

          return Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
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
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryEmerald.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.photo_camera_front_rounded,
                        color: AppColors.primaryEmerald,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ubah Foto Profil',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                          Text(
                            'Ambil dari galeri HP atau pilih avatar jurusan SMK',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Tombol Buka Galeri Perangkat
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      HapticFeedback.selectionClick();
                      await _pickFromGallery(
                        context: context,
                        bottomSheetCtx: bottomSheetCtx,
                        ref: sheetRef,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryEmerald,
                      foregroundColor: Colors.white,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.photo_library_rounded, size: 20),
                    label: const Text(
                      'Pilih Foto dari Galeri HP',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                if (hasPhoto) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        sheetRef
                            .read(settingsProvider.notifier)
                            .setProfileImagePath(null);
                        Navigator.pop(bottomSheetCtx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Foto galeri dihapus, kembali ke avatar ikon.',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.priorityUrgent,
                        side: BorderSide(
                          color: AppColors.priorityUrgent.withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text(
                        'Hapus Foto Galeri',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 18),
                Text(
                  'Atau Pilih Avatar Jurusan SMK',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 12),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: SMKAvatars.presets.length,
                  itemBuilder: (_, index) {
                    final preset = SMKAvatars.presets[index];
                    final isSelected =
                        !hasPhoto && settings.avatarIndex == preset.id;

                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        sheetRef
                            .read(settingsProvider.notifier)
                            .setAvatarIndex(preset.id);
                        Navigator.pop(bottomSheetCtx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Avatar profil diganti ke ${preset.label}!',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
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
                                color: isSelected
                                    ? Colors.white
                                    : Colors.transparent,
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
                                Icon(
                                  preset.icon,
                                  color: Colors.white,
                                  size: 26,
                                ),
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
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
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
    },
  );
}

Future<void> _pickFromGallery({
  required BuildContext context,
  required BuildContext bottomSheetCtx,
  required WidgetRef ref,
}) async {
  try {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (picked == null) return;

    // Salin ke direktori dokumen aplikasi agar foto tersimpan permanen
    final appDir = await getApplicationDocumentsDirectory();
    final ext = picked.path.contains('.') ? picked.path.split('.').last : 'jpg';
    final fileName =
        'profile_avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
    final savedFile = await File(picked.path).copy('${appDir.path}/$fileName');

    ref.read(settingsProvider.notifier).setProfileImagePath(savedFile.path);

    if (bottomSheetCtx.mounted) {
      Navigator.pop(bottomSheetCtx);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil dari galeri berhasil diperbarui!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka galeri: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
