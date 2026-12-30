import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/widgets/app_toast.dart';
import 'auth_helpers.dart';
import 'widgets/auth_page_frame.dart';
import 'widgets/auth_submit_button.dart';
import 'widgets/auth_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _passwordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    if (!_formKey.currentState!.validate() || auth.dangXuLy) return;

    final normalizedPhone =
        _phoneController.text.trim().replaceAll(RegExp(r'[\s().-]'), '');

    final err = await auth.register(
      hoten: _nameController.text.trim(),
      diachi: _addressController.text.trim(),
      sodt: normalizedPhone,
      email: _emailController.text.trim(),
      tendn: _usernameController.text.trim(),
      pass: _passwordController.text,
    );
    if (!mounted) return;
    if (err != null) {
      AppToast.error(context, err);
      return;
    }
    AppToast.success(context, 'Đăng ký thành công');
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().dangXuLy;
    return AuthPageFrame(
      headerTitle: 'Tham gia cùng chúng tôi',
      headerSubtitle:
          'Tạo tài khoản để quản lý thông tin và đơn hàng dễ dàng hơn.',
      sectionTitle: 'Đăng ký tài khoản',
      sectionSubtitle: 'Vui lòng điền đầy đủ các thông tin bên dưới.',
      footerPrompt: 'Bạn đã có tài khoản?',
      footerActionLabel: 'Đăng nhập',
      onFooterAction: () => Navigator.of(context).pop(),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AuthTextField(
                controller: _nameController,
                label: 'Họ và tên',
                icon: Icons.badge_outlined,
                validator: validateAuthName,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _addressController,
                label: 'Địa chỉ',
                icon: Icons.location_on_outlined,
                validator: validateAuthAddress,
                keyboardType: TextInputType.streetAddress,
                textCapitalization: TextCapitalization.sentences,
                autofillHints: const [AutofillHints.fullStreetAddress],
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.mail_outline_rounded,
                validator: validateAuthEmail,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                enableSuggestions: false,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _phoneController,
                label: 'Số điện thoại',
                icon: Icons.phone_outlined,
                validator: validateAuthPhone,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _usernameController,
                label: 'Tên đăng nhập',
                icon: Icons.person_outline_rounded,
                validator: validateAuthUsername,
                autofillHints: const [AutofillHints.newUsername],
                autocorrect: false,
                enableSuggestions: false,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _passwordController,
                label: 'Mật khẩu',
                icon: Icons.lock_outline_rounded,
                validator: validateAuthPassword,
                obscureText: !_passwordVisible,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                autocorrect: false,
                enableSuggestions: false,
                onFieldSubmitted: (_) => _submit(),
                suffixIcon: IconButton(
                  tooltip: _passwordVisible ? 'Ẩn mật khẩu' : 'Hiện mật khẩu',
                  onPressed: () {
                    setState(() => _passwordVisible = !_passwordVisible);
                  },
                  icon: Icon(
                    _passwordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AuthColors.secondaryText,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              AuthSubmitButton(
                label: 'Tạo tài khoản',
                isLoading: isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
