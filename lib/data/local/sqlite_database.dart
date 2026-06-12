import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../models/goal_model.dart';
import '../models/model_enums.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../models/wallet_model.dart';

class BankAccountRecord {
  final String accountNumber;
  final String accountName;
  final String bankName;

  const BankAccountRecord({
    required this.accountNumber,
    required this.accountName,
    required this.bankName,
  });

  factory BankAccountRecord.fromDb(Map<String, dynamic> row) {
    return BankAccountRecord(
      accountNumber: row['accountNumber']?.toString() ?? '',
      accountName: row['accountName']?.toString() ?? '',
      bankName: row['bankName']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toDb() => {
        'accountNumber': accountNumber,
        'accountName': accountName,
        'bankName': bankName,
      };
}

class RecentRecipientRecord extends BankAccountRecord {
  final String id;
  final String userId;
  final DateTime lastTransferAt;

  const RecentRecipientRecord({
    required this.id,
    required this.userId,
    required super.accountNumber,
    required super.accountName,
    required super.bankName,
    required this.lastTransferAt,
  });

  factory RecentRecipientRecord.fromDb(Map<String, dynamic> row) {
    return RecentRecipientRecord(
      id: row['id']?.toString() ?? '',
      userId: row['userId']?.toString() ?? '',
      accountNumber: row['accountNumber']?.toString() ?? '',
      accountName: row['accountName']?.toString() ?? '',
      bankName: row['bankName']?.toString() ?? '',
      lastTransferAt: DateTime.tryParse(row['lastTransferAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

/// SQLite local database cho đồ án quản lý tài chính.
///
/// Firebase chỉ dùng để xác thực tài khoản. Các dữ liệu tài chính như ví,
/// giao dịch, ngân sách, mục tiêu và danh mục được lưu thật trong SQLite
/// trên thiết bị đang chạy app.
class SqliteDatabase {
  SqliteDatabase._internal();

  static final SqliteDatabase instance = SqliteDatabase._internal();

  static const String databaseName = 'nhom11_finance_sqlite_nhom11_sample_v2_monthly.db';
  static const int databaseVersion = 6;

  Database? _database;
  bool _initialized = false;

  final List<UserModel> users = [];
  final Map<String, String> passwords = {};
  final List<WalletModel> wallets = [];
  final List<CategoryModel> categories = [];
  final List<TransactionModel> transactions = [];
  final List<BudgetModel> budgets = [];
  final List<GoalModel> goals = [];

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, databaseName);
    _database = await openDatabase(
      path,
      version: databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        await _onCreate(db, newVersion);
        await _createTransferTables(db);
        await _createAppSettingsTable(db);
      },
    );
    return _database!;
  }


  Future<String> databaseFilePath() async {
    final dbPath = await getDatabasesPath();
    return p.join(dbPath, databaseName);
  }

  Future<void> _closeDatabaseForFileOperation() async {
    if (_database != null) {
      try {
        await _database!.rawQuery('PRAGMA wal_checkpoint(FULL)');
      } catch (_) {}
      await _database!.close();
      _database = null;
    }
  }

  void _clearMemoryCache() {
    users.clear();
    passwords.clear();
    wallets.clear();
    categories.clear();
    transactions.clear();
    budgets.clear();
    goals.clear();
  }

  Future<String> createBackupFile() async {
    await initialize();
    await save();

    final sourcePath = await databaseFilePath();
    await _closeDatabaseForFileOperation();

    final source = File(sourcePath);
    if (!await source.exists()) {
      throw Exception('Không tìm thấy file SQLite để sao lưu.');
    }

    final tempDir = await getTemporaryDirectory();
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final backupPath = p.join(
      tempDir.path,
      'app_tai_chinh_backup_$stamp.db',
    );

    await source.copy(backupPath);
    await database;
    return backupPath;
  }


  Future<bool> _looksLikeSqliteDatabase(File file) async {
    if (!await file.exists()) return false;
    final length = await file.length();
    if (length < 100) return false;
    final randomAccess = await file.open();
    try {
      final headerBytes = await randomAccess.read(16);
      final header = String.fromCharCodes(headerBytes);
      return header == 'SQLite format 3\u0000';
    } finally {
      await randomAccess.close();
    }
  }

  Future<void> restoreFromBackupFile(String backupFilePath) async {
    final source = File(backupFilePath);
    if (!await source.exists()) {
      throw Exception('File backup không tồn tại.');
    }
    if (!await _looksLikeSqliteDatabase(source)) {
      throw Exception('File được chọn không phải database SQLite hợp lệ.');
    }

    await _closeDatabaseForFileOperation();

    final targetPath = await databaseFilePath();
    final target = File(targetPath);
    await target.parent.create(recursive: true);

    for (final suffix in ['', '-wal', '-shm']) {
      final file = File('$targetPath$suffix');
      if (await file.exists()) {
        await file.delete();
      }
    }

    await source.copy(targetPath);
    _initialized = false;
    _clearMemoryCache();
    await initialize();
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id TEXT PRIMARY KEY,
        fullName TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        avatarUrl TEXT NOT NULL,
        isPremium INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS passwords (
        userId TEXT PRIMARY KEY,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon TEXT NOT NULL,
        color TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS wallets (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL,
        icon TEXT NOT NULL,
        color TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS transactions (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        walletId TEXT NOT NULL,
        categoryId TEXT NOT NULL,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        note TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS budgets (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        categoryId TEXT NOT NULL,
        limitAmount REAL NOT NULL,
        spentAmount REAL NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS goals (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        name TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        currentAmount REAL NOT NULL,
        deadline TEXT NOT NULL,
        icon TEXT NOT NULL,
        color TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');


    await db.execute('''
      CREATE TABLE IF NOT EXISTS recurring_transactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        categoryId TEXT NOT NULL,
        walletId TEXT NOT NULL,
        frequency TEXT NOT NULL,
        nextDate TEXT NOT NULL,
        isActive INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS paid_bills (
        id TEXT PRIMARY KEY
      )
    ''');

    await _createTransferTables(db);
    await _createAppSettingsTable(db);
  }

  Future<void> _createAppSettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createTransferTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bank_accounts (
        accountNumber TEXT PRIMARY KEY,
        accountName TEXT NOT NULL,
        bankName TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS recent_recipients (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        accountNumber TEXT NOT NULL,
        accountName TEXT NOT NULL,
        bankName TEXT NOT NULL,
        lastTransferAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS wallet_accounts (
        walletId TEXT PRIMARY KEY,
        accountNumber TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS service_carriers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        shortName TEXT NOT NULL,
        icon TEXT NOT NULL,
        primaryColor TEXT NOT NULL,
        secondaryColor TEXT NOT NULL,
        accentColor TEXT NOT NULL,
        sortOrder INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS data_packages (
        id TEXT PRIMARY KEY,
        carrierId TEXT NOT NULL,
        name TEXT NOT NULL,
        detail TEXT NOT NULL,
        benefit TEXT NOT NULL,
        price REAL NOT NULL,
        sortOrder INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS demo_seed_state (
        userId TEXT PRIMARY KEY,
        seededAt TEXT NOT NULL
      )
    ''');
  }

  Future<void> initialize() async {
    if (_initialized) return;
    final db = await database;
    // Bảo đảm các bảng cốt lõi vẫn tồn tại sau khi khôi phục từ backup cũ.
    await _onCreate(db, databaseVersion);
    await _createTransferTables(db);
    await _createAppSettingsTable(db);
    await _seedDefaultCategoriesIfNeeded(db);
    await _seedBankAccountsIfNeeded(db);
    await _seedServiceDataIfNeeded(db);
    await _seedLocalDemoUserIfNeeded(db);
    await _loadAll(db);
    _initialized = true;
  }

  Future<void> reload() async {
    final db = await database;
    await _loadAll(db);
    _initialized = true;
  }


  Future<void> _seedLocalDemoUserIfNeeded(Database db) async {
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: ['nhom11@gmail.com'],
      limit: 1,
    );
    if (rows.isNotEmpty) return;

    final now = DateTime.now();
    await db.insert(
      'users',
      {
        'id': 'demo_local_nhom11',
        'fullName': 'Nhóm 11 Demo',
        'email': 'nhom11@gmail.com',
        'phone': '+84901234567',
        'avatarUrl': '',
        'isPremium': 0,
        'createdAt': now.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await db.insert(
      'passwords',
      {
        'userId': 'demo_local_nhom11',
        'password': '123456',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _seedDefaultCategoriesIfNeeded(Database db) async {
    final countResult = await db.rawQuery('SELECT COUNT(*) AS count FROM categories');
    final count = Sqflite.firstIntValue(countResult) ?? 0;
    if (count > 0) return;

    final defaults = <CategoryModel>[
      const CategoryModel(
        id: 'c001',
        name: 'Ăn uống',
        type: TransactionType.expense,
        icon: 'restaurant',
        color: '#FF6B6B',
      ),
      const CategoryModel(
        id: 'c002',
        name: 'Di chuyển',
        type: TransactionType.expense,
        icon: 'directions_bus',
        color: '#F6C445',
      ),
      const CategoryModel(
        id: 'c003',
        name: 'Mua sắm',
        type: TransactionType.expense,
        icon: 'shopping_bag',
        color: '#FF8A3D',
      ),
      const CategoryModel(
        id: 'c004',
        name: 'Hóa đơn',
        type: TransactionType.expense,
        icon: 'receipt_long',
        color: '#00A884',
      ),
      const CategoryModel(
        id: 'c005',
        name: 'Tiền lương',
        type: TransactionType.income,
        icon: 'payments',
        color: '#009966',
      ),
      const CategoryModel(
        id: 'c006',
        name: 'Thưởng',
        type: TransactionType.income,
        icon: 'card_giftcard',
        color: '#00AA88',
      ),
    ];

    final batch = db.batch();
    for (final category in defaults) {
      batch.insert('categories', _categoryToDb(category));
    }
    await batch.commit(noResult: true);
  }

  Future<void> _seedBankAccountsIfNeeded(Database db) async {
    final countResult = await db.rawQuery('SELECT COUNT(*) AS count FROM bank_accounts');
    final count = Sqflite.firstIntValue(countResult) ?? 0;
    if (count > 0) return;

    final accounts = <BankAccountRecord>[
      const BankAccountRecord(accountNumber: '0988123456', accountName: 'Nguyễn Minh Anh', bankName: 'MB Bank'),
      const BankAccountRecord(accountNumber: '190011112222', accountName: 'Nguyễn Minh Anh', bankName: 'MB Bank'),
      const BankAccountRecord(accountNumber: '1023456789', accountName: 'Trần Gia Hân', bankName: 'Vietcombank'),
      const BankAccountRecord(accountNumber: '888899990000', accountName: 'Lê Hoàng Phúc', bankName: 'Techcombank'),
      const BankAccountRecord(accountNumber: '123456789012', accountName: 'Phạm Thanh Trúc', bankName: 'BIDV'),
      const BankAccountRecord(accountNumber: '555566667777', accountName: 'Công ty Điện lực TP.HCM', bankName: 'Vietcombank'),
      const BankAccountRecord(accountNumber: '979797979797', accountName: 'Nguyễn Quốc Bảo', bankName: 'MB Bank'),
    ];

    final batch = db.batch();
    for (final account in accounts) {
      batch.insert('bank_accounts', account.toDb(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }


  Future<void> _seedServiceDataIfNeeded(Database db) async {
    await _createTransferTables(db);
    final carrierCountResult = await db.rawQuery('SELECT COUNT(*) AS count FROM service_carriers');
    final carrierCount = Sqflite.firstIntValue(carrierCountResult) ?? 0;
    if (carrierCount == 0) {
      final carriers = [
        {
          'id': 'carrier_viettel',
          'name': 'Viettel',
          'shortName': 'VT',
          'icon': 'network_cell',
          'primaryColor': '#0F9D74',
          'secondaryColor': '#E5F7F0',
          'accentColor': '',
          'sortOrder': 1,
        },
        {
          'id': 'carrier_mobifone',
          'name': 'MobiFone',
          'shortName': 'MB',
          'icon': 'wifi_tethering',
          'primaryColor': '#0F63B6',
          'secondaryColor': '#EAF3FF',
          'accentColor': '#EA4335',
          'sortOrder': 2,
        },
        {
          'id': 'carrier_vinaphone',
          'name': 'VinaPhone',
          'shortName': 'VN',
          'icon': 'signal_cellular_alt',
          'primaryColor': '#1E73BE',
          'secondaryColor': '#EAF4FF',
          'accentColor': '',
          'sortOrder': 3,
        },
      ];
      final batch = db.batch();
      for (final carrier in carriers) {
        batch.insert('service_carriers', carrier, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    }

    final packageCountResult = await db.rawQuery('SELECT COUNT(*) AS count FROM data_packages');
    final packageCount = Sqflite.firstIntValue(packageCountResult) ?? 0;
    if (packageCount == 0) {
      final packages = [
        {'id': 'pkg_vt_max20', 'carrierId': 'carrier_viettel', 'name': 'MAX20', 'detail': '3GB / 3 ngày', 'benefit': 'Xem video, lướt web', 'price': 20000.0, 'sortOrder': 1},
        {'id': 'pkg_vt_max50', 'carrierId': 'carrier_viettel', 'name': 'MAX50', 'detail': '8GB / 7 ngày', 'benefit': 'Tặng 50 phút nội mạng', 'price': 50000.0, 'sortOrder': 2},
        {'id': 'pkg_vt_max90', 'carrierId': 'carrier_viettel', 'name': 'MAX90', 'detail': '30GB / 30 ngày', 'benefit': 'Ưu đãi tốc độ cao', 'price': 90000.0, 'sortOrder': 3},
        {'id': 'pkg_mb_mf30', 'carrierId': 'carrier_mobifone', 'name': 'MF30', 'detail': '4GB / 5 ngày', 'benefit': 'Data tốc độ cao', 'price': 30000.0, 'sortOrder': 1},
        {'id': 'pkg_mb_mf70', 'carrierId': 'carrier_mobifone', 'name': 'MF70', 'detail': '15GB / 15 ngày', 'benefit': 'Tặng gọi nội mạng', 'price': 70000.0, 'sortOrder': 2},
        {'id': 'pkg_mb_mf120', 'carrierId': 'carrier_mobifone', 'name': 'MF120', 'detail': '45GB / 30 ngày', 'benefit': 'Miễn phí nhạc chờ', 'price': 120000.0, 'sortOrder': 3},
        {'id': 'pkg_vnp_25', 'carrierId': 'carrier_vinaphone', 'name': 'VNP25', 'detail': '3GB / 3 ngày', 'benefit': 'Phù hợp nạp nhanh', 'price': 25000.0, 'sortOrder': 1},
        {'id': 'pkg_vnp_60', 'carrierId': 'carrier_vinaphone', 'name': 'VNP60', 'detail': '12GB / 10 ngày', 'benefit': 'Tặng 30 phút gọi', 'price': 60000.0, 'sortOrder': 2},
        {'id': 'pkg_vnp_100', 'carrierId': 'carrier_vinaphone', 'name': 'VNP100', 'detail': '35GB / 30 ngày', 'benefit': 'Data tốc độ cao cả tháng', 'price': 100000.0, 'sortOrder': 3},
      ];
      final batch = db.batch();
      for (final package in packages) {
        batch.insert('data_packages', package, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    }
  }


  Future<String?> getAppSetting(String key) async {
    final db = await database;
    await _createAppSettingsTable(db);
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value']?.toString();
  }

  Future<void> setAppSetting(String key, String value) async {
    final db = await database;
    await _createAppSettingsTable(db);
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getServiceCarriers() async {
    final db = await database;
    await _createTransferTables(db);
    await _seedServiceDataIfNeeded(db);
    return db.query('service_carriers', orderBy: 'sortOrder ASC, name ASC');
  }

  Future<List<Map<String, dynamic>>> getDataPackages() async {
    final db = await database;
    await _createTransferTables(db);
    await _seedServiceDataIfNeeded(db);
    return db.query('data_packages', orderBy: 'carrierId ASC, sortOrder ASC, price ASC');
  }

  Future<String> getWalletAccountNumber(String walletId) async {
    final db = await database;
    await _createTransferTables(db);
    const defaultAccountNumber = '8888888888';
    final rows = await db.query(
      'wallet_accounts',
      where: 'walletId = ?',
      whereArgs: [walletId],
      limit: 1,
    );

    if (rows.isEmpty || (rows.first['accountNumber']?.toString() ?? '') != defaultAccountNumber) {
      await db.insert(
        'wallet_accounts',
        {'walletId': walletId, 'accountNumber': defaultAccountNumber},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    return defaultAccountNumber;
  }

  String _normalizeAccountNumber(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  Future<BankAccountRecord?> findBankAccountByNumber(String accountNumber) async {
    final db = await database;
    await _createTransferTables(db);
    final normalized = _normalizeAccountNumber(accountNumber);
    if (normalized.isEmpty) return null;
    final rows = await db.query(
      'bank_accounts',
      where: 'accountNumber = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BankAccountRecord.fromDb(Map<String, dynamic>.from(rows.first));
  }

  Future<List<String>> getBankNames() async {
    final db = await database;
    await _createTransferTables(db);
    final rows = await db.rawQuery('SELECT DISTINCT bankName FROM bank_accounts ORDER BY bankName ASC');
    return rows
        .map((row) => row['bankName']?.toString() ?? '')
        .where((name) => name.trim().isNotEmpty)
        .toList();
  }

  Future<List<RecentRecipientRecord>> getRecentRecipients(String userId) async {
    final db = await database;
    await _createTransferTables(db);
    final rows = await db.query(
      'recent_recipients',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'lastTransferAt DESC',
      limit: 8,
    );
    return rows.map((row) => RecentRecipientRecord.fromDb(Map<String, dynamic>.from(row))).toList();
  }

  Future<void> saveRecentRecipient({
    required String userId,
    required String accountNumber,
    required String accountName,
    required String bankName,
  }) async {
    final db = await database;
    await _createTransferTables(db);
    final normalized = _normalizeAccountNumber(accountNumber);
    if (userId.trim().isEmpty || normalized.isEmpty || accountName.trim().isEmpty || bankName.trim().isEmpty) return;

    await db.transaction((txn) async {
      await txn.delete(
        'recent_recipients',
        where: 'userId = ? AND accountNumber = ?',
        whereArgs: [userId, normalized],
      );
      await txn.insert(
        'recent_recipients',
        {
          'id': generateId('rr'),
          'userId': userId,
          'accountNumber': normalized,
          'accountName': accountName.trim(),
          'bankName': bankName.trim(),
          'lastTransferAt': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await txn.insert(
        'bank_accounts',
        {
          'accountNumber': normalized,
          'accountName': accountName.trim(),
          'bankName': bankName.trim(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<bool> _isDemoDataSeeded(String userId) async {
    final db = await database;
    await _createTransferTables(db);
    final rows = await db.query(
      'demo_seed_state',
      where: 'userId = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> _markDemoDataSeeded(String userId) async {
    final db = await database;
    await _createTransferTables(db);
    await db.insert(
      'demo_seed_state',
      {'userId': userId, 'seededAt': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _loadAll(Database db) async {
    users
      ..clear()
      ..addAll((await db.query('users')).map((row) => UserModel.fromJson(Map<String, dynamic>.from(row))));

    passwords
      ..clear()
      ..addEntries(
        (await db.query('passwords')).map(
          (row) => MapEntry(row['userId'].toString(), row['password'].toString()),
        ),
      );

    categories
      ..clear()
      ..addAll((await db.query('categories')).map((row) => CategoryModel.fromJson(Map<String, dynamic>.from(row))));

    wallets
      ..clear()
      ..addAll((await db.query('wallets')).map((row) => WalletModel.fromJson(Map<String, dynamic>.from(row))));

    transactions
      ..clear()
      ..addAll((await db.query('transactions')).map((row) => TransactionModel.fromJson(Map<String, dynamic>.from(row))));

    budgets
      ..clear()
      ..addAll((await db.query('budgets')).map((row) => BudgetModel.fromJson(Map<String, dynamic>.from(row))));

    goals
      ..clear()
      ..addAll((await db.query('goals')).map((row) => GoalModel.fromJson(Map<String, dynamic>.from(row))));
  }

  Future<void> save() async {
    if (!_initialized) {
      await initialize();
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('passwords');
      await txn.delete('users');
      await txn.delete('categories');
      await txn.delete('wallets');
      await txn.delete('transactions');
      await txn.delete('budgets');
      await txn.delete('goals');

      for (final user in users) {
        await txn.insert('users', _userToDb(user), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final entry in passwords.entries) {
        await txn.insert(
          'passwords',
          {'userId': entry.key, 'password': entry.value},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final category in categories) {
        await txn.insert('categories', _categoryToDb(category), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final wallet in wallets) {
        await txn.insert('wallets', _walletToDb(wallet), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final transaction in transactions) {
        await txn.insert('transactions', _transactionToDb(transaction), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final budget in budgets) {
        await txn.insert('budgets', _budgetToDb(budget), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final goal in goals) {
        await txn.insert('goals', _goalToDb(goal), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<List<Map<String, dynamic>>> getRecurringTransactions() async {
    final db = await database;
    return db.query('recurring_transactions', orderBy: 'nextDate ASC');
  }

  Future<void> saveRecurringTransactions(List<Map<String, dynamic>> items) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('recurring_transactions');
      for (final item in items) {
        await txn.insert(
          'recurring_transactions',
          {
            'id': item['id']?.toString() ?? generateId('r'),
            'title': item['title']?.toString() ?? '',
            'amount': (item['amount'] as num?)?.toDouble() ?? 0,
            'type': item['type']?.toString() ?? 'expense',
            'categoryId': item['categoryId']?.toString() ?? '',
            'walletId': item['walletId']?.toString() ?? '',
            'frequency': item['frequency']?.toString() ?? 'Hàng tháng',
            'nextDate': item['nextDate']?.toString() ?? DateTime.now().toIso8601String(),
            'isActive': item['isActive'] == false ? 0 : 1,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<Set<String>> getPaidBillIds() async {
    final db = await database;
    final rows = await db.query('paid_bills');
    return rows.map((row) => row['id'].toString()).toSet();
  }

  Future<void> savePaidBillIds(Set<String> ids) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('paid_bills');
      for (final id in ids) {
        await txn.insert(
          'paid_bills',
          {'id': id},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  String generateId(String prefix) {
    return '$prefix${DateTime.now().microsecondsSinceEpoch}';
  }

  Future<void> ensureStarterDataForUser(String userId) async {
    if (userId.trim().isEmpty) return;
    await initialize();

    final hasWallet = wallets.any((wallet) => wallet.userId == userId);
    if (!hasWallet) {
      wallets.add(
        WalletModel(
          id: generateId('w'),
          userId: userId,
          name: 'Ví chính',
          type: WalletType.cash,
          balance: 0,
          icon: 'account_balance_wallet',
          color: '#009966',
          createdAt: DateTime.now(),
        ),
      );
      await save();
    }
  }

  /// Tạo dữ liệu mẫu được lưu thật trong SQLite cho tài khoản demo.
  ///
  /// Dữ liệu này lấy theo file mẫu ban đầu của đồ án `app-tai-chinh(filebase)`:
  /// ví, giao dịch, ngân sách và mục tiêu đều được insert vào SQLite.
  /// Đây không phải fake data hard-code trên giao diện; người dùng vẫn có thể
  /// thêm, sửa, xóa và các thay đổi sẽ cập nhật trong SQLite.
  /// Chỉ áp dụng cho tài khoản demo `nhom11@gmail.com`.
  Future<void> ensureDemoDataForUser({
    required String userId,
    required String email,
  }) async {
    if (userId.trim().isEmpty) return;
    await initialize();

    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail != 'nhom11@gmail.com') {
      await ensureStarterDataForUser(userId);
      return;
    }

    if (await _isDemoDataSeeded(userId)) {
      return;
    }

    final hasExistingDemoData = transactions.any((item) => item.userId == userId) ||
        wallets.where((item) => item.userId == userId).length > 1 ||
        budgets.any((item) => item.userId == userId) ||
        goals.any((item) => item.userId == userId);

    // Nếu người dùng đã có dữ liệu trong SQLite thì không tạo lại dữ liệu mẫu,
    // tránh reset số dư/giao dịch sau khi chuyển khoản rồi chạy lại app.
    if (hasExistingDemoData) {
      await _markDemoDataSeeded(userId);
      return;
    }

    const sampleCategoryIds = ['c001', 'c002', 'c003', 'c004', 'c005', 'c006'];
    const sampleWalletIds = ['w001', 'w002', 'w003', 'w004'];
    const sampleTransactionIds = ['t001', 't002', 't003', 't004', 't005', 't006', 't007', 't008', 't009', 't010', 't011', 't012', 't013', 't014', 't015', 't016', 't017', 't018', 't019', 't020', 't021'];
    const sampleBudgetIds = ['b001', 'b002', 'b003'];
    const sampleGoalIds = ['g001', 'g002', 'g003'];

    categories.removeWhere((item) => sampleCategoryIds.contains(item.id));
    wallets.removeWhere((item) => item.userId == userId || sampleWalletIds.contains(item.id));
    transactions.removeWhere((item) => item.userId == userId || sampleTransactionIds.contains(item.id));
    budgets.removeWhere((item) => item.userId == userId || sampleBudgetIds.contains(item.id));
    goals.removeWhere((item) => item.userId == userId || sampleGoalIds.contains(item.id));

    categories.addAll([
      const CategoryModel(
        id: 'c001',
        name: 'Ăn uống',
        type: TransactionType.expense,
        icon: 'restaurant',
        color: '#FF6B6B',
      ),
      const CategoryModel(
        id: 'c002',
        name: 'Di chuyển',
        type: TransactionType.expense,
        icon: 'directions_bus',
        color: '#F6C445',
      ),
      const CategoryModel(
        id: 'c003',
        name: 'Mua sắm',
        type: TransactionType.expense,
        icon: 'shopping_bag',
        color: '#FF8A3D',
      ),
      const CategoryModel(
        id: 'c004',
        name: 'Hóa đơn',
        type: TransactionType.expense,
        icon: 'receipt_long',
        color: '#00A884',
      ),
      const CategoryModel(
        id: 'c005',
        name: 'Tiền lương',
        type: TransactionType.income,
        icon: 'payments',
        color: '#009966',
      ),
      const CategoryModel(
        id: 'c006',
        name: 'Thưởng',
        type: TransactionType.income,
        icon: 'card_giftcard',
        color: '#00AA88',
      ),
    ]);

    wallets.addAll([
      WalletModel(
        id: 'w001',
        userId: userId,
        name: 'Ví chính',
        type: WalletType.bank,
        balance: 112550000,
        icon: 'account_balance',
        color: '#009966',
        createdAt: DateTime(2026, 4, 1),
      ),
      WalletModel(
        id: 'w002',
        userId: userId,
        name: 'Tiết kiệm',
        type: WalletType.saving,
        balance: 44250000,
        icon: 'savings',
        color: '#00AA88',
        createdAt: DateTime(2026, 4, 2),
      ),
      WalletModel(
        id: 'w003',
        userId: userId,
        name: 'Tiền mặt',
        type: WalletType.cash,
        balance: 5200000,
        icon: 'payments',
        color: '#8BC9A7',
        createdAt: DateTime(2026, 4, 3),
      ),
      WalletModel(
        id: 'w004',
        userId: userId,
        name: 'Ví Momo',
        type: WalletType.eWallet,
        balance: 8000000,
        icon: 'account_balance_wallet',
        color: '#E6468F',
        createdAt: DateTime(2026, 4, 4),
      ),
    ]);

    transactions.addAll([
      TransactionModel(
        id: 't001',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c001',
        title: 'VinMart',
        type: TransactionType.expense,
        amount: 450000,
        date: DateTime(2026, 5, 20),
        note: 'Mua đồ ăn',
        createdAt: DateTime(2026, 5, 20),
      ),
      TransactionModel(
        id: 't002',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c005',
        title: 'Lương tháng 3',
        type: TransactionType.income,
        amount: 25000000,
        date: DateTime(2026, 5, 9),
        note: 'Lương công ty',
        createdAt: DateTime(2026, 5, 9),
      ),
      TransactionModel(
        id: 't003',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c001',
        title: 'Highlands',
        type: TransactionType.expense,
        amount: 120000,
        date: DateTime(2026, 5, 19),
        note: 'Cà phê',
        createdAt: DateTime(2026, 5, 19),
      ),
      TransactionModel(
        id: 't004',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c002',
        title: 'Grab tháng này',
        type: TransactionType.expense,
        amount: 3765000,
        date: DateTime(2026, 5, 18),
        note: 'Di chuyển trong tháng',
        createdAt: DateTime(2026, 5, 18),
      ),
      TransactionModel(
        id: 't005',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c003',
        title: 'Mua sắm Shopee',
        type: TransactionType.expense,
        amount: 3135000,
        date: DateTime(2026, 5, 16),
        note: 'Mua sắm cá nhân',
        createdAt: DateTime(2026, 5, 16),
      ),
      TransactionModel(
        id: 't006',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c001',
        title: 'Nhà hàng cuối tuần',
        type: TransactionType.expense,
        amount: 5080000,
        date: DateTime(2026, 5, 14),
        note: 'Ăn uống cuối tuần',
        createdAt: DateTime(2026, 5, 14),
      ),

      // Dữ liệu demo theo các tháng trước để biểu đồ thu - chi hiển thị đầy đủ.
      TransactionModel(
        id: 't007',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c005',
        title: 'Lương tháng 12',
        type: TransactionType.income,
        amount: 18000000,
        date: DateTime(2025, 12, 5),
        note: 'Thu nhập tháng 12',
        createdAt: DateTime(2025, 12, 5),
      ),
      TransactionModel(
        id: 't008',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c001',
        title: 'Ăn uống tháng 12',
        type: TransactionType.expense,
        amount: 2300000,
        date: DateTime(2025, 12, 10),
        note: 'Ăn uống trong tháng',
        createdAt: DateTime(2025, 12, 10),
      ),
      TransactionModel(
        id: 't009',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c003',
        title: 'Mua sắm tháng 12',
        type: TransactionType.expense,
        amount: 4200000,
        date: DateTime(2025, 12, 22),
        note: 'Mua sắm cuối năm',
        createdAt: DateTime(2025, 12, 22),
      ),
      TransactionModel(
        id: 't010',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c005',
        title: 'Lương tháng 1',
        type: TransactionType.income,
        amount: 20000000,
        date: DateTime(2026, 1, 5),
        note: 'Thu nhập tháng 1',
        createdAt: DateTime(2026, 1, 5),
      ),
      TransactionModel(
        id: 't011',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c001',
        title: 'Ăn uống tháng 1',
        type: TransactionType.expense,
        amount: 3100000,
        date: DateTime(2026, 1, 12),
        note: 'Ăn uống trong tháng',
        createdAt: DateTime(2026, 1, 12),
      ),
      TransactionModel(
        id: 't012',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c004',
        title: 'Hóa đơn tháng 1',
        type: TransactionType.expense,
        amount: 5100000,
        date: DateTime(2026, 1, 25),
        note: 'Điện, nước, internet',
        createdAt: DateTime(2026, 1, 25),
      ),
      TransactionModel(
        id: 't013',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c005',
        title: 'Lương tháng 2',
        type: TransactionType.income,
        amount: 22000000,
        date: DateTime(2026, 2, 5),
        note: 'Thu nhập tháng 2',
        createdAt: DateTime(2026, 2, 5),
      ),
      TransactionModel(
        id: 't014',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c006',
        title: 'Thưởng dự án tháng 2',
        type: TransactionType.income,
        amount: 2500000,
        date: DateTime(2026, 2, 15),
        note: 'Thưởng dự án',
        createdAt: DateTime(2026, 2, 15),
      ),
      TransactionModel(
        id: 't015',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c002',
        title: 'Di chuyển tháng 2',
        type: TransactionType.expense,
        amount: 3600000,
        date: DateTime(2026, 2, 18),
        note: 'Xăng xe và đặt xe',
        createdAt: DateTime(2026, 2, 18),
      ),
      TransactionModel(
        id: 't016',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c003',
        title: 'Mua sắm tháng 2',
        type: TransactionType.expense,
        amount: 5500000,
        date: DateTime(2026, 2, 24),
        note: 'Mua đồ cá nhân',
        createdAt: DateTime(2026, 2, 24),
      ),
      TransactionModel(
        id: 't017',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c005',
        title: 'Lương tháng 3',
        type: TransactionType.income,
        amount: 24000000,
        date: DateTime(2026, 3, 5),
        note: 'Thu nhập tháng 3',
        createdAt: DateTime(2026, 3, 5),
      ),
      TransactionModel(
        id: 't018',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c001',
        title: 'Ăn uống tháng 3',
        type: TransactionType.expense,
        amount: 4600000,
        date: DateTime(2026, 3, 13),
        note: 'Ăn uống trong tháng',
        createdAt: DateTime(2026, 3, 13),
      ),
      TransactionModel(
        id: 't019',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c004',
        title: 'Hóa đơn tháng 3',
        type: TransactionType.expense,
        amount: 5700000,
        date: DateTime(2026, 3, 26),
        note: 'Điện, nước, internet',
        createdAt: DateTime(2026, 3, 26),
      ),
      TransactionModel(
        id: 't020',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c005',
        title: 'Lương tháng 4',
        type: TransactionType.income,
        amount: 23000000,
        date: DateTime(2026, 4, 5),
        note: 'Thu nhập tháng 4',
        createdAt: DateTime(2026, 4, 5),
      ),
      TransactionModel(
        id: 't021',
        userId: userId,
        walletId: 'w001',
        categoryId: 'c002',
        title: 'Chi phí tháng 4',
        type: TransactionType.expense,
        amount: 11000000,
        date: DateTime(2026, 4, 22),
        note: 'Di chuyển, ăn uống và hóa đơn tháng 4',
        createdAt: DateTime(2026, 4, 22),
      ),
    ]);

    budgets.addAll([
      BudgetModel(
        id: 'b001',
        userId: userId,
        categoryId: 'c001',
        limitAmount: 6000000,
        spentAmount: 5650000,
        month: 5,
        year: 2026,
        createdAt: DateTime(2026, 5, 1),
      ),
      BudgetModel(
        id: 'b002',
        userId: userId,
        categoryId: 'c002',
        limitAmount: 2000000,
        spentAmount: 900000,
        month: 5,
        year: 2026,
        createdAt: DateTime(2026, 5, 1),
      ),
      BudgetModel(
        id: 'b003',
        userId: userId,
        categoryId: 'c003',
        limitAmount: 5000000,
        spentAmount: 3350000,
        month: 5,
        year: 2026,
        createdAt: DateTime(2026, 5, 1),
      ),
    ]);

    goals.addAll([
      GoalModel(
        id: 'g001',
        userId: userId,
        name: 'Mua xe VinFast VF3',
        targetAmount: 200000000,
        currentAmount: 110000000,
        deadline: DateTime(2027, 12, 20),
        icon: 'directions_car',
        color: '#009966',
        createdAt: DateTime(2026, 4, 1),
      ),
      GoalModel(
        id: 'g002',
        userId: userId,
        name: 'Du lịch Nhật',
        targetAmount: 50000000,
        currentAmount: 20000000,
        deadline: DateTime(2026, 7, 15),
        icon: 'flight',
        color: '#00AA88',
        createdAt: DateTime(2026, 4, 1),
      ),
      GoalModel(
        id: 'g003',
        userId: userId,
        name: 'MacBook Pro M3',
        targetAmount: 45000000,
        currentAmount: 14000000,
        deadline: DateTime(2026, 10, 10),
        icon: 'laptop_mac',
        color: '#006644',
        createdAt: DateTime(2026, 4, 1),
      ),
    ]);

    wallets.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    transactions.sort((a, b) => b.date.compareTo(a.date));
    budgets.sort((a, b) => a.categoryId.compareTo(b.categoryId));
    goals.sort((a, b) => a.deadline.compareTo(b.deadline));

    await save();
    await _markDemoDataSeeded(userId);
    await reload();
  }

  Map<String, dynamic> _userToDb(UserModel user) => {
        'id': user.id,
        'fullName': user.fullName,
        'email': user.email,
        'phone': user.phone,
        'avatarUrl': user.avatarUrl,
        'isPremium': user.isPremium ? 1 : 0,
        'createdAt': user.createdAt.toIso8601String(),
      };

  Map<String, dynamic> _categoryToDb(CategoryModel category) => {
        'id': category.id,
        'name': category.name,
        'type': transactionTypeToString(category.type),
        'icon': category.icon,
        'color': category.color,
      };

  Map<String, dynamic> _walletToDb(WalletModel wallet) => {
        'id': wallet.id,
        'userId': wallet.userId,
        'name': wallet.name,
        'type': walletTypeToString(wallet.type),
        'balance': wallet.balance,
        'icon': wallet.icon,
        'color': wallet.color,
        'createdAt': wallet.createdAt.toIso8601String(),
      };

  Map<String, dynamic> _transactionToDb(TransactionModel transaction) => {
        'id': transaction.id,
        'userId': transaction.userId,
        'walletId': transaction.walletId,
        'categoryId': transaction.categoryId,
        'title': transaction.title,
        'type': transactionTypeToString(transaction.type),
        'amount': transaction.amount,
        'date': transaction.date.toIso8601String(),
        'note': transaction.note,
        'createdAt': transaction.createdAt.toIso8601String(),
      };

  Map<String, dynamic> _budgetToDb(BudgetModel budget) => {
        'id': budget.id,
        'userId': budget.userId,
        'categoryId': budget.categoryId,
        'limitAmount': budget.limitAmount,
        'spentAmount': budget.spentAmount,
        'month': budget.month,
        'year': budget.year,
        'createdAt': budget.createdAt.toIso8601String(),
      };

  Map<String, dynamic> _goalToDb(GoalModel goal) => {
        'id': goal.id,
        'userId': goal.userId,
        'name': goal.name,
        'targetAmount': goal.targetAmount,
        'currentAmount': goal.currentAmount,
        'deadline': goal.deadline.toIso8601String(),
        'icon': goal.icon,
        'color': goal.color,
        'createdAt': goal.createdAt.toIso8601String(),
      };
}
