import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/custom_button.dart';
import 'setup_complete_screen.dart';

class InitialBalanceScreen extends StatefulWidget {
  const InitialBalanceScreen({super.key});

  @override
  State<InitialBalanceScreen> createState() => _InitialBalanceScreenState();
}

class _InitialBalanceScreenState extends State<InitialBalanceScreen> {
  String _digits = '';

  double get _amount => double.tryParse(_digits) ?? 0;

  void _tap(String value) {
    setState(() {
      if (value == 'back') {
        if (_digits.isNotEmpty) _digits = _digits.substring(0, _digits.length - 1);
        return;
      }
      if (value == '000') {
        if (_digits.isEmpty) return;
        _digits = '${_digits}000';
        return;
      }
      if (_digits.length >= 12) return;
      if (_digits == '0') _digits = '';
      _digits += value;
    });
  }

  Future<void> _finish() async {
    final app = context.read<AppProvider>();
    final ok = await app.addWallet(
      name: 'Ví chính',
      type: WalletType.cash,
      balance: _amount,
      icon: 'wallet',
      color: '#009966',
    );
    if (!mounted) return;
    if (ok) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SetupCompleteScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.errorMessage ?? 'Không thể tạo ví')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final app = context.watch<AppProvider>();
    final displayName = app.currentUser?.fullName.trim().isNotEmpty == true ? app.currentUser!.fullName.trim() : 'Tài khoản của bạn';
    final display = _digits.isEmpty ? '0 đ' : AppFormatters.money(_amount);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18)),
        title: Text(displayName, style: TextStyle(color: primary, fontWeight: FontWeight.w900)),
        actions: const [Padding(padding: EdgeInsets.only(right: 18), child: CircleAvatar(radius: 16, child: Icon(Icons.person, size: 16)))],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 14),
                children: [
                  const Text('Nhập số dư ban đầu', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900, letterSpacing: -0.4)),
                  const SizedBox(height: 8),
                  const Text('Số tiền hiện có trong ví chính của bạn', style: TextStyle(color: Color(0xFF6B7280), fontSize: 15)),
                  const SizedBox(height: 56),
                  Center(
                    child: Text(
                      display,
                      style: TextStyle(color: primary, fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -1.2),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      amountInVietnamese(_digits),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(child: Container(width: 2, height: 34, decoration: BoxDecoration(color: primary.withOpacity(0.25), borderRadius: BorderRadius.circular(99)))),
                  const SizedBox(height: 24),
                  _Keypad(onTap: _tap),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 10, 28, 26),
              child: Consumer<AppProvider>(
                builder: (context, app, _) => CustomButton(
                  text: 'Hoàn tất',
                  isLoading: app.isLoading,
                  onPressed: _finish,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onTap;

  const _Keypad({required this.onTap});

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['000', '0', 'back'],
    ];
    return Column(
      children: rows
          .map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: row.map((item) => _KeyButton(value: item, onTap: onTap)).toList(),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _KeyButton extends StatelessWidget {
  final String value;
  final ValueChanged<String> onTap;

  const _KeyButton({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final child = value == 'back'
        ? const Icon(Icons.backspace_outlined, size: 22, color: Color(0xFF1F2A37))
        : Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF1F2A37)));

    return InkWell(
      onTap: () => onTap(value),
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(width: 72, height: 48, child: Center(child: child)),
    );
  }
}
