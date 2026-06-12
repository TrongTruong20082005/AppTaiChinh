import 'package:flutter/material.dart';
import '../../data/data.dart';

class RecurringTransactionItem {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final String walletId;
  final String frequency;
  final DateTime nextDate;
  final bool isActive;

  const RecurringTransactionItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.walletId,
    required this.frequency,
    required this.nextDate,
    this.isActive = true,
  });

  factory RecurringTransactionItem.fromJson(Map<String, dynamic> json) {
    return RecurringTransactionItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      type: transactionTypeFromString(json['type']?.toString() ?? 'expense'),
      categoryId: json['categoryId']?.toString() ?? '',
      walletId: json['walletId']?.toString() ?? '',
      frequency: json['frequency']?.toString() ?? 'Hàng tháng',
      nextDate: DateTime.tryParse(json['nextDate']?.toString() ?? '') ??
          DateTime.now(),
      isActive: json['isActive'] == 0 ? false : json['isActive'] != false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': transactionTypeToString(type),
      'categoryId': categoryId,
      'walletId': walletId,
      'frequency': frequency,
      'nextDate': nextDate.toIso8601String(),
      'isActive': isActive,
    };
  }

  RecurringTransactionItem copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    String? categoryId,
    String? walletId,
    String? frequency,
    DateTime? nextDate,
    bool? isActive,
  }) {
    return RecurringTransactionItem(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      walletId: walletId ?? this.walletId,
      frequency: frequency ?? this.frequency,
      nextDate: nextDate ?? this.nextDate,
      isActive: isActive ?? this.isActive,
    );
  }
}

class AppProvider extends ChangeNotifier with WidgetsBindingObserver {
  AppProvider() {
    WidgetsBinding.instance.addObserver(this);
    _loadRecurringTransactions();
    _loadPaidBills();
  }

  final AuthRepository authRepository = AuthRepository(AuthService());
  final WalletRepository walletRepository = WalletRepository(WalletService());
  final TransactionRepository transactionRepository =
      TransactionRepository(TransactionService());
  final BudgetRepository budgetRepository = BudgetRepository(BudgetService());
  final GoalRepository goalRepository = GoalRepository(GoalService());
  final NotificationService notificationService = NotificationService();

  UserModel? currentUser;
  List<WalletModel> wallets = [];
  List<CategoryModel> categories = [];
  List<TransactionModel> transactions = [];
  List<BudgetModel> budgets = [];
  List<GoalModel> goals = [];
  List<RecurringTransactionItem> recurringTransactions = [];

  Set<String> paidBillIds = <String>{};

  double totalBalance = 0;
  double totalIncome = 0;
  double totalExpense = 0;
  bool isLoading = false;
  String? errorMessage;
  int bottomIndex = 0;

  String get activeUserId => currentUser?.id ?? 'u001';

