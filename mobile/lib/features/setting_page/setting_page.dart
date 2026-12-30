import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/user_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../../../core/widgets/app_toast.dart';
import '../auth/login_page.dart';
import '../auth/register_page.dart';
import 'widgets/account_header.dart';
import 'widgets/customer_info_section.dart';
import 'widgets/logout_button.dart';
import 'widgets/settings_menu_section.dart';

/// Màn hình Tài khoản / Cài đặt (ráp từ các widget nhỏ trong thư mục widgets/).
class SettingPage extends StatefulWidget {
  const SettingPage({
    super.key,
    this.user,
    this.initialLanguage = 'Tiếng Việt',
    this.onLoginTap,
    this.onEditProfile,
    this.onNotificationChanged,
    this.onChangePassword,
    this.onLanguageChanged,
    this.onLogout,
  });

  final KhachHang? user;
  final String initialLanguage;

  final VoidCallback? onLoginTap;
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
    _notificationsEnabled = NotificationService.instance.enabled;
    _selectedLanguage = widget.initialLanguage;
  }

  void _openLogin() {
    if (widget.onLoginTap != null) {
      widget.onLoginTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    );
  }

  void _openRegister() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RegisterPage()),
    );
  }

  Future<void> _handleNotificationChanged(bool value) async {
    setState(() => _notificationsEnabled = value);
    final actual = await NotificationService.instance.setEnabled(value);
    if (!mounted) return;
    if (actual != value) {
      setState(() => _notificationsEnabled = actual);
      AppToast.info(
        context,
        'Vui lòng cấp quyền thông báo trong cài đặt thiết bị',
      );
    }
    widget.onNotificationChanged?.call(actual);
  }

  Future<void> _handleEditProfile(KhachHang user) async {
    final values = await showAppFormDialog(
      context,
      title: 'Cập nhật thông tin',
      subtitle: 'Chỉnh sửa hồ sơ cá nhân của bạn',
      icon: Icons.manage_accounts_rounded,
      confirmLabel: 'Lưu',
      fields: [
        AppFormFieldSpec(
          key: 'hoten',
          label: 'Họ và tên',
          icon: Icons.badge_outlined,
          initialValue: user.hoten,
          textCapitalization: TextCapitalization.words,
          validator: (v) =>
              (v?.trim().isEmpty ?? true) ? 'Vui lòng nhập họ tên' : null,
        ),
        AppFormFieldSpec(
          key: 'email',
          label: 'Email',
          icon: Icons.mail_outline_rounded,
          initialValue: user.email,
          keyboardType: TextInputType.emailAddress,
          validator: (v) {
            final email = v?.trim() ?? '';
            if (email.isEmpty) return 'Vui lòng nhập email';
            return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
                ? null
                : 'Email không đúng định dạng';
          },
        ),
        AppFormFieldSpec(
          key: 'sodt',
          label: 'Số điện thoại',
          icon: Icons.phone_outlined,
          initialValue: user.sodt,
          keyboardType: TextInputType.phone,
          validator: (v) => (v?.trim().isEmpty ?? true)
              ? 'Vui lòng nhập số điện thoại'
              : null,
        ),
        AppFormFieldSpec(
          key: 'diachi',
          label: 'Địa chỉ',
          icon: Icons.location_on_outlined,
          initialValue: user.diachi,
          textCapitalization: TextCapitalization.sentences,
          validator: (v) =>
              (v?.trim().isEmpty ?? true) ? 'Vui lòng nhập địa chỉ' : null,
        ),
      ],
    );
    if (values == null || !mounted) return;
    final err = await context.read<AuthProvider>().updateProfile(
          hoten: values['hoten']!.trim(),
          diachi: values['diachi']!.trim(),
          sodt: values['sodt']!.trim(),
          email: values['email']!.trim(),
        );
    if (!mounted) return;
    if (err != null) {
      AppToast.error(context, err);
    } else {
      AppToast.success(context, 'Cập nhật thông tin thành công');
    }
  }

  Future<void> _handleChangePassword() async {
    final values = await showAppFormDialog(
      context,
      title: 'Đổi mật khẩu',
      subtitle: 'Mật khẩu mới nên có ít nhất 8 ký tự',
      icon: Icons.lock_reset_rounded,
      confirmLabel: 'Cập nhật',
      fields: [
        AppFormFieldSpec(
          key: 'oldPassword',
          label: 'Mật khẩu hiện tại',
          icon: Icons.lock_outline_rounded,
          obscureText: true,
          validator: (v) => (v?.isEmpty ?? true)
              ? 'Vui lòng nhập mật khẩu hiện tại'
              : null,
        ),
        AppFormFieldSpec(
          key: 'newPassword',
          label: 'Mật khẩu mới',
          icon: Icons.key_outlined,
          obscureText: true,
          validator: (v) => (v?.length ?? 0) < 8
              ? 'Mật khẩu mới phải có ít nhất 8 ký tự'
              : null,
        ),
        AppFormFieldSpec(
          key: 'confirmPassword',
          label: 'Nhập lại mật khẩu mới',
          icon: Icons.verified_user_outlined,
          obscureText: true,
          validatorWithValues: (v, all) =>
              v != all['newPassword'] ? 'Mật khẩu nhập lại không khớp' : null,
        ),
      ],
    );
    if (values == null || !mounted) return;
    final err = await context.read<AuthProvider>().changePassword(
          oldPassword: values['oldPassword']!,
          newPassword: values['newPassword']!,
        );
    if (!mounted) return;
    if (err != null) {
      AppToast.error(context, err);
    } else {
      AppToast.success(context, 'Đổi mật khẩu thành công');
    }
  }

  Future<void> _handleLanguageTap() async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chọn ngôn ngữ',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                for (final lang in _languages) ...[
                  Material(
                    color: lang == _selectedLanguage
                        ? const Color(0xFFFFF4EA)
                        : AppColors.fieldSurface,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(lang),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: lang == _selectedLanguage
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 1.4,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                lang,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: lang == _selectedLanguage
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: lang == _selectedLanguage
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (lang == _selectedLanguage)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        );
      },
    );

    if (chosen == null || chosen == _selectedLanguage) return;
    setState(() => _selectedLanguage = chosen);
    widget.onLanguageChanged?.call(chosen);
  }

  Future<void> _handleLogoutTap() async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Đăng xuất',
      message: 'Bạn có chắc muốn đăng xuất khỏi tài khoản này?',
      confirmLabel: 'Đăng xuất',
      icon: Icons.logout_rounded,
    );
    if (!confirmed || !mounted) return;
    if (widget.onLogout != null) {
      widget.onLogout!();
      return;
    }
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    AppToast.success(context, 'Đã đăng xuất');
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user ?? context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AccountHeader(
              user: user,
              onEditTap: widget.onEditProfile ??
                  () => user == null ? _openLogin() : _handleEditProfile(user),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (user == null)
                    _GuestLoginCard(
                      onLoginTap: _openLogin,
                      onRegisterTap: _openRegister,
                    )
                  else
                    CustomerInfoSection(user: user),
                  const SizedBox(height: 24),
                  SettingsMenuSection(
                    notificationsEnabled: _notificationsEnabled,
                    languageLabel: _selectedLanguage,
                    onNotificationChanged: _handleNotificationChanged,
                    onChangePasswordTap: widget.onChangePassword ??
                        () => user == null
                            ? _openLogin()
                            : _handleChangePassword(),
                    onLanguageTap: _handleLanguageTap,
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 18),
                    LogoutButton(onTap: _handleLogoutTap),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestLoginCard extends StatelessWidget {
  const _GuestLoginCard({
    required this.onLoginTap,
    required this.onRegisterTap,
  });

  final VoidCallback onLoginTap;
  final VoidCallback onRegisterTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.fieldSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: Color(0xFFFFEDE0),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_open_rounded,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Bạn chưa đăng nhập',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Đăng nhập để xem thông tin cá nhân, lưu giỏ sách và theo dõi đơn hàng của bạn.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onLoginTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.login_rounded),
              label: const Text(
                'Đăng nhập',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: onRegisterTap,
            child: const Text(
              'Tạo tài khoản mới',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
