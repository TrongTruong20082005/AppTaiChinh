import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/finance_ui.dart';
import '../auth/login_screen.dart';
import 'backup_restore_screen.dart';
import 'export_data_screen.dart';
import 'help_center_screen.dart';
import 'profile_screen.dart';
import 'reset_password_screen.dart';
import 'support_center_screen.dart';
import 'terms_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = context.watch<ThemeProvider>();
    final language = context.watch<LanguageProvider>();
    final primary = Theme.of(context).colorScheme.primary;
    final isEn = language.isEnglish;

    return Scaffold(
      appBar: AppBar(title: Text(isEn ? 'Settings' : 'Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 110),
        children: [
          InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: Row(
                children: [
                  _SettingsAvatar(url: app.currentUser?.avatarUrl ?? '', primary: primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(app.currentUser?.fullName ?? 'Tài khoản của bạn', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(
                          app.currentUser?.email.isNotEmpty == true ? app.currentUser!.email : (isEn ? 'No email yet' : 'Chưa có email'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          app.currentUser?.phone.isNotEmpty == true ? app.currentUser!.phone : (isEn ? 'No phone linked' : 'Chưa liên kết số điện thoại'),
                          style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Color(0xFF9CA3AF)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          _SettingHeader(title: isEn ? 'Account' : 'Tài khoản'),
          _SettingTile(
            icon: Icons.person_outline,
            title: isEn ? 'Profile' : 'Hồ sơ cá nhân',
            subtitle: isEn ? 'Update your info and avatar' : 'Cập nhật thông tin và ảnh đại diện',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          _SettingTile(
            icon: Icons.lock_outline,
            title: isEn ? 'Change password' : 'Đổi mật khẩu',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResetPasswordScreen())),
          ),
          _SettingTile(
            icon: Icons.language_outlined,
            title: isEn ? 'Language' : 'Ngôn ngữ',
            subtitle: language.currentLabel,
            onTap: () => _showLanguageSheet(context),
          ),
          const SizedBox(height: 18),
          _SettingHeader(title: isEn ? 'Utilities' : 'Tiện ích'),
          _SettingSwitch(
            icon: Icons.notifications_active_outlined,
            title: isEn ? 'Spending reminders' : 'Nhắc nhở chi tiêu',
            value: true,
            onChanged: (_) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEn ? 'Spending reminders enabled' : 'Đã bật nhắc nhở chi tiêu'))),
          ),
          _SettingSwitch(
            icon: Icons.dark_mode_outlined,
            title: isEn ? 'Dark mode' : 'Giao diện tối',
            value: theme.isDarkMode,
            onChanged: theme.toggleTheme,
          ),
          _SettingTile(
            icon: Icons.file_download_outlined,
            title: isEn ? 'Export CSV / Excel' : 'Xuất dữ liệu CSV/Excel',
            subtitle: isEn ? 'Copy SQLite data for Excel' : 'Xuất dữ liệu SQLite để mở bằng Excel',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExportDataScreen()),
            ),
          ),
          _SettingTile(
            icon: Icons.backup_outlined,
            title: isEn ? 'Backup & restore' : 'Sao lưu & khôi phục',
            subtitle: isEn ? 'Move SQLite data to another device' : 'Chuyển dữ liệu SQLite sang máy khác',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BackupRestoreScreen()),
            ),
          ),
          const SizedBox(height: 18),
          _SettingHeader(title: isEn ? 'Support' : 'Hỗ trợ'),
          _SettingTile(
            icon: Icons.help_outline,
            title: isEn ? 'FAQ' : 'Câu hỏi thường gặp',
            subtitle: isEn ? 'Guides and common answers' : 'Hướng dẫn và câu trả lời phổ biến',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpCenterScreen())),
          ),
          _SettingTile(
            icon: Icons.support_agent_outlined,
            title: isEn ? 'Contact support' : 'Liên hệ hỗ trợ',
            subtitle: isEn ? 'Email, hotline and service hours' : 'Email, hotline và thời gian phục vụ',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportCenterScreen())),
          ),
          _SettingTile(
            icon: Icons.policy_outlined,
            title: isEn ? 'Terms & Policies' : 'Điều khoản & Chính sách',
            subtitle: isEn ? 'Privacy, usage and account safety' : 'Quyền riêng tư, cách dùng và an toàn tài khoản',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsPolicyScreen())),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: () async {
              await app.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              }
            },
            icon: const Icon(Icons.logout),
            label: Text(isEn ? 'Sign out' : 'Đăng xuất'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD6D6),
              foregroundColor: const Color(0xFFE53935),
              elevation: 0,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
          const SizedBox(height: 16),
          Center(child: Text(isEn ? 'Version 2.1.0' : 'Phiên bản 2.1.0', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12))),
        ],
      ),
    );
  }

  static void _showLanguageSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) {
        return Consumer<LanguageProvider>(
          builder: (context, language, _) {
            final isEn = language.isEnglish;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isEn ? 'Choose language' : 'Chọn ngôn ngữ', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(
                    isEn ? 'The app interface will switch language immediately.' : 'Giao diện ứng dụng sẽ đổi ngôn ngữ ngay lập tức.',
                    style: const TextStyle(color: kMuted),
                  ),
                  const SizedBox(height: 18),
                  _LanguageOption(
                    title: 'Tiếng Việt',
                    subtitle: 'Giao diện mặc định',
                    selected: language.language == AppLanguage.vietnamese,
                    onTap: () async {
                      await language.setLanguage(AppLanguage.vietnamese);
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                  ),
                  const SizedBox(height: 10),
                  _LanguageOption(
                    title: 'English',
                    subtitle: 'Full app interface',
                    selected: language.language == AppLanguage.english,
                    onTap: () async {
                      await language.setLanguage(AppLanguage.english);
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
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
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({required this.title, required this.subtitle, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE9FFF6) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? primary : const Color(0xFFE5E7EB), width: selected ? 1.4 : 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
                ],
              ),
            ),
            Icon(selected ? Icons.check_circle : Icons.circle_outlined, color: selected ? primary : const Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }
}

class _SettingsAvatar extends StatelessWidget {
  final String url;
  final Color primary;

  const _SettingsAvatar({required this.url, required this.primary});

  Widget _buildAvatarContent() {
    if (url.isNotEmpty) {
      final file = File(url);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Icon(Icons.person, color: primary));
      }
      if (url.startsWith('http://') || url.startsWith('https://')) {
        return Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Icon(Icons.person, color: primary));
      }
    }
    return Icon(Icons.person, color: primary);
  }


  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(shape: BoxShape.circle, color: primary.withOpacity(0.12)),
          clipBehavior: Clip.antiAlias,
          child: _buildAvatarContent(),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(color: primary, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
            child: const Icon(Icons.edit, color: Colors.white, size: 10),
          ),
        ),
      ],
    );
  }
}

class _SettingHeader extends StatelessWidget {
  final String title;

  const _SettingHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(color: Color(0xFF9CA3AF), fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.6),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _SettingTile({required this.icon, required this.title, this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(backgroundColor: primary.withOpacity(0.12), child: Icon(icon, color: primary, size: 20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _SettingSwitch extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingSwitch({required this.icon, required this.title, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: primary.withOpacity(0.12), child: Icon(icon, color: primary, size: 20)),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
          Switch.adaptive(value: value, onChanged: onChanged, activeColor: primary),
        ],
      ),
    );
  }
}
