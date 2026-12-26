import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/monesa_theme.dart';
import 'core/theme/theme_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MoneSaApp()));
}

class MoneSaApp extends ConsumerWidget {
  const MoneSaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'MoneSa — Money Saving',
      debugShowCheckedModeBanner: false,
      theme: MoneSaTheme.build(Brightness.light),
      darkTheme: MoneSaTheme.build(Brightness.dark),
      themeMode: mode,
      routerConfig: router,
    );
  }
}
