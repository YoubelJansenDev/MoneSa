class WalletModel {
  const WalletModel({
    required this.id,
    required this.name,
    required this.purpose,
    required this.brandKey,
    required this.accentHex,
    required this.balance,
    required this.isSavingPocket,
  });

  final String id;
  final String name;
  final String purpose;
  final String brandKey;
  final String accentHex;
  final int balance;
  final bool isSavingPocket;

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'] as String,
      name: json['name'] as String,
      purpose: json['purpose'] as String,
      brandKey: json['brand_key'] as String? ?? 'cash',
      accentHex: json['accent_hex'] as String? ?? '#34D399',
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      isSavingPocket: json['is_saving_pocket'] as bool? ?? false,
    );
  }
}

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.kind,
    required this.iconKey,
  });

  final String id;
  final String name;
  final String kind;
  final String iconKey;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      kind: json['kind'] as String,
      iconKey: json['icon_key'] as String? ?? 'wallet',
    );
  }
}

class WeeklySummaryModel {
  const WeeklySummaryModel({
    required this.weeklyIncome,
    required this.weeklySpent,
    required this.weeklyRemaining,
    required this.percentLeft,
  });

  final int weeklyIncome;
  final int weeklySpent;
  final int weeklyRemaining;
  final int percentLeft;

  factory WeeklySummaryModel.fromJson(Map<String, dynamic> json) {
    return WeeklySummaryModel(
      weeklyIncome: (json['weekly_income'] as num?)?.toInt() ?? 0,
      weeklySpent: (json['weekly_spent'] as num?)?.toInt() ?? 0,
      weeklyRemaining: (json['weekly_remaining'] as num?)?.toInt() ?? 0,
      percentLeft: (json['percent_left'] as num?)?.toInt() ?? 0,
    );
  }
}

class DashboardModel {
  const DashboardModel({
    required this.displayName,
    required this.username,
    required this.totalBalance,
    required this.wallets,
    required this.weekly,
  });

  final String displayName;
  final String username;
  final int totalBalance;
  final List<WalletModel> wallets;
  final WeeklySummaryModel weekly;

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map<String, dynamic>?) ?? const {};
    final rawWallets = (json['wallets'] as List<dynamic>?) ?? const [];
    return DashboardModel(
      displayName: user['display_name'] as String? ?? 'Youbel',
      username: user['username'] as String? ?? 'YoubelMonesa',
      totalBalance: (json['total_balance'] as num?)?.toInt() ?? 0,
      wallets: rawWallets.map((e) => WalletModel.fromJson(e as Map<String, dynamic>)).toList(),
      weekly: WeeklySummaryModel.fromJson(
        (json['weekly'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.walletId,
    required this.walletName,
    required this.walletBrandKey,
    required this.categoryName,
    required this.txType,
    required this.amount,
    required this.title,
    required this.isWeeklyAllowance,
    required this.transactionDate,
  });

  final String id;
  final String walletId;
  final String walletName;
  final String walletBrandKey;
  final String categoryName;
  final String txType;
  final int amount;
  final String title;
  final bool isWeeklyAllowance;
  final DateTime transactionDate;

  bool get isIncome => txType == 'income' || txType == 'allocation';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      walletId: json['wallet_id'] as String,
      walletName: json['wallet_name'] as String? ?? '',
      walletBrandKey: json['wallet_brand_key'] as String? ?? 'cash',
      categoryName: json['category_name'] as String? ?? '',
      txType: json['tx_type'] as String? ?? 'expense',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      isWeeklyAllowance: json['is_weekly_allowance'] as bool? ?? false,
      transactionDate: DateTime.tryParse(json['transaction_date'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class DailySpendingModel {
  const DailySpendingModel({required this.label, required this.amount});
  final String label;
  final int amount;

  factory DailySpendingModel.fromJson(Map<String, dynamic> json) {
    return DailySpendingModel(
      label: json['label'] as String? ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
    );
  }
}

class ProjectionModel {
  const ProjectionModel({
    required this.totalBalance,
    required this.weekly,
    required this.projected2WeeksGain,
    required this.projected2WeeksTotal,
    required this.projected1MonthGain,
    required this.projected1MonthTotal,
    required this.dailySpending,
  });

  final int totalBalance;
  final WeeklySummaryModel weekly;
  final int projected2WeeksGain;
  final int projected2WeeksTotal;
  final int projected1MonthGain;
  final int projected1MonthTotal;
  final List<DailySpendingModel> dailySpending;

  factory ProjectionModel.fromJson(Map<String, dynamic> json) {
    final rawDaily = (json['daily_spending'] as List<dynamic>?) ?? const [];
    return ProjectionModel(
      totalBalance: (json['total_balance'] as num?)?.toInt() ?? 0,
      weekly: WeeklySummaryModel.fromJson(
        (json['weekly'] as Map<String, dynamic>?) ?? const {},
      ),
      projected2WeeksGain: (json['projected_2_weeks_gain'] as num?)?.toInt() ?? 0,
      projected2WeeksTotal: (json['projected_2_weeks_total'] as num?)?.toInt() ?? 0,
      projected1MonthGain: (json['projected_1_month_gain'] as num?)?.toInt() ?? 0,
      projected1MonthTotal: (json['projected_1_month_total'] as num?)?.toInt() ?? 0,
      dailySpending: rawDaily.map((e) => DailySpendingModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}
