import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/monesa_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/liquid_glass.dart';
import '../auth/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final auth = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hidden = ref.watch(hideBalanceProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 1024;

    return ListView(
      padding: EdgeInsets.fromLTRB(isWide ? 8 : 18, 16, isWide ? 8 : 18, 110),
      children: [
        Text('Profil Akun', style: MoneSaTheme.displayNum(context, size: 22)),
        const SizedBox(height: 14),
        LiquidGlassCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: c.emerald,
                child: Text('YM', style: TextStyle(color: c.accentPrimaryFg, fontWeight: FontWeight.w800, fontSize: 16)),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(auth.username ?? 'YoubelMonesa', style: MoneSaTheme.displayNum(context, size: 17)),
                  Text('Akuntan Keuangan Pribadi', style: TextStyle(fontSize: 12.5, color: c.emerald, fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LiquidGlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dark Mode (Liquid Glass)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                value: isDark,
                activeThumbColor: c.emerald,
                onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
              ),
              Divider(color: c.glassBorder, height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sembunyikan Saldo', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                value: hidden,
                activeThumbColor: c.emerald,
                onChanged: (_) => ref.read(hideBalanceProvider.notifier).toggle(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.tonalIcon(
          onPressed: () => ref.read(authProvider.notifier).logout(),
          icon: Icon(Icons.logout_rounded, color: c.rose),
          label: Text('Keluar (Logout)', style: TextStyle(color: c.rose, fontWeight: FontWeight.w700)),
          style: FilledButton.styleFrom(
            backgroundColor: c.roseSoft,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          ),
        ),
      ],
    );
  }
}
