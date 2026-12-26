import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../dashboard/models.dart';

final dashboardProvider = FutureProvider<DashboardModel>((ref) async {
  final dio = ref.watch(dioProvider);
  final resp = await dio.get<Map<String, dynamic>>('/api/v1/dashboard');
  return DashboardModel.fromJson(resp.data ?? const {});
});

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final dio = ref.watch(dioProvider);
  final resp = await dio.get<Map<String, dynamic>>('/api/v1/categories');
  final items = (resp.data?['items'] as List<dynamic>?) ?? const [];
  return items.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
});

final projectionProvider = FutureProvider<ProjectionModel>((ref) async {
  final dio = ref.watch(dioProvider);
  final resp = await dio.get<Map<String, dynamic>>('/api/v1/analytics/projection');
  return ProjectionModel.fromJson(resp.data ?? const {});
});

class TransactionsState {
  const TransactionsState({
    this.items = const [],
    this.hasMore = false,
    this.offset = 0,
    this.loadingMore = false,
  });

  final List<TransactionModel> items;
  final bool hasMore;
  final int offset;
  final bool loadingMore;
}

class TransactionsNotifier extends AsyncNotifier<TransactionsState> {
  static const int _pageSize = 20;

  @override
  Future<TransactionsState> build() => _fetch(offset: 0);

  Future<TransactionsState> _fetch({required int offset}) async {
    final dio = ref.read(dioProvider);
    final resp = await dio.get<Map<String, dynamic>>(
      '/api/v1/transactions',
      queryParameters: {'limit': _pageSize, 'offset': offset},
    );
    final data = resp.data ?? const {};
    final rawItems = (data['items'] as List<dynamic>?) ?? const [];
    final items = rawItems.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>)).toList();
    return TransactionsState(
      items: items,
      hasMore: data['has_more'] as bool? ?? false,
      offset: offset + items.length,
    );
  }

  Future<void> refreshAll() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(offset: 0));
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;

    state = AsyncData(TransactionsState(
      items: current.items,
      hasMore: current.hasMore,
      offset: current.offset,
      loadingMore: true,
    ));

    try {
      final next = await _fetch(offset: current.offset);
      state = AsyncData(TransactionsState(
        items: [...current.items, ...next.items],
        hasMore: next.hasMore,
        offset: next.offset,
      ));
    } catch (_) {
      state = AsyncData(TransactionsState(
        items: current.items,
        hasMore: current.hasMore,
        offset: current.offset,
      ));
    }
  }
}

final transactionsProvider = AsyncNotifierProvider<TransactionsNotifier, TransactionsState>(
  TransactionsNotifier.new,
);

class FinanceActions {
  const FinanceActions(this._ref);
  final Ref _ref;

  Future<String?> recordIncome({
    required String walletId,
    required int amount,
    required String title,
    required bool isWeeklyAllowance,
  }) async {
    try {
      final dio = _ref.read(dioProvider);
      await dio.post<void>(
        '/api/v1/transactions/income',
        data: {
          'wallet_id': walletId,
          'amount': amount,
          'title': title,
          'is_weekly_allowance': isWeeklyAllowance,
        },
      );
      _invalidateAll();
      return null;
    } catch (e) {
      return friendlyApiError(e);
    }
  }

  Future<String?> recordExpense({
    required String walletId,
    String? categoryId,
    required int amount,
    required String title,
    required bool countsTowardWeeklyBudget,
  }) async {
    try {
      final dio = _ref.read(dioProvider);
      await dio.post<void>(
        '/api/v1/transactions/expense',
        data: {
          'wallet_id': walletId,
          if (categoryId != null) 'category_id': categoryId,
          'amount': amount,
          'title': title,
          'counts_toward_weekly_budget': countsTowardWeeklyBudget,
        },
      );
      _invalidateAll();
      return null;
    } catch (e) {
      return friendlyApiError(e);
    }
  }

  Future<String?> deleteTransaction(String id) async {
    try {
      await _ref.read(dioProvider).delete<void>('/api/v1/transactions/$id');
      _invalidateAll();
      return null;
    } catch (e) {
      return friendlyApiError(e);
    }
  }

  void _invalidateAll() {
    _ref.invalidate(dashboardProvider);
    _ref.invalidate(projectionProvider);
    _ref.invalidate(transactionsProvider);
  }
}

final financeActionsProvider = Provider<FinanceActions>(FinanceActions.new);
