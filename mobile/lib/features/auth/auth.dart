import 'package:final_mobile/core/repositories/auth_api.dart';
import 'package:flutter/material.dart';

void main() {
  const baseUrl = String.fromEnvironment('API_BASE_URL',defaultValue: 'http://10.0.2.2:8080',);
  final authApi = AuthApi(baseUrl: baseUrl,);
  runApp(AuthDemoApp(authApi: authApi),);
}

class AuthDemoApp extends StatefulWidget {
  final AuthApi authApi;

  const AuthDemoApp({super.key,required this.authApi,});

  @override
  State<AuthDemoApp> createState() => _AuthDemoAppState();
}

class _AuthDemoAppState extends State<AuthDemoApp> {

  bool _daDangNhap = false;

  // ĐĂNG NHẬP
  Future<void> _login(String tendn,String pass,) async {
    await widget.authApi.login(tendn: tendn, pass: pass,);

    if (!mounted) return;

    setState(() {_daDangNhap = true;});
  }

  // ĐĂNG KÝ
  Future<void> _register(RegisterData data) async {

    await widget.authApi.register(
      hoten: data.hoten,
      diachi: data.diachi,
      sodt: data.sodt,
      email: data.email,
      tendn: data.tendn,
      pass: data.pass,
    );
  }

  // ĐĂNG XUẤT
  Future<void> _logout() async {

    await widget.authApi.logout();

    if (!mounted) return;

    setState(() {_daDangNhap = false;});
  }

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Xác thực tài khoản',

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AuthColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AuthColors.orange,
        ),
      ),

      home: _daDangNhap
          ? HomePage(onLogout: _logout)
          : LoginPage(
              onLogin: _login,
              onRegister: _register,
            ),
    );
  }
}

class HomePage extends StatelessWidget {

  final Future<void> Function() onLogout;

  const HomePage({super.key,required this.onLogout,});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('BOOK STORE'),

        actions: [
          IconButton(
            icon: const Icon(Icons.logout),

            tooltip: 'Đăng xuất',

            onPressed: () async {
              try {

                await onLogout();

              } catch (e) {

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                  ),
                );

              }
            },
          ),
        ],
      ),

      body: const Center(
        child: Text(
          'Đăng nhập thành công!',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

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
  /// Callback để kết nối API đăng nhập. Để null khi chỉ chạy thử giao diện.
  final Future<void> Function(String tenDangNhap, String matKhau)? onLogin;

  /// Truyền callback đăng ký tiếp sang RegisterPage.
  final Future<void> Function(RegisterData data)? onRegister;

  const LoginPage({
    super.key,
    this.onLogin,
    this.onRegister,
  });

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

    // Chưa truyền callback nghĩa là ứng dụng mới chạy ở chế độ giao diện.
    if (widget.onLogin == null) {
      _showMessage('Dữ liệu hợp lệ. Bạn chưa kết nối API đăng nhập.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await widget.onLogin!(
        _usernameController.text.trim(),
        _passwordController.text, // Không trim mật khẩu vì dấu cách có thể hợp lệ.
      );
      if (!mounted) return;
      _showMessage('Đăng nhập thành công.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Không thể đăng nhập. Vui lòng kiểm tra thông tin và thử lại.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openRegisterPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RegisterPage(onRegister: widget.onRegister),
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
  final Future<void> Function(RegisterData data)? onRegister;

  const RegisterPage({
    super.key,
    this.onRegister,
  });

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

    if (widget.onRegister == null) {
      _showMessage('Dữ liệu hợp lệ. Bạn chưa kết nối API đăng ký.');
      return;
    }

    // Bỏ khoảng trắng thừa ở dữ liệu thông thường; không chỉnh sửa mật khẩu.
    final phone = _phoneController.text.trim();
    final normalizedPhone = phone.replaceAll(RegExp(r'[\s().-]'), '');

    final data = RegisterData(
      hoten: _nameController.text.trim(),
      diachi: _addressController.text.trim(),
      email: _emailController.text.trim(),
      sodt: normalizedPhone,
      tendn: _usernameController.text.trim(),
      pass: _passwordController.text,
    );

    setState(() => _isLoading = true);
    try {
      await widget.onRegister!(data);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Đăng ký thành công.')),
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Không thể đăng ký. Vui lòng kiểm tra thông tin và thử lại.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
                                color: Colors.white.withOpacity(0.24),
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
                                color: Colors.white.withOpacity(0.22),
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
          disabledBackgroundColor: AuthColors.orange.withOpacity(0.55),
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
