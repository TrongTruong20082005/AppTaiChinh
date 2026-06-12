import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountController = TextEditingController(text: 'nhom11@gmail.com');
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _accountController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final app = context.read<AppProvider>();
    final ok = await app.resetPassword(
      emailOrPhone: _accountController.text.trim(),
      newPassword: _passwordController.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Đã cập nhật mật khẩu' : (app.errorMessage ?? 'Không thể cập nhật mật khẩu'))),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Đổi mật khẩu')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Icon(Icons.security_rounded, color: primary),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('Mật khẩu mới nên có ít nhất 6 ký tự để bảo vệ tài khoản tốt hơn.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            CustomTextField(
              controller: _accountController,
              label: 'Email hoặc Số điện thoại',
              hintText: 'name@gmail.com',
              prefixIcon: Icons.alternate_email,
              validator: (value) => value == null || value.trim().isEmpty ? 'Vui lòng nhập tài khoản' : null,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _passwordController,
              label: 'Mật khẩu mới',
              hintText: '••••••••',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              validator: (value) => value == null || value.length < 6 ? 'Mật khẩu tối thiểu 6 ký tự' : null,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _confirmController,
              label: 'Xác nhận mật khẩu',
              hintText: '••••••••',
              prefixIcon: Icons.lock_reset_outlined,
              obscureText: true,
              validator: (value) => value != _passwordController.text ? 'Mật khẩu xác nhận chưa khớp' : null,
            ),
            const SizedBox(height: 28),
            Consumer<AppProvider>(
              builder: (context, app, _) => CustomButton(
                text: 'Cập nhật mật khẩu',
                icon: Icons.check_circle_outline,
                isLoading: app.isLoading,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
