import 'package:flutter/material.dart';

import '../../../core/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import 'widgets/account_header.dart';
import 'widgets/customer_info_section.dart';
import 'widgets/logout_button.dart';
import 'widgets/settings_menu_section.dart';

/// Màn hình Tài khoản / Cài đặt (ráp từ các widget nhỏ trong thư mục widgets/).
///
/// Truyền user thật và các callback từ Provider/AuthService khi kết nối backend.
class SettingPage extends StatefulWidget {
  const SettingPage({
    super.key,
    this.user = UserModel.sample,
    this.initialNotificationsEnabled = true,
    this.initialLanguage = 'Tiếng Việt',
    this.onEditProfile,
    this.onNotificationChanged,
    this.onChangePassword,
    this.onLanguageChanged,
    this.onLogout,
  });

  final UserModel user;
  final bool initialNotificationsEnabled;
  final String initialLanguage;

  final VoidCallback? onEditProfile;
  final ValueChanged<bool>? onNotificationChanged;
  final VoidCallback? onChangePassword;
  final ValueChanged<String>? onLanguageChanged;
  final VoidCallback? onLogout;

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  static const List<String> _languages = ['Tiếng Việt', 'English'];

  late bool _notificationsEnabled;
  late String _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _notificationsEnabled = widget.initialNotificationsEnabled;
    _selectedLanguage = widget.initialLanguage;
  }

  void _handleNotificationChanged(bool value) {
    setState(() => _notificationsEnabled = value);
    widget.onNotificationChanged?.call(value);
  }

  Future<void> _handleLanguageTap() async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'Chọn ngôn ngữ',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              for (final lang in _languages)
                ListTile(
                  title: Text(lang),
                  trailing: lang == _selectedLanguage
                      ? const Icon(Icons.check_rounded, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.of(context).pop(lang),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (chosen == null || chosen == _selectedLanguage) return;
    setState(() => _selectedLanguage = chosen);
    widget.onLanguageChanged?.call(chosen);
  }

  Future<void> _handleLogoutTap() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Đăng xuất'),
          content: const Text('Bạn có chắc muốn đăng xuất khỏi tài khoản này?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Đăng xuất'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    if (widget.onLogout != null) {
      widget.onLogout!();
      return;
    }
    _showMessage('Đã đăng xuất (demo)');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AccountHeader(
              user: widget.user,
              onEditTap: widget.onEditProfile ??
                  () => _showMessage('Chỉnh sửa thông tin tài khoản'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomerInfoSection(user: widget.user),
                  const SizedBox(height: 24),
                  SettingsMenuSection(
                    notificationsEnabled: _notificationsEnabled,
                    languageLabel: _selectedLanguage,
                    onNotificationChanged: _handleNotificationChanged,
                    onChangePasswordTap: widget.onChangePassword ??
                        () => _showMessage('Mở màn hình đổi mật khẩu'),
                    onLanguageTap: _handleLanguageTap,
                  ),
                  const SizedBox(height: 18),
                  LogoutButton(onTap: _handleLogoutTap),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
