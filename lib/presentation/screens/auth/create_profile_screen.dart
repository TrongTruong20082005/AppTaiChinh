import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import 'default_wallet_screen.dart';

class CreateProfileScreen extends StatefulWidget {
  final String initialName;

  const CreateProfileScreen({super.key, required this.initialName});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _birthdayController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthdayController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;
    final app = context.read<AppProvider>();
    final user = app.currentUser;
    if (user != null) {
      await app.updateProfile(
        fullName: _nameController.text.trim(),
        email: user.email,
        phone: user.phone,
      );
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DefaultWalletScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18)),
        title: Text('Nhóm 11', style: TextStyle(color: primary, fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
            children: [
              const Text('Tạo hồ sơ', textAlign: TextAlign.center, style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900, letterSpacing: -0.4)),
              const SizedBox(height: 10),
              const Text('Giúp chúng tôi hiểu bạn hơn để trải nghiệm tốt nhất.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF6B7280), height: 1.5)),
              const SizedBox(height: 32),
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFF1F4F6),
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 24, offset: const Offset(0, 12))],
                      ),
                      child: const Icon(Icons.person_outline_rounded, color: Color(0xFF9BCDC0), size: 58),
                    ),
                    Positioned(
                      right: 4,
                      bottom: 12,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: primary, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 34),
              Row(
                children: const [
                  Expanded(child: Text('Tên hiển thị', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF4B5563)))),
                  Text('(BẮT BUỘC)', style: TextStyle(fontSize: 11, color: Color(0xFF009966), fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                validator: (value) => value == null || value.trim().isEmpty ? 'Vui lòng nhập tên hiển thị' : null,
                decoration: const InputDecoration(hintText: 'Nhập tên của bạn'),
              ),
              const SizedBox(height: 20),
              Row(
                children: const [
                  Expanded(child: Text('Ngày sinh', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF4B5563)))),
                  Text('(TÙY CHỌN)', style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF), fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _birthdayController,
                label: '',
                hintText: 'DD/MM/YYYY',
                prefixIcon: null,
                keyboardType: TextInputType.datetime,
                suffixIcon: IconButton(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime(2004, 1, 1),
                      firstDate: DateTime(1950),
                      lastDate: DateTime.now(),
                    );
                    if (date == null) return;
                    _birthdayController.text = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
                  },
                  icon: const Icon(Icons.calendar_today_outlined),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.security_rounded, size: 16, color: Color(0xFF00A878)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Thông tin của bạn sẽ được bảo mật và chỉ dùng để cá nhân hóa trải nghiệm tài chính tại Nhóm 11.',
                      style: TextStyle(color: Color(0xFF7C8793), height: 1.4, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 44),
              Consumer<AppProvider>(
                builder: (context, app, _) => CustomButton(
                  text: 'Hoàn Thành',
                  icon: Icons.arrow_forward_rounded,
                  isLoading: app.isLoading,
                  onPressed: _continue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
