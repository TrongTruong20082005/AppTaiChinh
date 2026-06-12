import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/finance_ui.dart';

class ExportDataScreen extends StatefulWidget {
  const ExportDataScreen({super.key});

  @override
  State<ExportDataScreen> createState() => _ExportDataScreenState();
}

class _ExportDataScreenState extends State<ExportDataScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final exports = _buildExports(app);
    final selected = exports[_selectedIndex];

    return Scaffold(
      appBar: AppBar(title: const Text('Xuất dữ liệu CSV/Excel')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          FinanceCard(
            color: const Color(0xFFE7F8F1),
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                CategoryIconBubble(icon: Icons.file_download_outlined, size: 46),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Dữ liệu được lấy trực tiếp từ SQLite của tài khoản đang đăng nhập. File CSV có thể mở bằng Excel.',
                    style: TextStyle(color: kText, fontWeight: FontWeight.w800, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _ExportStat(title: 'Giao dịch', value: app.transactions.length.toString(), icon: Icons.receipt_long_outlined)),
              const SizedBox(width: 10),
              Expanded(child: _ExportStat(title: 'Ví', value: app.wallets.length.toString(), icon: Icons.account_balance_wallet_outlined)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _ExportStat(title: 'Ngân sách', value: app.budgets.length.toString(), icon: Icons.pie_chart_outline_rounded)),
              const SizedBox(width: 10),
              Expanded(child: _ExportStat(title: 'Mục tiêu', value: app.goals.length.toString(), icon: Icons.flag_outlined)),
            ],
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Chọn dữ liệu xuất'),
          const SizedBox(height: 10),
          ...List.generate(exports.length, (index) {
            final item = exports[index];
            return _ExportOption(
              icon: item.icon,
              title: item.title,
              subtitle: item.subtitle,
              selected: index == _selectedIndex,
              onTap: () => setState(() => _selectedIndex = index),
            );
          }),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _copyCsv(selected),
            icon: const Icon(Icons.copy_rounded),
            label: Text('Sao chép ${selected.fileName}'),
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _previewCsv(selected),
            icon: const Icon(Icons.table_view_rounded),
            label: const Text('Xem trước nội dung CSV'),
            style: OutlinedButton.styleFrom(
              foregroundColor: kPrimary,
              side: const BorderSide(color: kPrimary),
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
          const SizedBox(height: 16),
          FinanceCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Hướng dẫn: bấm “Sao chép”, mở Excel/Google Sheets, dán dữ liệu vào ô A1. CSV dùng dấu phẩy và đã có tiêu đề cột.',
              style: const TextStyle(color: kMuted, height: 1.4, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  List<_ExportFile> _buildExports(AppProvider app) {
    return [
      _ExportFile(
        icon: Icons.receipt_long_outlined,
        title: 'Giao dịch',
        subtitle: '${app.transactions.length} dòng giao dịch thu/chi',
        fileName: 'giao_dich.csv',
        csv: _transactionsCsv(app),
      ),
      _ExportFile(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Ví tiền',
        subtitle: '${app.wallets.length} ví và số dư hiện tại',
        fileName: 'vi_tien.csv',
        csv: _walletsCsv(app),
      ),
      _ExportFile(
        icon: Icons.pie_chart_outline_rounded,
        title: 'Ngân sách',
        subtitle: '${app.budgets.length} ngân sách theo tháng',
        fileName: 'ngan_sach.csv',
        csv: _budgetsCsv(app),
      ),
      _ExportFile(
        icon: Icons.flag_outlined,
        title: 'Mục tiêu',
        subtitle: '${app.goals.length} mục tiêu tài chính',
        fileName: 'muc_tieu.csv',
        csv: _goalsCsv(app),
      ),
      _ExportFile(
        icon: Icons.dataset_outlined,
        title: 'Tất cả dữ liệu',
        subtitle: 'Giao dịch, ví, ngân sách và mục tiêu',
        fileName: 'du_lieu_tai_chinh.csv',
        csv: [
          '### GIAO DICH',
          _transactionsCsv(app),
          '',
          '### VI TIEN',
          _walletsCsv(app),
          '',
          '### NGAN SACH',
          _budgetsCsv(app),
          '',
          '### MUC TIEU',
          _goalsCsv(app),
        ].join('\n'),
      ),
    ];
  }

  String _transactionsCsv(AppProvider app) {
    final rows = <List<String>>[
      ['Ngày', 'Loại', 'Danh mục', 'Ví', 'Số tiền', 'Ghi chú'],
      ...app.transactions.map((item) {
        final category = app.findCategory(item.categoryId)?.name ?? item.categoryId;
        final wallet = app.findWallet(item.walletId)?.name ?? item.walletId;
        return [
          AppFormatters.date(item.date),
          item.type == TransactionType.income ? 'Thu nhập' : 'Chi tiêu',
          category,
          wallet,
          item.amount.toStringAsFixed(0),
          item.note,
        ];
      }),
    ];
    return _toCsv(rows);
  }

  String _walletsCsv(AppProvider app) {
    return _toCsv([
      ['Tên ví', 'Loại ví', 'Số dư'],
      ...app.wallets.map((item) => [item.name, walletTypeToString(item.type), item.balance.toStringAsFixed(0)]),
    ]);
  }

  String _budgetsCsv(AppProvider app) {
    return _toCsv([
      ['Tháng', 'Năm', 'Danh mục', 'Hạn mức', 'Đã chi'],
      ...app.budgets.map((item) => [
            item.month.toString(),
            item.year.toString(),
            app.findCategory(item.categoryId)?.name ?? item.categoryId,
            item.limitAmount.toStringAsFixed(0),
            item.spentAmount.toStringAsFixed(0),
          ]),
    ]);
  }

  String _goalsCsv(AppProvider app) {
    return _toCsv([
      ['Mục tiêu', 'Số tiền mục tiêu', 'Đã tiết kiệm', 'Hạn hoàn thành', 'Hoàn thành'],
      ...app.goals.map((item) => [
            item.name,
            item.targetAmount.toStringAsFixed(0),
            item.currentAmount.toStringAsFixed(0),
            AppFormatters.date(item.deadline),
            item.isCompleted ? 'Có' : 'Không',
          ]),
    ]);
  }

  String _toCsv(List<List<String>> rows) {
    return rows.map((row) => row.map(_escapeCsv).join(',')).join('\n');
  }

  String _escapeCsv(String value) {
    final text = value.replaceAll('"', '""');
    if (text.contains(',') || text.contains('\n') || text.contains('"')) return '"$text"';
    return text;
  }

  Future<void> _copyCsv(_ExportFile file) async {
    await Clipboard.setData(ClipboardData(text: file.csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã sao chép ${file.fileName}. Có thể dán vào Excel/Google Sheets.')),
    );
  }

  void _previewCsv(_ExportFile file) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (context, controller) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(file.fileName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(16)),
                  child: SingleChildScrollView(
                    controller: controller,
                    child: SelectableText(file.csv, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.35)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExportFile {
  final IconData icon;
  final String title;
  final String subtitle;
  final String fileName;
  final String csv;

  const _ExportFile({required this.icon, required this.title, required this.subtitle, required this.fileName, required this.csv});
}

class _ExportStat extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _ExportStat({required this.title, required this.value, required this.icon});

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
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kPrimary)),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kMuted, fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _ExportOption({required this.icon, required this.title, required this.subtitle, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: FinanceCard(
        onTap: onTap,
        radius: 20,
        color: selected ? const Color(0xFFE7F8F1) : Colors.white,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CategoryIconBubble(icon: icon, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: kMuted, fontSize: 12)),
                ],
              ),
            ),
            Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined, color: selected ? kPrimary : const Color(0xFFCBD5E1)),
          ],
        ),
      ),
    );
  }
}
