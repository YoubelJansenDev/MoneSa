import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/monesa_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/liquid_glass.dart';
import '../transactions/expense_modal.dart';
import '../transactions/income_modal.dart';
import 'finance_provider.dart';
import 'models.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final hidden = ref.watch(hideBalanceProvider);
    final dashAsync = ref.watch(dashboardProvider);
    final catsAsync = ref.watch(categoriesProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 1024;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(dashboardProvider);
        await ref.read(dashboardProvider.future);
      },
      child: ListView(
        padding: EdgeInsets.fromLTRB(isWide ? 8 : 18, 12, isWide ? 8 : 18, 110),
        children: [
          dashAsync.when(
            loading: () => const _HomeSkeleton(),
            error: (err, _) => LiquidGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Gagal memuat data', style: TextStyle(fontWeight: FontWeight.w700, color: c.rose)),
                  const SizedBox(height: 6),
                  Text(friendlyApiError(err), style: TextStyle(fontSize: 13, color: c.textSecondary)),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => ref.invalidate(dashboardProvider),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
            data: (dash) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Greeting header
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Selamat Pagi,', style: TextStyle(fontSize: 13, color: c.textSecondary)),
                        Text('${dash.displayName} 👋', style: MoneSaTheme.displayNum(context, size: isWide ? 28 : 24)),
                      ],
                    ),
                    const Spacer(),
                    IconButton.filledTonal(
                      onPressed: () => ref.read(hideBalanceProvider.notifier).toggle(),
                      icon: Icon(hidden ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 20),
                      tooltip: 'Hide / Show Saldo',
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: c.emerald,
                      child: Text('YM', style: TextStyle(color: c.accentPrimaryFg, fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Total Saldo Hero Card (pure user-input balance!)
                LiquidGlassCard(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(22),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Saldo (4 Kantong)', style: TextStyle(fontSize: 13, color: c.textSecondary)),
                            const SizedBox(height: 6),
                            Text(
                              CurrencyFormatter.format(dash.totalBalance, hidden: hidden),
                              style: MoneSaTheme.displayNum(context, size: isWide ? 36 : 29),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                              decoration: BoxDecoration(
                                color: c.emeraldSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                dash.totalBalance == 0
                                    ? 'Tekan (+) untuk input duit masuk'
                                    : (dash.weekly.percentLeft >= 50
                                        ? '↑ On Track • Hemat Minggu Ini'
                                        : '⚠ Perhatikan Sisa Jajan'),
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.emerald),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: isWide ? 140 : 90,
                        height: 58,
                        child: CustomPaint(painter: _SparklinePainter(color: c.emerald)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Uang Jajan Mingguan + Tombol Catat Pengeluaran
                LiquidGlassCard(
                  accent: true,
                  borderRadius: 24,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Uang Jajan Mingguan', style: TextStyle(fontSize: 12.5, color: c.textSecondary, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 3),
                                Text(
                                  CurrencyFormatter.format(dash.weekly.weeklyRemaining, hidden: hidden),
                                  style: MoneSaTheme.displayNum(context, size: isWide ? 27 : 23),
                                ),
                              ],
                            ),
                          ),
                          FilledButton(
                            onPressed: () {
                              final cats = catsAsync.valueOrNull ?? const <CategoryModel>[];
                              showExpenseModal(
                                context,
                                wallets: dash.wallets,
                                categories: cats,
                                currentWeeklyRemaining: dash.weekly.weeklyRemaining,
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: c.accentPrimary,
                              foregroundColor: c.accentPrimaryFg,
                              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                            child: const Text('Catat Pengeluaran', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          minHeight: 9,
                          value: dash.weekly.weeklyIncome == 0 ? 0 : (dash.weekly.percentLeft / 100).clamp(0.0, 1.0),
                          backgroundColor: c.barInactive,
                          valueColor: AlwaysStoppedAnimation(
                            dash.weekly.percentLeft < 20 ? c.rose : c.emerald,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Terpakai: ${CurrencyFormatter.format(dash.weekly.weeklySpent, hidden: hidden)}',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.rose),
                          ),
                          Text(
                            'Masuk: ${CurrencyFormatter.format(dash.weekly.weeklyIncome, hidden: hidden)}',
                            style: TextStyle(fontSize: 11.5, color: c.textSecondary, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 4 Kantong Utama
                Row(
                  children: [
                    Text('Kantong Utama', style: MoneSaTheme.displayNum(context, size: 16, weight: FontWeight.w700)),
                    const Spacer(),
                    TextButton(
                      onPressed: () => showIncomeModal(context, dash.wallets),
                      child: Text('+ Duit Masuk', style: TextStyle(color: c.emerald, fontWeight: FontWeight.w700, fontSize: 12.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: dash.wallets.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 4 : 2,
                    crossAxisSpacing: 11,
                    mainAxisSpacing: 11,
                    childAspectRatio: isWide ? 1.55 : 1.38,
                  ),
                  itemBuilder: (context, idx) {
                    final w = dash.wallets[idx];
                    final ratio = dash.totalBalance > 0 ? (w.balance / dash.totalBalance).clamp(0.0, 1.0) : 0.0;
                    final barColor = _parseHex(w.accentHex, fallback: c.emerald);
                    return LiquidGlassCard(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              BrandLogoBadge(brandKey: w.brandKey, size: 35),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(w.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    Text(w.purpose, style: TextStyle(fontSize: 11, color: c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                CurrencyFormatter.format(w.balance, hidden: hidden),
                                style: MoneSaTheme.displayNum(context, size: 15.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  minHeight: 4,
                                  value: ratio,
                                  backgroundColor: c.barInactive,
                                  valueColor: AlwaysStoppedAnimation(barColor),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _parseHex(String hex, {required Color fallback}) {
    final cleaned = hex.replaceAll('#', '');
    if (cleaned.length != 6) return fallback;
    final val = int.tryParse('FF$cleaned', radix: 16);
    return val == null ? fallback : Color(val);
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LiquidSkeleton(height: 36, width: 180),
        const SizedBox(height: 18),
        const LiquidSkeleton(height: 130, borderRadius: 28),
        const SizedBox(height: 14),
        const LiquidSkeleton(height: 118, borderRadius: 24),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 11,
          mainAxisSpacing: 11,
          childAspectRatio: 1.38,
          children: const [
            LiquidSkeleton(borderRadius: 22),
            LiquidSkeleton(borderRadius: 22),
            LiquidSkeleton(borderRadius: 22),
            LiquidSkeleton(borderRadius: 22),
          ],
        ),
      ],
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.85)
      ..cubicTo(size.width * 0.2, size.height * 0.72, size.width * 0.3, size.height * 0.55, size.width * 0.45, size.height * 0.58)
      ..cubicTo(size.width * 0.62, size.height * 0.62, size.width * 0.72, size.height * 0.30, size.width * 0.88, size.height * 0.22)
      ..lineTo(size.width, size.height * 0.14);

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.30), color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, strokePaint);
    canvas.drawCircle(Offset(size.width, size.height * 0.14), 3.8, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => oldDelegate.color != color;
}
