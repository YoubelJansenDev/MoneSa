import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/monesa_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/liquid_glass.dart';
import '../dashboard/finance_provider.dart';

class EstimationScreen extends ConsumerWidget {
  const EstimationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final hidden = ref.watch(hideBalanceProvider);
    final projAsync = ref.watch(projectionProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 1024;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(projectionProvider);
        await ref.read(projectionProvider.future);
      },
      child: ListView(
        padding: EdgeInsets.fromLTRB(isWide ? 8 : 18, 16, isWide ? 8 : 18, 110),
        children: [
          Text('Estimasi Tabungan', style: MoneSaTheme.displayNum(context, size: 22)),
          const SizedBox(height: 14),
          projAsync.when(
            loading: () => const Column(
              children: [
                LiquidSkeleton(height: 185, borderRadius: 24),
                SizedBox(height: 14),
                LiquidSkeleton(height: 180, borderRadius: 24),
              ],
            ),
            error: (err, _) => LiquidGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(friendlyApiError(err), style: TextStyle(color: c.rose, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () => ref.invalidate(projectionProvider),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
            data: (proj) {
              final maxSpend = proj.dailySpending.fold<int>(
                1,
                (prev, el) => math.max(prev, el.amount),
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LiquidGlassCard(
                    accent: true,
                    borderRadius: 26,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '✨ Estimasi Jika Konsisten',
                                style: MoneSaTheme.displayNum(context, size: 17, weight: FontWeight.w800),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: c.emeraldSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '+${CurrencyFormatter.format(proj.weekly.weeklyRemaining, hidden: hidden)} / mgg',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.emerald),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Dihitung otomatis di server dari sisa uang jajan mingguan kamu saat ini.',
                          style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _ProjectionTile(
                                title: 'Konsisten 2 Minggu',
                                gain: '+${CurrencyFormatter.format(proj.projected2WeeksGain, hidden: hidden)}',
                                total: 'Total: ${CurrencyFormatter.format(proj.projected2WeeksTotal, hidden: hidden)}',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ProjectionTile(
                                title: 'Konsisten 1 Bulan',
                                gain: '+${CurrencyFormatter.format(proj.projected1MonthGain, hidden: hidden)}',
                                total: 'Total: ${CurrencyFormatter.format(proj.projected1MonthTotal, hidden: hidden)}',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  LiquidGlassCard(
                    borderRadius: 24,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Pengeluaran Minggu Ini', style: TextStyle(fontSize: 12.5, color: c.textSecondary)),
                                const SizedBox(height: 3),
                                Text(
                                  CurrencyFormatter.format(proj.weekly.weeklySpent, hidden: hidden),
                                  style: MoneSaTheme.displayNum(context, size: 22),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: c.emeraldSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${proj.weekly.percentLeft}% tersisa',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.emerald),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 120,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: proj.dailySpending.map((d) {
                              final h = d.amount == 0 ? 10.0 : math.max(16.0, (d.amount / maxSpend) * 90.0);
                              final isPeak = d.amount > 0 && d.amount == maxSpend;
                              return Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      width: 22,
                                      height: h,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(999),
                                        gradient: isPeak
                                            ? LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [c.emerald, c.sky],
                                              )
                                            : null,
                                        color: isPeak ? null : c.barInactive,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(d.label, style: TextStyle(fontSize: 11, color: c.textMuted, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProjectionTile extends StatelessWidget {
  const _ProjectionTile({
    required this.title,
    required this.gain,
    required this.total,
  });

  final String title;
  final String gain;
  final String total;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.glassElevatedStart, c.glassElevatedEnd],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 11.5, color: c.textSecondary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text(gain, style: MoneSaTheme.displayNum(context, size: 17, color: c.emerald)),
          const SizedBox(height: 4),
          Text(total, style: TextStyle(fontSize: 11, color: c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
