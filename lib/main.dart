import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/screens/splash_screen.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MusicofinaApp());
}

class MusicofinaApp extends StatelessWidget {
  const MusicofinaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LibraryProvider>(
          create: (_) => LibraryProvider(),
        ),
        ChangeNotifierProvider<PlayerProvider>(
          create: (_) => PlayerProvider(),
        ),
      ],
      child: Selector2<PlayerProvider, LibraryProvider, Color>(
        selector: (_, player, lib) =>
            lib.dynamicColors ? player.palette.vibrant : AppColors.primary,
        builder: (context, accent, _) {
          return MaterialApp(
            title: 'Musicofina',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.dark(dynamicAccent: accent),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
