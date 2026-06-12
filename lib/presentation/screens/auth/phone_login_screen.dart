import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../dashboard/dashboard_screen.dart';
import 'otp_screen.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    final app = context.read<AppProvider>();
    final phone = _phoneController.text.trim();
    final sent = await app.sendOtp(phone: phone);

    if (!mounted) return;
    if (!sent) {
      _showMessage(app.errorMessage ?? 'Không gửi được mã OTP');
      return;
    }

    _showMessage('Mã OTP của bạn là 123456');

    final verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => OtpScreen(phone: phone)),
    );

    if (verified != true || !mounted) return;

    final ok = await app.loginWithVerifiedPhone(phone: phone);
    if (!mounted) return;

    if (ok) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (_) => false,
      );
    } else {
      _showMessage(app.errorMessage ?? 'Không thể đăng nhập bằng OTP');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        title: Text(
          'Đăng nhập OTP',
          style: TextStyle(color: primary, fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 34, 24, 24),
            children: [
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: primary.withOpacity(0.18),
                        blurRadius: 26,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.sms_rounded, color: Colors.white, size: 34),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Đăng nhập bằng số điện thoại',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 30),
              CustomTextField(
                controller: _phoneController,
                label: 'Số điện thoại',
                hintText: '09xxxxxxxx hoặc +849xxxxxxxx',
                prefixIcon: Icons.phone_android_rounded,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập số điện thoại';
                  if (value.trim().length < 9) return 'Số điện thoại chưa hợp lệ';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Consumer<AppProvider>(
                builder: (context, app, _) => CustomButton(
                  text: 'Gửi mã OTP',
                  icon: Icons.arrow_forward_rounded,
                  isLoading: app.isLoading,
                  onPressed: _sendOtp,
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
