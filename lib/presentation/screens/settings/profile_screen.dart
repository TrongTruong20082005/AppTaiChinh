import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  final ImagePicker _picker = ImagePicker();
  late String _avatarPath;
  bool _isPickingAvatar = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().currentUser;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _avatarPath = user?.avatarUrl ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final app = context.read<AppProvider>();
    final ok = await app.updateProfile(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      avatarUrl: _avatarPath,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Đã cập nhật hồ sơ' : (app.errorMessage ?? 'Không thể cập nhật'))),
    );
    if (ok) Navigator.pop(context);
  }

  Future<void> _pickAvatar() async {
    if (_isPickingAvatar) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Ảnh đại diện',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Chọn ảnh từ thư viện'),
                  onTap: () => Navigator.pop(context, 'gallery'),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Chụp ảnh mới'),
                  onTap: () => Navigator.pop(context, 'camera'),
                ),
                if (_avatarPath.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    title: const Text('Xóa ảnh đại diện'),
                    onTap: () => Navigator.pop(context, 'delete'),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;
    if (action == 'delete') {
      setState(() => _avatarPath = '');
      return;
    }
    final source = action == 'camera' ? ImageSource.camera : ImageSource.gallery;

    setState(() => _isPickingAvatar = true);
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (picked == null) return;

      final appDir = await getApplicationDocumentsDirectory();
      final avatarDir = Directory(path.join(appDir.path, 'avatars'));
      if (!await avatarDir.exists()) {
        await avatarDir.create(recursive: true);
      }

      final app = context.read<AppProvider>();
      final userId = (app.currentUser?.id ?? 'user').replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
      final extension = path.extension(picked.path).isNotEmpty ? path.extension(picked.path) : '.jpg';
      final fileName = 'avatar_${userId}_${DateTime.now().millisecondsSinceEpoch}$extension';
      final savedFile = File(path.join(avatarDir.path, fileName));
      await File(picked.path).copy(savedFile.path);

      if (mounted) {
        setState(() => _avatarPath = savedFile.path);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể chọn ảnh: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingAvatar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ cá nhân')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      InkWell(
                        onTap: _pickAvatar,
                        borderRadius: BorderRadius.circular(60),
                        child: Container(
                          width: 108,
                          height: 108,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: primary.withOpacity(0.22), width: 2),
                          ),
                          child: ClipOval(
                            child: _AvatarImage(pathOrUrl: _avatarPath, size: 52),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: InkWell(
                          onTap: _pickAvatar,
                          borderRadius: BorderRadius.circular(20),
                          child: CircleAvatar(
                            backgroundColor: primary,
                            child: _isPickingAvatar
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _isPickingAvatar ? null : _pickAvatar,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Đổi ảnh đại diện'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _nameController,
              label: 'Họ và tên',
              hintText: 'Nhập họ và tên',
              prefixIcon: Icons.person_outline,
              validator: (value) => value == null || value.trim().isEmpty ? 'Vui lòng nhập họ tên' : null,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _emailController,
              label: 'Email',
              hintText: 'Nhập email',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) => value == null || !value.contains('@') ? 'Email chưa hợp lệ' : null,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _phoneController,
              label: 'Số điện thoại',
              hintText: 'Nhập số điện thoại',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (value) => value == null || value.length < 9 ? 'Số điện thoại chưa hợp lệ' : null,
            ),
            const SizedBox(height: 28),
            Consumer<AppProvider>(
              builder: (context, app, _) => CustomButton(
                text: 'Lưu hồ sơ',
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

class _AvatarImage extends StatelessWidget {
  final String pathOrUrl;
  final double size;

  const _AvatarImage({required this.pathOrUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    if (pathOrUrl.isEmpty) return _AvatarFallback(primary: primary, size: size);

    final file = File(pathOrUrl);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _AvatarFallback(primary: primary, size: size),
      );
    }

    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return Image.network(
        pathOrUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _AvatarFallback(primary: primary, size: size),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                value: progress.expectedTotalBytes != null
                    ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
      );
    }

    return _AvatarFallback(primary: primary, size: size);
  }
}

class _AvatarFallback extends StatelessWidget {
  final Color primary;
  final double size;

  const _AvatarFallback({required this.primary, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: primary.withOpacity(0.12),
      child: Icon(Icons.person_rounded, color: primary, size: size),
    );
  }
}
