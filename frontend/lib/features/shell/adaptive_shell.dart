import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/monesa_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/liquid_glass.dart';
import '../dashboard/finance_provider.dart';
import '../dashboard/models.dart';
import '../transactions/income_modal.dart';

class AdaptiveShell extends ConsumerWidget {
  const AdaptiveShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  void _openIncome(BuildContext context, WidgetRef ref) {
    final wallets = ref.read(dashboardProvider).valueOrNull?.wallets ?? const <WalletModel>[];
    if (wallets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tunggu data kantong selesai dimuat.')),
      );
      return;
    }
    showIncomeModal(context, wallets);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final isWide = MediaQuery.sizeOf(context).width >= 1024;
    final idx = navigationShell.currentIndex;

    if (isWide) {
      return Scaffold(
        body: LiquidBackdrop(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  SizedBox(
                    width: 244,
                    child: LiquidGlassCard(
                      borderRadius: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const BrandLogoBadge(brandKey: 'monesa', size: 38),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('MoneSa', style: MoneSaTheme.displayNum(context, size: 17)),
                                  Text('Money Saving', style: TextStyle(fontSize: 11, color: c.textSecondary)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 26),
                          _SideNavItem(label: 'Home', icon: Icons.home_rounded, active: idx == 0, onTap: () => navigationShell.goBranch(0)),
                          _SideNavItem(label: 'Riwayat', icon: Icons.receipt_long_rounded, active: idx == 1, onTap: () => navigationShell.goBranch(1)),
                          _SideNavItem(label: 'Estimasi', icon: Icons.auto_graph_rounded, active: idx == 2, onTap: () => navigationShell.goBranch(2)),
                          _SideNavItem(label: 'Profil', icon: Icons.person_rounded, active: idx == 3, onTap: () => navigationShell.goBranch(3)),
                          const Spacer(),
                          FilledButton.icon(
                            onPressed: () => _openIncome(context, ref),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Input Duit Masuk', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                            style: FilledButton.styleFrom(
                              backgroundColor: c.accentPrimary,
                              foregroundColor: c.accentPrimaryFg,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
                            icon: Icon(
                              Theme.of(context).brightness == Brightness.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                              size: 16,
                            ),
                            label: Text(
                              Theme.of(context).brightness == Brightness.dark ? 'Light Mode' : 'Dark Mode',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(child: navigationShell),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Mobile (< 1024px): Floating Liquid Glass Capsule Bottom Dock
    return Scaffold(
      body: LiquidBackdrop(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Positioned.fill(child: navigationShell),
              Positioned(
                left: 16,
                right: 16,
                bottom: 18,
                child: SafeArea(
                  top: false,
                  child: LiquidGlassCard(
                    borderRadius: 999,
                    blur: 26,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _BottomItem(label: 'Home', active: idx == 0, onTap: () => navigationShell.goBranch(0)),
                        _BottomItem(label: 'Riwayat', active: idx == 1, onTap: () => navigationShell.goBranch(1)),
                        GestureDetector(
                          onTap: () => _openIncome(context, ref),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: c.accentPrimary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.add_rounded, color: c.accentPrimaryFg, size: 28),
                          ),
                        ),
                        _BottomItem(label: 'Estimasi', active: idx == 2, onTap: () => navigationShell.goBranch(2)),
                        _BottomItem(label: 'Profil', active: idx == 3, onTap: () => navigationShell.goBranch(3)),
                      ],
                    ),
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

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({required this.label, required this.icon, required this.active, required this.onTap});
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: active ? c.accentPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: active ? c.accentPrimaryFg : c.textSecondary),
              const SizedBox(width: 11),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: active ? c.accentPrimaryFg : c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? c.textPrimary : c.textMuted,
          ),
        ),
      ),
    );
  }
}
