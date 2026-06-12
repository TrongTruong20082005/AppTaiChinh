import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../widgets/custom_button.dart';

class OtpScreen extends StatefulWidget {
  final String phone;

  const OtpScreen({super.key, required this.phone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  final _otpFocusNode = FocusNode();
  Timer? _timer;
  int _seconds = 30;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds <= 1) {
        timer.cancel();
        if (mounted) setState(() => _seconds = 0);
      } else {
        if (mounted) setState(() => _seconds--);
      }
    });
  }

  Future<void> _resendOtp() async {
    final app = context.read<AppProvider>();
    final ok = await app.sendOtp(phone: widget.phone);
    if (!mounted) return;
    if (ok) {
      _otpController.clear();
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mã OTP của bạn là 123456')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.errorMessage ?? 'Không gửi lại được OTP')),
      );
    }
  }

  Future<void> _verify() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đủ 6 số OTP')),
      );
      return;
    }

    final app = context.read<AppProvider>();
    final ok = await app.verifyOtp(phone: widget.phone, otp: otp);

    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.errorMessage ?? 'OTP không hợp lệ')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context, false),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        title: Text('Nhóm 11', style: TextStyle(color: primary, fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          children: [
            Center(
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.12),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(color: primary, shape: BoxShape.circle),
                    child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 30),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 34),
            const Text('6. Xác thực OTP', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -0.4)),
            const SizedBox(height: 10),
            Text(
              'Mã OTP của bạn là 123456\n${widget.phone}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF6B7280), height: 1.55),
            ),
            const SizedBox(height: 34),
            TextField(
              controller: _otpController,
              focusNode: _otpFocusNode,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 0, color: Colors.transparent),
              cursorColor: Colors.transparent,
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
              onChanged: (_) => setState(() {}),
            ),
            GestureDetector(
              onTap: () => _otpFocusNode.requestFocus(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  final hasValue = _otpController.text.length > index;
                  return Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF3F5),
                      shape: BoxShape.circle,
                      border: Border.all(color: hasValue ? primary : Colors.transparent, width: 1.2),
                    ),
                    child: Center(
                      child: Text(
                        hasValue ? '•' : '',
                        style: TextStyle(color: primary, fontSize: 26, fontWeight: FontWeight.w900),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _seconds > 0 ? 'Gửi lại mã sau ${_seconds}s' : 'Bạn chưa nhận được mã?',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
            ),
            TextButton(
              onPressed: _seconds == 0 ? _resendOtp : null,
              child: const Text('Gửi lại mã'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                _otpController.text = '123456';
                setState(() {});
              },
              icon: const Icon(Icons.password_rounded),
              label: const Text('Điền mã OTP'),
            ),
            const SizedBox(height: 14),
            Consumer<AppProvider>(
              builder: (context, app, _) => CustomButton(
                text: 'Xác nhận',
                isLoading: app.isLoading,
                onPressed: _verify,
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: primary, size: 20),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bảo mật tài khoản', style: TextStyle(fontWeight: FontWeight.w900)),
                        SizedBox(height: 4),
                        Text(
                          'Không chia sẻ mã OTP cho người khác để bảo vệ tài khoản của bạn.',
                          style: TextStyle(color: Color(0xFF6B7280), height: 1.35, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