  Future<void> _loadRecurringTransactions() async {
    try {
      final rows = await SqliteDatabase.instance.getRecurringTransactions();
      recurringTransactions = rows
          .map((item) => RecurringTransactionItem.fromJson(item))
          .toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveRecurringTransactions() async {
    try {
      await SqliteDatabase.instance.saveRecurringTransactions(
        recurringTransactions.map((item) => item.toJson()).toList(),
      );
    } catch (_) {}
  }

  Future<void> _loadPaidBills() async {
    try {
      paidBillIds = await SqliteDatabase.instance.getPaidBillIds();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _savePaidBills() async {
    try {
      await SqliteDatabase.instance.savePaidBillIds(paidBillIds);
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      SqliteDatabase.instance.save();
      _saveRecurringTransactions();
      _savePaidBills();
    }
  }

  @override
  void dispose() {
    SqliteDatabase.instance.save();
    _saveRecurringTransactions();
    _savePaidBills();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> persistNow() async {
    await SqliteDatabase.instance.save();
    await _saveRecurringTransactions();
    await _savePaidBills();
  }


  Future<void> reloadAfterDatabaseRestore() async {
    _setLoading(true);
    try {
      await SqliteDatabase.instance.reload();

      final previousUserId = currentUser?.id;
      if (previousUserId != null && previousUserId.isNotEmpty) {
        final matches = SqliteDatabase.instance.users.where(
          (user) => user.id == previousUserId,
        );
        if (matches.isNotEmpty) {
          currentUser = matches.first;
        } else if (SqliteDatabase.instance.users.isNotEmpty) {
          currentUser = SqliteDatabase.instance.users.first;
        }
      } else if (SqliteDatabase.instance.users.isNotEmpty) {
        currentUser = SqliteDatabase.instance.users.first;
      }

      await _loadRecurringTransactions();
      await _loadPaidBills();
      await loadHomeData();
      errorMessage = null;
    } catch (error) {
      errorMessage = error.toString();
    }
    _setLoading(false);
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void setBottomIndex(int index) {
    bottomIndex = index;
    notifyListeners();
  }

  Future<bool> restoreSession() async {
    final user = await authRepository.loadCurrentFirebaseUser();
    if (user == null) return false;
    currentUser = user;
    errorMessage = null;
    await loadHomeData();
    return true;
  }

  Future<bool> login({
    required String emailOrPhone,
    required String password,
  }) async {
    _setLoading(true);
    final response = await authRepository.login(
      emailOrPhone: emailOrPhone,
      password: password,
    );

    if (response.success && response.data != null) {
      currentUser = response.data;
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }

    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<bool> loginWithGoogle() async {
    _setLoading(true);
    final response = await authRepository.loginWithGoogle();

    if (response.success && response.data != null) {
      currentUser = response.data;
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }

    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<bool> loginWithVerifiedPhone({required String phone}) async {
    _setLoading(true);
    final response = await authRepository.loginWithVerifiedPhone(phone: phone);

    if (response.success && response.data != null) {
      currentUser = response.data;
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }

    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<bool> sendOtp({required String phone}) async {
    _setLoading(true);
    final response = await authRepository.sendOtp(phone: phone);
    errorMessage = response.success ? null : response.message;
    _setLoading(false);
    return response.success;
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    final response = await authRepository.register(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );

    if (response.success && response.data != null) {
      currentUser = response.data;
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }

    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<bool> verifyOtp({required String phone, required String otp}) async {
    _setLoading(true);
    final response = await authRepository.verifyOtp(phone: phone, otp: otp);
    errorMessage = response.success ? null : response.message;
    _setLoading(false);
    return response.success;
  }


  Future<bool> sendResetPasswordEmail({required String email}) async {
    _setLoading(true);
    final response = await authRepository.sendResetPasswordEmail(email: email);
    errorMessage = response.success ? null : response.message;
    _setLoading(false);
    return response.success;
  }


  Future<bool> checkResetPasswordEmail({required String email}) async {
    _setLoading(true);
    final response = await authRepository.checkResetPasswordEmail(email: email);
    errorMessage = response.success ? null : response.message;
    _setLoading(false);
    return response.success;
  }

  Future<bool> resetPasswordByEmail({
    required String email,
    required String newPassword,
  }) async {
    _setLoading(true);
    final response = await authRepository.resetPasswordByEmail(
      email: email,
      newPassword: newPassword,
    );
    errorMessage = response.success ? null : response.message;
    _setLoading(false);
    return response.success;
  }

  Future<bool> resetPassword({
    required String emailOrPhone,
    required String newPassword,
  }) async {
    _setLoading(true);
    final response = await authRepository.resetPassword(
      emailOrPhone: emailOrPhone,
      newPassword: newPassword,
    );
    errorMessage = response.success ? null : response.message;
    _setLoading(false);
    return response.success;
  }

  Future<bool> resetPasswordWithOtp({
    required String email,
    required String phone,
    required String otp,
    required String newPassword,
  }) async {
    _setLoading(true);
    final response = await authRepository.resetPasswordWithOtp(
      email: email,
      phone: phone,
      otp: otp,
      newPassword: newPassword,
    );
    errorMessage = response.success ? null : response.message;
    _setLoading(false);
    return response.success;
  }

  Future<bool> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    String? avatarUrl,
  }) async {
    if (currentUser == null) return false;
    _setLoading(true);
    final response = await authRepository.updateProfile(
      currentUser!.copyWith(fullName: fullName, email: email, phone: phone, avatarUrl: avatarUrl ?? currentUser!.avatarUrl),
    );
    if (response.success && response.data != null) {
      currentUser = response.data;
      errorMessage = null;
      _setLoading(false);
      return true;
    }
    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<void> logout() async {
    await authRepository.logout();
    currentUser = null;
    wallets = [];
    transactions = [];
    budgets = [];
    goals = [];
    totalBalance = 0;
    totalIncome = 0;
    totalExpense = 0;
    bottomIndex = 0;
    notifyListeners();
  }

  Future<void> loadHomeData() async {
    await SqliteDatabase.instance.initialize();
    final userId = activeUserId;

    final walletResponse = await walletRepository.getWalletsByUserId(userId);
    final categoryResponse = await transactionRepository.getCategories();
    final transactionResponse =
        await transactionRepository.getTransactionsByUserId(userId);
    final budgetResponse = await budgetRepository.getBudgetsByUserId(userId);
    final goalResponse = await goalRepository.getGoalsByUserId(userId);
    final balanceResponse = await walletRepository.getTotalBalance(userId);
    final incomeResponse = await transactionRepository.getTotalIncome(userId);
    final expenseResponse = await transactionRepository.getTotalExpense(userId);

    if (walletResponse.success) wallets = walletResponse.data ?? [];
    if (categoryResponse.success) categories = categoryResponse.data ?? [];
    if (transactionResponse.success) {
      transactions = transactionResponse.data ?? [];
    }
    if (budgetResponse.success) budgets = budgetResponse.data ?? [];
    if (goalResponse.success) goals = goalResponse.data ?? [];
    if (balanceResponse.success) totalBalance = balanceResponse.data ?? 0;
    if (incomeResponse.success) totalIncome = incomeResponse.data ?? 0;
    if (expenseResponse.success) totalExpense = expenseResponse.data ?? 0;

    notifyListeners();
  }

  Future<bool> addTransaction({
    required String walletId,
    required String categoryId,
    required String title,
    required TransactionType type,
    required double amount,
    required DateTime date,
    String note = '',
  }) async {
    _setLoading(true);
    final transaction = TransactionModel(
      id: '',
      userId: activeUserId,
      walletId: walletId,
      categoryId: categoryId,
      title: title,
      type: type,
      amount: amount,
      date: date,
      note: note,
      createdAt: DateTime.now(),
    );

    final response = await transactionRepository.addTransaction(transaction);
    if (response.success) {
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }

    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<bool> deleteTransaction(String transactionId) async {
    _setLoading(true);
    final response = await transactionRepository.deleteTransaction(transactionId);
    if (response.success) {
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }
    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<bool> addWallet({
    required String name,
    required WalletType type,
    required double balance,
    String icon = 'wallet',
    String color = '#009966',
  }) async {
    _setLoading(true);
    final wallet = WalletModel(
      id: '',
      userId: activeUserId,
      name: name,
      type: type,
      balance: balance,
      icon: icon,
      color: color,
      createdAt: DateTime.now(),
    );

    final response = await walletRepository.addWallet(wallet);
    if (response.success) {
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }

    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<bool> addCategory({
    required String name,
    required TransactionType type,
    required String icon,
    required String color,
  }) async {
    _setLoading(true);
    await Future.delayed(const Duration(milliseconds: 250));
    if (name.trim().isEmpty) {
      errorMessage = 'Tên danh mục không được để trống';
      _setLoading(false);
      return false;
    }
    final category = CategoryModel(
      id: SqliteDatabase.instance.generateId('c'),
      name: name.trim(),
      type: type,
      icon: icon,
      color: color,
    );
    SqliteDatabase.instance.categories.add(category);
    await SqliteDatabase.instance.save();
    await loadHomeData();
    errorMessage = null;
    _setLoading(false);
    return true;
  }

  Future<bool> updateCategory({
    required String id,
    required String name,
    required TransactionType type,
    required String icon,
    required String color,
  }) async {
    _setLoading(true);
    await Future.delayed(const Duration(milliseconds: 200));
    final index = SqliteDatabase.instance.categories.indexWhere((item) => item.id == id);
    if (index == -1) {
      errorMessage = 'Không tìm thấy danh mục cần sửa';
      _setLoading(false);
      return false;
    }
    if (name.trim().isEmpty) {
      errorMessage = 'Tên danh mục không được để trống';
      _setLoading(false);
      return false;
    }
    SqliteDatabase.instance.categories[index] = CategoryModel(
      id: id,
      name: name.trim(),
      type: type,
      icon: icon,
      color: color,
    );
    await SqliteDatabase.instance.save();
    await loadHomeData();
    errorMessage = null;
    _setLoading(false);
    return true;
  }

  Future<bool> deleteCategory(String id) async {
    _setLoading(true);
    await Future.delayed(const Duration(milliseconds: 200));
    final used = SqliteDatabase.instance.transactions.any((item) => item.categoryId == id) ||
        SqliteDatabase.instance.budgets.any((item) => item.categoryId == id) ||
        recurringTransactions.any((item) => item.categoryId == id);
    if (used) {
      errorMessage = 'Không thể xóa danh mục đã có giao dịch, ngân sách hoặc giao dịch định kỳ';
      _setLoading(false);
      return false;
    }
    final before = SqliteDatabase.instance.categories.length;
    SqliteDatabase.instance.categories.removeWhere((item) => item.id == id);
    if (SqliteDatabase.instance.categories.length == before) {
      errorMessage = 'Không tìm thấy danh mục cần xóa';
      _setLoading(false);
      return false;
    }
    await SqliteDatabase.instance.save();
    await loadHomeData();
    errorMessage = null;
    _setLoading(false);
    return true;
  }

  Future<bool> addBudget({
    required String categoryId,
    required double limitAmount,
    double spentAmount = 0,
  }) async {
    _setLoading(true);
    final now = DateTime.now();
    final response = await budgetRepository.addBudget(
      BudgetModel(
        id: '',
        userId: activeUserId,
        categoryId: categoryId,
        limitAmount: limitAmount,
        spentAmount: spentAmount,
        month: now.month,
        year: now.year,
        createdAt: now,
      ),
    );
    if (response.success) {
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }
    errorMessage = response.message;
    _setLoading(false);
    return false;
  }




  Future<bool> updateBudget({
    required String budgetId,
    required String categoryId,
    required double limitAmount,
  }) async {
    _setLoading(true);
    final index = budgets.indexWhere((item) => item.id == budgetId);
    if (index == -1) {
      errorMessage = 'Không tìm thấy ngân sách';
      _setLoading(false);
      return false;
    }

    final current = budgets[index];
    final response = await budgetRepository.updateBudget(
      current.copyWith(
        categoryId: categoryId,
        limitAmount: limitAmount,
      ),
    );
    if (response.success) {
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }
    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<bool> deleteBudget(String budgetId) async {
    _setLoading(true);
    final response = await budgetRepository.deleteBudget(budgetId);
    if (response.success) {
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }
    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<bool> addGoal({
    required String name,
    required double targetAmount,
    required double currentAmount,
    required DateTime deadline,
    String icon = 'flag',
    String color = '#009966',
  }) async {
    _setLoading(true);
    final response = await goalRepository.addGoal(
      GoalModel(
        id: '',
        userId: activeUserId,
        name: name,
        targetAmount: targetAmount,
        currentAmount: currentAmount,
        deadline: deadline,
        icon: icon,
        color: color,
        createdAt: DateTime.now(),
      ),
    );
    if (response.success) {
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }
    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<bool> addMoneyToGoal({
    required String goalId,
    required String walletId,
    required double amount,
  }) async {
    _setLoading(true);
    final response = await goalRepository.addMoneyToGoal(
      goalId: goalId,
      walletId: walletId,
      amount: amount,
    );
    if (response.success) {
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }
    errorMessage = response.message;
    _setLoading(false);
    return false;
  }



  Future<bool> deleteGoal(String goalId) async {
    _setLoading(true);
    final response = await goalRepository.deleteGoal(goalId);
    if (response.success) {
      errorMessage = null;
      await SqliteDatabase.instance.save();
      await loadHomeData();
      _setLoading(false);
      return true;
    }
    errorMessage = response.message;
    _setLoading(false);
    return false;
  }

  Future<void> addRecurringTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String categoryId,
    required String walletId,
    required String frequency,
    required DateTime nextDate,
  }) async {
    recurringTransactions.insert(
      0,
      RecurringTransactionItem(
        id: SqliteDatabase.instance.generateId('r'),
        title: title,
        amount: amount,
        type: type,
        categoryId: categoryId,
        walletId: walletId,
        frequency: frequency,
        nextDate: nextDate,
      ),
    );
    await _saveRecurringTransactions();
    await _savePaidBills();
    notifyListeners();
  }

  Future<void> deleteRecurringTransaction(String id) async {
    recurringTransactions.removeWhere((item) => item.id == id);
    await _saveRecurringTransactions();
    await _savePaidBills();
    notifyListeners();
  }

  void toggleRecurring(String id) {
    final index = recurringTransactions.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final item = recurringTransactions[index];
    recurringTransactions[index] = item.copyWith(isActive: !item.isActive);
    _saveRecurringTransactions();
    notifyListeners();
  }

  bool isBillPaid(String billId) => paidBillIds.contains(billId);

  Future<void> markBillAsPaid(String billId) async {
    if (paidBillIds.contains(billId)) return;
    paidBillIds.add(billId);
    await _savePaidBills();
    notifyListeners();
  }

  Future<void> unmarkBillPaid(String billId) async {
    if (!paidBillIds.remove(billId)) return;
    await _savePaidBills();
    notifyListeners();
  }

  CategoryModel? findCategory(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  WalletModel? findWallet(String id) {
    for (final wallet in wallets) {
      if (wallet.id == id) return wallet;
    }
    return null;
  }
}
