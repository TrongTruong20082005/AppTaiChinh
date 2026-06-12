import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_text.dart';
import '../../widgets/finance_ui.dart';
import '../report/report_screen.dart';
import '../services/service_screens.dart';
import '../settings/settings_screen.dart';
import '../transaction/add_transaction_screen.dart';
import '../transaction/transaction_history_screen.dart';
import '../wallet/wallet_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AppProvider>().loadHomeData());
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final pages = const [_HomePage(), WalletScreen(), SizedBox.shrink(), ReportScreen(), SettingsScreen()];

    return Scaffold(
      body: pages[app.bottomIndex],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        heroTag: 'main-add-transaction',
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen()));
          if (context.mounted) context.read<AppProvider>().loadHomeData();
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        elevation: 18,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 68,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.home_outlined, label: AppText.tr(context, 'Trang chủ'), selected: app.bottomIndex == 0, onTap: () => app.setBottomIndex(0)),
              _NavItem(icon: Icons.account_balance_wallet_outlined, label: AppText.tr(context, 'Ví'), selected: app.bottomIndex == 1, onTap: () => app.setBottomIndex(1)),
              const SizedBox(width: 46),
              _NavItem(icon: Icons.bar_chart_outlined, label: AppText.tr(context, 'Báo cáo'), selected: app.bottomIndex == 3, onTap: () => app.setBottomIndex(3)),
              _NavItem(icon: Icons.settings_outlined, label: AppText.tr(context, 'Cài đặt'), selected: app.bottomIndex == 4, onTap: () => app.setBottomIndex(4)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final recent = app.transactions.take(3).toList();
    final walletPreview = _homeWalletPreview(app.wallets);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: kPrimary,
          onRefresh: app.loadHomeData,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
            children: [
              HeaderTitle(title: app.currentUser?.fullName ?? AppText.tr(context, 'Tài khoản của bạn'), onProfileTap: () => app.setBottomIndex(4), onBell: () => _showBudgetWarning(context)),
              const SizedBox(height: 8),
              BalanceHeroCard(label: AppText.tr(context, 'Tổng số dư'), amount: app.totalBalance, footer: _homeFooter(context, app)),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: _QuickAction(icon: Icons.add_circle_outline, label: AppText.tr(context, 'Nạp\ntiền'), onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen(initialType: TransactionType.income, lockType: true))); if (context.mounted) context.read<AppProvider>().loadHomeData(); })),
                  const SizedBox(width: 12),
                  Expanded(child: _QuickAction(icon: Icons.send_outlined, label: AppText.tr(context, 'Chuyển\nkhoản'), white: true, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferMoneyScreen())))),
                ],
              ),
              const SizedBox(height: 18),
              SectionHeader(title: 'Ví của tôi', action: 'Xem tất cả', onTap: () => app.setBottomIndex(1)),
              const SizedBox(height: 8),
              if (walletPreview.isEmpty)
                EmptyState(icon: Icons.wallet_outlined, message: AppText.tr(context, 'Chưa có ví nào.'))
              else
                Row(
                  children: [
                    for (var index = 0; index < walletPreview.length; index++) ...[
                      Expanded(child: _WalletMini(wallet: walletPreview[index])),
                      if (index < walletPreview.length - 1) const SizedBox(width: 10),
                    ],
                  ],
                ),
              const SizedBox(height: 18),
              SectionHeader(title: 'Dịch vụ yêu thích', action: 'Tất cả', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoriteServicesScreen()))),
              const SizedBox(height: 8),
              FinanceCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _ServiceItem(icon: Icons.phone_android, label: AppText.tr(context, 'Nạp điện\nthoại'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PhoneTopUpScreen()))),
                    _ServiceItem(icon: Icons.qr_code_2, label: AppText.tr(context, 'Quét mã\nQR'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QrPaymentScreen()))),
                    _ServiceItem(icon: Icons.receipt_long, label: AppText.tr(context, 'Hóa\nđơn'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BillPaymentScreen()))),
                    _ServiceItem(icon: Icons.bar_chart, label: AppText.tr(context, 'Mua\ndata'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BuyDataScreen()))),
                    _ServiceItem(icon: Icons.swap_horiz, label: AppText.tr(context, 'Chuyển\ntiền'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferMoneyScreen()))),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SectionHeader(title: 'Giao dịch gần đây', action: 'Lịch sử', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionHistoryScreen()))),
              const SizedBox(height: 8),
              if (recent.isEmpty)
                EmptyState(icon: Icons.receipt_long_outlined, message: AppText.tr(context, 'Chưa có giao dịch nào.'))
              else
                FinanceCard(
                  padding: EdgeInsets.zero,
                  child: Column(children: recent.map((transaction) => _TransactionRow(transaction: transaction, category: app.findCategory(transaction.categoryId))).toList()),
                ),
              const SizedBox(height: 18),
              if (app.transactions.isNotEmpty)
                FinanceCard(
                  color: const Color(0xFFE7F8F1),
                  onTap: () => app.setBottomIndex(3),
                  child: Row(
                    children: [
                      const CategoryIconBubble(icon: Icons.auto_graph_rounded),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_dynamicTip(context, app), style: const TextStyle(fontWeight: FontWeight.w800, height: 1.35))),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static List<WalletModel> _homeWalletPreview(List<WalletModel> wallets) {
    final selected = <WalletModel>[];

    WalletModel? primaryWallet;
    for (final wallet in wallets) {
      final name = wallet.name.trim().toLowerCase();
      if (wallet.id == 'w001' || name == 'ví chính' || name == 'vi chinh') {
        primaryWallet = wallet;
        break;
      }
    }
    if (primaryWallet == null && wallets.isNotEmpty) primaryWallet = wallets.first;
    if (primaryWallet != null) selected.add(primaryWallet);

    WalletModel? savingWallet;
    for (final wallet in wallets) {
      final name = wallet.name.trim().toLowerCase();
      final isSelected = selected.any((item) => item.id == wallet.id);
      if (!isSelected && (wallet.type == WalletType.saving || wallet.id == 'w002' || name == 'tiết kiệm' || name == 'tiet kiem')) {
        savingWallet = wallet;
        break;
      }
    }
    if (savingWallet != null) selected.add(savingWallet);

    for (final wallet in wallets) {
      if (selected.length >= 2) break;
      if (!selected.any((item) => item.id == wallet.id)) selected.add(wallet);
    }

    return selected.take(2).toList();
  }

  static String _homeFooter(BuildContext context, AppProvider app) {
    if (app.transactions.isEmpty) return AppText.tr(context, 'Chưa có giao dịch trong dữ liệu');
    final incomeCount = app.transactions.where((item) => item.type == TransactionType.income).length;
    final expenseCount = app.transactions.where((item) => item.type == TransactionType.expense).length;
    if (AppText.isEnglish(context)) return '$incomeCount income records, $expenseCount expense records';
    return '$incomeCount khoản thu, $expenseCount khoản chi';
  }

  static String _dynamicTip(BuildContext context, AppProvider app) {
    final expenses = app.transactions.where((item) => item.type == TransactionType.expense).toList();
    if (expenses.isEmpty) {
      return AppText.isEnglish(context) ? 'Financial report\nYou do not have any expense data yet.' : 'Báo cáo tài chính\nBạn chưa có khoản chi nào trong dữ liệu hiện tại.';
    }
    final totals = <String, double>{};
    for (final transaction in expenses) {
      totals[transaction.categoryId] = (totals[transaction.categoryId] ?? 0) + transaction.amount;
    }
    final topEntry = totals.entries.reduce((a, b) => a.value >= b.value ? a : b);
    final category = app.findCategory(topEntry.key);
    return AppText.isEnglish(context) ? 'Financial tip\n${category?.name ?? 'Spending'} is your largest expense: ${AppFormatters.money(topEntry.value)}.' : 'Mẹo tài chính\n${category?.name ?? 'Chi tiêu'} đang là khoản chi lớn nhất: ${AppFormatters.money(topEntry.value)}.';
  }

  static void _showBudgetWarning(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(AppText.tr(context, 'Cảnh báo vượt ngân sách')),
        content: Text(AppText.tr(context, 'Một số danh mục sắp chạm hạn mức. Vào Báo cáo > Thiết lập ngân sách để xem chi tiết.')),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(AppText.tr(context, 'Đóng')))],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool white;

  const _QuickAction({required this.icon, required this.label, required this.onTap, this.white = false});

  @override
  Widget build(BuildContext context) {
    final isTopUp = !white;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: white ? Colors.white : kPrimary,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: white ? const Color(0xFFE5E7EB) : kPrimary,
          ),
          boxShadow: [
            BoxShadow(
              color: (white ? Colors.black : kPrimary).withOpacity(white ? 0.04 : 0.18),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isTopUp)
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 14),
              )
            else
              Icon(icon, color: kPrimary, size: 18),
            const SizedBox(width: 8),
            Text(
              AppText.tr(context, label),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: white ? kPrimaryDark : Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12.5,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletMini extends StatelessWidget {
  final WalletModel wallet;
  const _WalletMini({required this.wallet});

  @override
  Widget build(BuildContext context) {
    return FinanceCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CategoryIconBubble(icon: AppFormatters.walletIcon(wallet.type), size: 38),
        const SizedBox(height: 12),
        Text(wallet.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kMuted, fontSize: 12, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(AppFormatters.money(wallet.balance), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
      ]),
    );
  }
}

