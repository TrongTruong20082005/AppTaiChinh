import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_text.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/finance_ui.dart';

class AddWalletScreen extends StatefulWidget {
  const AddWalletScreen({super.key});

  @override
  State<AddWalletScreen> createState() => _AddWalletScreenState();
}

class _AddWalletScreenState extends State<AddWalletScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController(text: '0');
  WalletType _type = WalletType.cash;
  String _color = '#009966';

  final _colors = const ['#009966', '#007A66', '#006B4A', '#2F80ED', '#7B2CBF', '#F97316', '#111827'];
  final _icons = const [
    Icons.account_balance_rounded,
    Icons.savings_outlined,
    Icons.credit_card_rounded,
    Icons.receipt_long_rounded,
    Icons.home_rounded,
    Icons.payments_rounded,
  ];
  IconData _previewIcon = Icons.account_balance_rounded;

  String get _walletTypeLabel {
    switch (_type) {
      case WalletType.bank:
        return 'Ngân hàng';
      case WalletType.eWallet:
        return 'Ví điện tử';
      case WalletType.saving:
        return 'Tiết kiệm';
      case WalletType.other:
        return 'Ví khác';
      case WalletType.cash:
        return 'Tiền mặt';
    }
  }

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_refresh);
    _balanceController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.removeListener(_refresh);
    _balanceController.removeListener(_refresh);
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final app = context.read<AppProvider>();
    final ok = await app.addWallet(
      name: _nameController.text.trim(),
      type: _type,
      balance: AppFormatters.parseMoney(_balanceController.text),
      icon: _type.name,
      color: _color,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? AppText.tr(context, 'Đã lưu ví mới') : (app.errorMessage ?? AppText.tr(context, 'Không thể lưu ví')))));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = AppFormatters.colorFromHex(_color);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.tr(context, 'Ví')),
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18)),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
            children: [
              Text(AppText.tr(context, 'Thêm ví mới'), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: kText)),
              const SizedBox(height: 6),
              Text(AppText.tr(context, 'Cá nhân hóa không gian quản lý tài chính của bạn bằng một chiếc ví mới.'), style: TextStyle(color: kMuted, height: 1.45)),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [selectedColor.withOpacity(0.92), selectedColor]),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [kCardShadow],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoryIconBubble(icon: _previewIcon, color: Colors.white, size: 44),
                        const Spacer(),
                        Text(AppText.tr(context, _walletTypeLabel).toUpperCase(), style: const TextStyle(color: Colors.white70, letterSpacing: 1.2, fontSize: 10)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(AppText.tr(context, 'TÊN VÍ CỦA BẠN'), style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(_nameController.text.isEmpty ? AppText.tr(context, 'Nhập tên ví của bạn') : _nameController.text, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 18),
                    Text('${AppFormatters.money(AppFormatters.parseMoney(_balanceController.text))} VND'.replaceAll('đ', ''), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomTextField(
                controller: _nameController,
                label: AppText.tr(context, 'TÊN VÍ'),
                hintText: AppText.tr(context, 'Nhập tên ví...'),
                prefixIcon: Icons.edit_outlined,
                validator: (value) => value == null || value.trim().isEmpty ? AppText.tr(context, 'Vui lòng nhập tên ví') : null,
              ),
              const SizedBox(height: 18),
              Text(AppText.tr(context, 'LOẠI VÍ'), style: TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Row(
                children: [
                  _WalletTypeButton(label: AppText.tr(context, 'Tiền mặt'), icon: Icons.account_balance_wallet_rounded, selected: _type == WalletType.cash, onTap: () => setState(() => _type = WalletType.cash)),
                  const SizedBox(width: 10),
                  _WalletTypeButton(label: AppText.tr(context, 'Ngân hàng'), icon: Icons.account_balance_rounded, selected: _type == WalletType.bank, onTap: () => setState(() => _type = WalletType.bank)),
                  const SizedBox(width: 10),
                  _WalletTypeButton(label: AppText.tr(context, 'Ví điện tử'), icon: Icons.phone_iphone_rounded, selected: _type == WalletType.eWallet, onTap: () => setState(() => _type = WalletType.eWallet)),
                ],
              ),
              const SizedBox(height: 18),
              CustomTextField(
                controller: _balanceController,
                label: AppText.tr(context, 'SỐ DƯ BAN ĐẦU'),
                hintText: '0',
                suffixIcon: const Padding(padding: EdgeInsets.all(14), child: Text('VND', style: TextStyle(fontWeight: FontWeight.w800))),
                keyboardType: TextInputType.number,
                inputFormatters: const [MoneyInputFormatter()],
                validator: (value) => AppFormatters.parseMoney(value ?? '') < 0 ? AppText.tr(context, 'Số dư không được âm') : null,
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  amountInVietnamese(_balanceController.text),
                  style: const TextStyle(color: kMuted, fontSize: 13, fontWeight: FontWeight.w700, height: 1.35),
                ),
              ),
              const SizedBox(height: 18),
              Text(AppText.tr(context, 'CHỌN BIỂU TƯỢNG'), style: TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _icons.map((icon) {
                  final selected = icon == _previewIcon;
                  return GestureDetector(
                    onTap: () => setState(() => _previewIcon = icon),
                    child: CircleAvatar(
                      radius: 19,
                      backgroundColor: selected ? kMint : Colors.white,
                      child: Icon(icon, color: selected ? kPrimary : kMuted, size: 20),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Text(AppText.tr(context, 'CHỌN MÀU SẮC'), style: TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                children: _colors.map((hex) {
                  final color = AppFormatters.colorFromHex(hex);
                  final selected = hex == _color;
                  return GestureDetector(
                    onTap: () => setState(() => _color = hex),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: selected ? kText : Colors.white, width: selected ? 3 : 1.5),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),
              Consumer<AppProvider>(builder: (context, app, _) => CustomButton(text: AppText.tr(context, 'Lưu ví'), icon: Icons.check_circle_outline, isLoading: app.isLoading, onPressed: _save)),
            ],
          ),
        ),
      ),
    );
  }
}

String _walletTypeText(WalletType type) {
  switch (type) {
    case WalletType.cash:
      return 'Tiền mặt';
    case WalletType.bank:
      return 'Ngân hàng';
    case WalletType.eWallet:
      return 'Ví điện tử';
    case WalletType.saving:
      return 'Tiết kiệm';
    case WalletType.other:
      return 'Khác';
  }
}

class _WalletTypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _WalletTypeButton({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 64,
          decoration: BoxDecoration(color: selected ? kPrimary : Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: selected ? Colors.white : kText, size: 20),
              const SizedBox(height: 5),
              Text(label, style: TextStyle(color: selected ? Colors.white : kText, fontSize: 11, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}
