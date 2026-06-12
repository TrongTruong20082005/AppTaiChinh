import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/local/sqlite_database.dart';
import '../../providers/app_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/app_text.dart';
import '../../widgets/finance_ui.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  bool _busy = false;
  String? _lastBackupPath;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.tr(context, 'Sao lưu & khôi phục', 'Backup & restore')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          FinanceCard(
            color: const Color(0xFFE7F8F1),
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CategoryIconBubble(
                  icon: Icons.cloud_done_outlined,
                  size: 48,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppText.tr(context, 'Dữ liệu SQLite local', 'Local SQLite data'),
                        style: const TextStyle(
                          color: kText,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppText.tr(
                          context,
                          'App sẽ sao lưu toàn bộ file SQLite để bạn có thể chuyển dữ liệu sang máy khác rồi khôi phục lại.',
                          'The app backs up the whole SQLite file so you can move it to another device and restore it later.',
                        ),
                        style: const TextStyle(color: kMuted, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _DataCountCard(
                  icon: Icons.account_balance_wallet_outlined,
                  title: AppText.tr(context, 'Ví', 'Wallets'),
                  value: app.wallets.length.toString(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DataCountCard(
                  icon: Icons.receipt_long_outlined,
                  title: AppText.tr(context, 'Giao dịch', 'Transactions'),
                  value: app.transactions.length.toString(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _DataCountCard(
                  icon: Icons.pie_chart_outline_rounded,
                  title: AppText.tr(context, 'Ngân sách', 'Budgets'),
                  value: app.budgets.length.toString(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DataCountCard(
                  icon: Icons.flag_outlined,
                  title: AppText.tr(context, 'Mục tiêu', 'Goals'),
                  value: app.goals.length.toString(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _ActionCard(
            icon: Icons.backup_outlined,
            title: AppText.tr(context, 'Sao lưu dữ liệu', 'Back up data'),
            subtitle: AppText.tr(
              context,
              'Tạo file .db từ dữ liệu SQLite hiện tại và chia sẻ qua Drive, Zalo, Gmail hoặc lưu vào máy.',
              'Create a .db file from the current SQLite data and share it via Drive, Zalo, Gmail or save it locally.',
            ),
            buttonText: AppText.tr(context, 'Tạo file backup', 'Create backup file'),
            onPressed: _busy ? null : _backupDatabase,
          ),
          const SizedBox(height: 12),
          _ActionCard(
            icon: Icons.restore_page_outlined,
            title: AppText.tr(context, 'Khôi phục dữ liệu', 'Restore data'),
            subtitle: AppText.tr(
              context,
              'Chọn file backup .db đã tạo trước đó. Dữ liệu hiện tại trên máy này sẽ được thay bằng dữ liệu trong file backup.',
              'Choose a previously created .db backup file. Current data on this device will be replaced by the backup data.',
            ),
            buttonText: AppText.tr(context, 'Chọn file để khôi phục', 'Choose file to restore'),
            danger: true,
            onPressed: _busy ? null : _restoreDatabase,
          ),
          const SizedBox(height: 16),
          FinanceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: kPrimary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      AppText.tr(context, 'Lưu ý', 'Note'),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppText.tr(
                    context,
                    'Backup này lưu ví, giao dịch, ngân sách, mục tiêu, danh mục, tài khoản local và ngôn ngữ. Ảnh đại diện là file riêng trên thiết bị nên sau khi khôi phục sang máy khác bạn có thể chọn lại ảnh.',
                    'This backup stores wallets, transactions, budgets, goals, categories, local accounts and language settings. The avatar image is a separate local file, so after restoring on another device you can choose the avatar again.',
                  ),
                  style: const TextStyle(color: kMuted, height: 1.45, fontSize: 13),
                ),
                if (_lastBackupPath != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    AppText.tr(context, 'File backup vừa tạo:', 'Latest backup file:'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _lastBackupPath!,
                    style: const TextStyle(color: kMuted, height: 1.35, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _backupDatabase() async {
    setState(() => _busy = true);
    try {
      await context.read<AppProvider>().persistNow();
      final path = await SqliteDatabase.instance.createBackupFile();
      if (!mounted) return;
      setState(() => _lastBackupPath = path);
      await Share.shareXFiles(
        [XFile(path)],
        text: _text(
          'File sao lưu dữ liệu SQLite của app tài chính.',
          'SQLite backup file from the finance app.',
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_text('Đã tạo file backup thành công.', 'Backup file created successfully.')),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreDatabase() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_text('Khôi phục dữ liệu?', 'Restore data?')),
        content: Text(
          _text(
            'Dữ liệu hiện tại trên máy này sẽ được thay bằng dữ liệu trong file backup. Bạn có muốn tiếp tục không?',
            'Current data on this device will be replaced by the backup file. Do you want to continue?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_text('Hủy', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_text('Tiếp tục', 'Continue')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(_text('Đang mở trình chọn file...', 'Opening file picker...')),
      ),
    );

    FilePickerResult? result;
    try {
      // Dùng FileType.any để emulator/Android mở được trình chọn file ổn định hơn.
      // withData=true giúp khôi phục được cả file chọn từ Drive hoặc document provider
      // trong trường hợp picker không trả về đường dẫn trực tiếp.
      result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
        withData: true,
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showError('${_text('Không mở được trình chọn file', 'Could not open file picker')}: ${error.message ?? error.code}');
      return;
    }

    if (!mounted) return;
    final pickedFile = result?.files.single;
    if (pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_text('Bạn chưa chọn file backup.', 'No backup file selected.'))),
      );
      return;
    }

    final restorePath = await _preparePickedBackupFile(pickedFile);
    if (restorePath == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_text('Không đọc được file backup đã chọn.', 'Could not read the selected backup file.'))),
      );
      return;
    }

    final fileName = pickedFile.name.toLowerCase();
    if (!fileName.endsWith('.db') && !restorePath.toLowerCase().endsWith('.db')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_text('Vui lòng chọn đúng file backup .db.', 'Please choose a .db backup file.'))),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      await SqliteDatabase.instance.restoreFromBackupFile(restorePath);
      if (!mounted) return;
      await context.read<AppProvider>().reloadAfterDatabaseRestore();
      if (!mounted) return;
      await context.read<LanguageProvider>().load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_text('Khôi phục dữ liệu thành công.', 'Data restored successfully.')),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }


  Future<String?> _preparePickedBackupFile(PlatformFile pickedFile) async {
    final directPath = pickedFile.path;
    if (directPath != null && directPath.isNotEmpty && await File(directPath).exists()) {
      return directPath;
    }

    final bytes = pickedFile.bytes;
    if (bytes == null || bytes.isEmpty) return null;

    final tempDir = await getTemporaryDirectory();
    final safeName = pickedFile.name.toLowerCase().endsWith('.db')
        ? pickedFile.name
        : '${pickedFile.name}.db';
    final tempPath = path.join(
      tempDir.path,
      'restore_${DateTime.now().millisecondsSinceEpoch}_$safeName',
    );
    final tempFile = File(tempPath);
    await tempFile.writeAsBytes(bytes, flush: true);
    return tempFile.path;
  }

  String _text(String vi, String en) {
    return context.read<LanguageProvider>().isEnglish ? en : vi;
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFE53935),
        content: Text('${_text('Không thể thực hiện thao tác', 'Action failed')}: $error'),
      ),
    );
  }
}

class _DataCountCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DataCountCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return FinanceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CategoryIconBubble(icon: icon, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: kPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kMuted, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonText;
  final bool danger;
  final VoidCallback? onPressed;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onPressed,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? const Color(0xFFE53935) : kPrimary;
    return FinanceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CategoryIconBubble(icon: icon, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    const SizedBox(height: 5),
                    Text(subtitle, style: const TextStyle(color: kMuted, height: 1.4, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(danger ? Icons.upload_file_rounded : Icons.ios_share_rounded),
              label: Text(buttonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