class _ServiceItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ServiceItem({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: Column(children: [CategoryIconBubble(icon: icon, size: 42), const SizedBox(height: 6), Text(AppText.tr(context, label), textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))]));
  }
}

class _TransactionRow extends StatelessWidget {
  final TransactionModel transaction;
  final CategoryModel? category;
  const _TransactionRow({required this.transaction, this.category});
  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? kPrimary : kDanger;
    return InkWell(
      onTap: () => _showTransactionActions(context, transaction, category),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          CategoryIconBubble(category: category, color: color),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(transaction.title, style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text(AppFormatters.date(transaction.date), style: const TextStyle(color: kMuted, fontSize: 11))])),
          Text('${isIncome ? '+' : '-'}${AppFormatters.money(transaction.amount)}', style: TextStyle(color: color, fontWeight: FontWeight.w900)),
        ]),
      ),
    );
  }

  static void _showTransactionActions(BuildContext context, TransactionModel transaction, CategoryModel? category) {
    final isIncome = transaction.type == TransactionType.income;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(transaction.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text("${isIncome ? AppText.tr(context, 'Thu nhập') : AppText.tr(context, 'Chi tiêu')} • ${category?.name ?? AppText.tr(context, 'Danh mục')}", style: const TextStyle(color: kMuted)),
            const SizedBox(height: 8),
            Text('${isIncome ? '+' : '-'}${AppFormatters.money(transaction.amount)}', style: TextStyle(color: isIncome ? kPrimary : kDanger, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(AppText.tr(context, 'Đóng')))),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: kDanger, foregroundColor: Colors.white),
                  onPressed: () async {
                    final app = context.read<AppProvider>();
                    await app.deleteTransaction(transaction.id);
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: Text(AppText.tr(context, 'Xóa')), 
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 62,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: selected ? const Color(0xFFE0F7EE) : Colors.transparent, borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: selected ? kPrimary : const Color(0xFF90A0AE), size: 22)),
          Text(AppText.tr(context, label), style: TextStyle(color: selected ? kPrimary : const Color(0xFF90A0AE), fontWeight: selected ? FontWeight.w900 : FontWeight.w600, fontSize: 10)),
        ]),
      ),
    );
  }
}
