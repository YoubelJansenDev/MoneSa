import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/monesa_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/liquid_glass.dart';
import '../dashboard/finance_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final hidden = ref.watch(hideBalanceProvider);
    final txAsync = ref.watch(transactionsProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 1024;

    return RefreshIndicator(
      onRefresh: () => ref.read(transactionsProvider.notifier).refreshAll(),
      child: ListView(
        padding: EdgeInsets.fromLTRB(isWide ? 8 : 18, 16, isWide ? 8 : 18, 110),
        children: [
          Text('Riwayat Transaksi', style: MoneSaTheme.displayNum(context, size: 22)),
          const SizedBox(height: 14),
          txAsync.when(
            loading: () => const Column(
              children: [
                LiquidSkeleton(height: 68, borderRadius: 20),
                SizedBox(height: 10),
                LiquidSkeleton(height: 68, borderRadius: 20),
                SizedBox(height: 10),
                LiquidSkeleton(height: 68, borderRadius: 20),
              ],
            ),
            error: (err, _) => LiquidGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(friendlyApiError(err), style: TextStyle(color: c.rose, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () => ref.read(transactionsProvider.notifier).refreshAll(),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
            data: (state) {
              if (state.items.isEmpty) {
                return LiquidGlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
                  child: Center(
                    child: Text(
                      'Belum ada transaksi.\nTekan tombol (+) untuk input duit masuk pertamamu!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textSecondary, fontSize: 13.5, height: 1.5),
                    ),
                  ),
                );
              }

              return LiquidGlassCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.items.length,
                      separatorBuilder: (_, __) => Divider(color: c.glassBorder, height: 18),
                      itemBuilder: (context, idx) {
                        final tx = state.items[idx];
                        final dateStr = DateFormat('d MMM, HH:mm').format(tx.transactionDate.toLocal());
                        return Row(
                          children: [
                            BrandLogoBadge(brandKey: tx.walletBrandKey, size: 40),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tx.title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${tx.categoryName.isEmpty ? (tx.isIncome ? "Duit Masuk" : "Pengeluaran") : tx.categoryName} • ${tx.walletName}',
                                    style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  CurrencyFormatter.formatSigned(tx.amount, isIncome: tx.isIncome, hidden: hidden),
                                  style: MoneSaTheme.displayNum(
                                    context,
                                    size: 13.5,
                                    weight: FontWeight.w700,
                                    color: tx.isIncome ? c.emerald : c.textPrimary,
                                  ),
                                ),
                                Text(dateStr, style: TextStyle(fontSize: 10.5, color: c.textMuted)),
                              ],
                            ),
                            IconButton(
                              tooltip: 'Hapus',
                              icon: Icon(Icons.delete_outline_rounded, size: 18, color: c.textMuted),
                              onPressed: () async {
                                final err = await ref.read(financeActionsProvider).deleteTransaction(tx.id);
                                if (err != null && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                                }
                              },
                            ),
                          ],
                        );
                      },
                    ),
                    if (state.hasMore) ...[
                      const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed: state.loadingMore ? null : () => ref.read(transactionsProvider.notifier).loadMore(),
                        child: Text(state.loadingMore ? 'Memuat...' : 'Muat Lebih Banyak'),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
