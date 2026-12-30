import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/auth_provider.dart';

/// Màu sắc dùng chung cho hai màn hình xác thực.
class AuthColors {
  static const orange = Color(0xFFEF7900);
  static const orangeLight = Color(0xFFFFC078);
  static const background = Color(0xFFFFF7EF);
  static const input = Color(0xFFF2F2F3);
  static const text = Color(0xFF171717);
  static const secondaryText = Color(0xFF777777);
}

/// Dữ liệu đăng ký được gom thành một đối tượng trước khi gửi lên API.
class RegisterData {
  final String hoten;
  final String diachi;
  final String email;
  final String sodt;
  final String tendn;
  final String pass;

  const RegisterData({
    required this.hoten,
    required this.diachi,
    required this.email,
    required this.sodt,
    required this.tendn,
    required this.pass,
  });

  /// Có thể truyền kết quả này vào Dio/http để gửi JSON lên backend.
  Map<String, dynamic> toJson() {
    return {
      'hoten': hoten,
      'diachi': diachi,
      'email': email,
      'sodt': sodt,
      'tendn': tendn,
      'pass': pass,
    };
  }
}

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
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateUsername(String? value) {
    final username = value?.trim() ?? '';
    if (username.isEmpty) return 'Vui lòng nhập tên đăng nhập';
    if (username.length < 3) return 'Tên đăng nhập phải có ít nhất 3 ký tự';
    if (username.length > 30) return 'Tên đăng nhập không được quá 30 ký tự';
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Vui lòng nhập mật khẩu';
    if (password.length < 8) return 'Mật khẩu phải có ít nhất 8 ký tự';
    return null;
  }

  Future<void> _submit() async {
    // validate() gọi validator của tất cả TextFormField trong Form.
    if (!_formKey.currentState!.validate() || _isLoading) return;

    setState(() => _isLoading = true);
    final loi = await context.read<AuthProvider>().login(
          tendn: _usernameController.text.trim(),
          pass: _passwordController.text,
        );
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (loi != null) {
      _showMessage(loi);
      return;
    }
    _showMessage('Đăng nhập thành công.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openRegisterPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const RegisterPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPageFrame(
      headerTitle: 'Chào mừng trở lại!',
      headerSubtitle: 'Đăng nhập để tiếp tục sử dụng tài khoản của bạn.',
      sectionTitle: 'Đăng nhập',
      sectionSubtitle: 'Nhập tên đăng nhập và mật khẩu của bạn.',
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'Bạn chưa có tài khoản?',
            style: TextStyle(color: AuthColors.secondaryText),
          ),
          TextButton(
            onPressed: _openRegisterPage,
            child: const Text(
              'Đăng ký ngay',
              style: TextStyle(
                color: AuthColors.orange,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _AuthTextField(
                controller: _usernameController,
                label: 'Tên đăng nhập',
                icon: Icons.person_outline_rounded,
                validator: _validateUsername,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                autocorrect: false,
                enableSuggestions: false,
              ),
              const SizedBox(height: 16),
              _AuthTextField(
                controller: _passwordController,
                label: 'Mật khẩu',
                icon: Icons.lock_outline_rounded,
                validator: _validatePassword,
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
              _AuthSubmitButton(
                label: 'Đăng nhập',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
  bool _isLoading = false;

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

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Vui lòng nhập họ tên';
    if (name.length < 2) return 'Họ tên quá ngắn';
    return null;
  }

  String? _validateAddress(String? value) {
    if ((value?.trim() ?? '').isEmpty) return 'Vui lòng nhập địa chỉ';
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Vui lòng nhập email';
    // Kiểm tra định dạng cơ bản ở giao diện; backend vẫn phải kiểm tra lại.
    final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailPattern.hasMatch(email)) return 'Email không đúng định dạng';
    return null;
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'Vui lòng nhập số điện thoại';
    if (!RegExp(r'^\+?[0-9\s().-]+$').hasMatch(phone)) {
      return 'Số điện thoại chứa ký tự không hợp lệ';
    }
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 9 || digits.length > 15) {
      return 'Số điện thoại phải có từ 9 đến 15 chữ số';
    }
    return null;
  }

  String? _validateUsername(String? value) {
    final username = value?.trim() ?? '';
    if (username.isEmpty) return 'Vui lòng nhập tên đăng nhập';
    if (username.length < 3) return 'Tên đăng nhập phải có ít nhất 3 ký tự';
    if (username.length > 30) return 'Tên đăng nhập không được quá 30 ký tự';
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Vui lòng nhập mật khẩu';
    if (password.length < 8) return 'Mật khẩu phải có ít nhất 8 ký tự';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;

    final phone = _phoneController.text.trim();
    final normalizedPhone = phone.replaceAll(RegExp(r'[\s().-]'), '');

    setState(() => _isLoading = true);
    final loi = await context.read<AuthProvider>().register(
          hoten: _nameController.text.trim(),
          diachi: _addressController.text.trim(),
          sodt: normalizedPhone,
          email: _emailController.text.trim(),
          tendn: _usernameController.text.trim(),
          pass: _passwordController.text,
        );
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (loi != null) {
      _showMessage(loi);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Đăng ký thành công.')),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPageFrame(
      headerTitle: 'Tham gia cùng chúng tôi',
      headerSubtitle: 'Tạo tài khoản để quản lý thông tin và đơn hàng dễ dàng hơn.',
      sectionTitle: 'Đăng ký tài khoản',
      sectionSubtitle: 'Vui lòng điền đầy đủ các thông tin bên dưới.',
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'Bạn đã có tài khoản?',
            style: TextStyle(color: AuthColors.secondaryText),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Đăng nhập',
              style: TextStyle(
                color: AuthColors.orange,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _AuthTextField(
                controller: _nameController,
                label: 'Họ và tên',
                icon: Icons.badge_outlined,
                validator: _validateName,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _addressController,
                label: 'Địa chỉ',
                icon: Icons.location_on_outlined,
                validator: _validateAddress,
                keyboardType: TextInputType.streetAddress,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.fullStreetAddress],
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.mail_outline_rounded,
                validator: _validateEmail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                enableSuggestions: false,
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _phoneController,
                label: 'Số điện thoại',
                icon: Icons.phone_outlined,
                validator: _validatePhone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumber],
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _usernameController,
                label: 'Tên đăng nhập',
                icon: Icons.person_outline_rounded,
                validator: _validateUsername,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newUsername],
                autocorrect: false,
                enableSuggestions: false,
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _passwordController,
                label: 'Mật khẩu',
                icon: Icons.lock_outline_rounded,
                validator: _validatePassword,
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
              _AuthSubmitButton(
                label: 'Tạo tài khoản',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Khung giao diện dùng chung: header cam và thẻ nội dung màu trắng.
class _AuthPageFrame extends StatelessWidget {
  final String headerTitle;
  final String headerSubtitle;
  final String sectionTitle;
  final String sectionSubtitle;
  final Widget child;
  final Widget footer;

  const _AuthPageFrame({
    required this.headerTitle,
    required this.headerSubtitle,
    required this.sectionTitle,
    required this.sectionSubtitle,
    required this.child,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Stack(
                children: [
                  // Lớp nền cam phía trên.
                  Container(
                    height: 270,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AuthColors.orangeLight,
                          Color(0xFFFFA33D),
                          AuthColors.orange,
                        ],
                      ),
                    ),
                  ),
                  // Thẻ trắng bắt đầu chồng lên phần nền cam.
                  Padding(
                    padding: const EdgeInsets.only(top: 205),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(24, 30, 24, 22),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x18000000),
                            blurRadius: 18,
                            offset: Offset(0, -3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sectionTitle,
                            style: const TextStyle(
                              color: AuthColors.text,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sectionSubtitle,
                            style: const TextStyle(
                              color: AuthColors.secondaryText,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 24),
                          child,
                          const SizedBox(height: 18),
                          Center(child: footer),
                        ],
                      ),
                    ),
                  ),
                  // Nội dung header được đặt trên lớp nền cam.
                  Positioned(
                    top: 24,
                    left: 24,
                    right: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.24),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'BOOK STORE',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.3,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    headerTitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AuthColors.text,
                                      fontSize: 27,
                                      height: 1.12,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    headerSubtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF53351C),
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 66,
                              height: 66,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.auto_stories_rounded,
                                color: Colors.white,
                                size: 38,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Một kiểu ô nhập liệu dùng chung, để hai form có giao diện nhất quán.
class _AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?) validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextCapitalization textCapitalization;
  final Widget? suffixIcon;
  final void Function(String)? onFieldSubmitted;

  const _AuthTextField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.textCapitalization = TextCapitalization.none,
    this.suffixIcon,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final normalBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    );

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      obscureText: obscureText,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      textCapitalization: textCapitalization,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        hintText: label,
        hintStyle: const TextStyle(color: AuthColors.secondaryText),
        prefixIcon: Icon(icon, color: AuthColors.text, size: 23),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AuthColors.input,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: normalBorder,
        enabledBorder: normalBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AuthColors.orange, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFD32F2F)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 1.5),
        ),
      ),
    );
  }
}

class _AuthSubmitButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const _AuthSubmitButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AuthColors.orange,
          disabledBackgroundColor: AuthColors.orange.withValues(alpha: 0.55),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }
}
