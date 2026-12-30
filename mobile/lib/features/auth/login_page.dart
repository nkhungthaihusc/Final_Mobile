import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/widgets/app_toast.dart';
import 'auth_helpers.dart';
import 'register_page.dart';
import 'widgets/auth_page_frame.dart';
import 'widgets/auth_submit_button.dart';
import 'widgets/auth_text_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _passwordVisible = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    if (!_formKey.currentState!.validate() || auth.dangXuLy) return;

    final err = await auth.login(
      tendn: _usernameController.text.trim(),
      pass: _passwordController.text,
    );
    if (!mounted) return;
    if (err != null) {
      AppToast.error(context, err);
      return;
    }
    AppToast.success(context, 'Đăng nhập thành công');
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _openRegisterPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RegisterPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().dangXuLy;
    return AuthPageFrame(
      headerTitle: 'Chào mừng trở lại!',
      headerSubtitle: 'Đăng nhập để tiếp tục sử dụng tài khoản của bạn.',
      sectionTitle: 'Đăng nhập',
      sectionSubtitle: 'Nhập tên đăng nhập và mật khẩu của bạn.',
      footerPrompt: 'Bạn chưa có tài khoản?',
      footerActionLabel: 'Đăng ký ngay',
      onFooterAction: _openRegisterPage,
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AuthTextField(
                controller: _usernameController,
                label: 'Tên đăng nhập',
                icon: Icons.person_outline_rounded,
                validator: validateAuthUsername,
                autofillHints: const [AutofillHints.username],
                autocorrect: false,
                enableSuggestions: false,
              ),
              const SizedBox(height: 16),
              AuthTextField(
                controller: _passwordController,
                label: 'Mật khẩu',
                icon: Icons.lock_outline_rounded,
                validator: validateAuthPassword,
                obscureText: !_passwordVisible,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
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
              const SizedBox(height: 24),
              AuthSubmitButton(
                label: 'Đăng nhập',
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
