import 'package:fin_tracker/app_router.dart';
import 'package:fin_tracker/ccomponents/my_gradient.dart';
import 'package:fin_tracker/enter_cubit/enter_auth_cubit.dart';
import 'package:fin_tracker/models/model_transaction.dart';
import 'package:fin_tracker/river_states/currency_provider.dart';
import 'package:fin_tracker/river_states/localsum_provider.dart';
import 'package:fin_tracker/security/lifecycle_observer.dart';
import 'package:fin_tracker/services/privacy_service.dart';
import 'package:fin_tracker/services/theme_service.dart';
import 'package:fin_tracker/session/app_session_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final darkTheme = await SettingsService.loadDarkTheme();
  final screenshots = await SettingsService.loadScreenshotProtection();
  ThemeService.setTheme(darkTheme);
  await PrivacyService.setScreenshotProtection(screenshots);

  try {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(ModelTransactionAdapter().typeId)) {
      Hive.registerAdapter(ModelTransactionAdapter());
    }
    await Hive.openBox<Model_Trancaction>('transactions');
    await Hive.openBox<Model_Trancaction>('history');

    final appSessionCubit = AppSessionCubit();
    final enterAuthCubit = EnterAuthCubit();
    final lifecycleObserver = LifecycleObserver(session: appSessionCubit)
      ..start();
    final routerConfig = AppRouter(appSessionCubit).router;

    runApp(
      MainApp(
        router: routerConfig,
        appSessionCubit: appSessionCubit,
        enterAuthCubit: enterAuthCubit,
        lifecycleObserver: lifecycleObserver,
      ),
    );
  } catch (e) {
    runApp(
      MaterialApp(
        home: Scaffold(body: Center(child: Text('Error loading app: $e'))),
      ),
    );
  }
}

class MainApp extends StatelessWidget {
  final GoRouter router;
  final AppSessionCubit appSessionCubit;
  final EnterAuthCubit enterAuthCubit;
  final LifecycleObserver lifecycleObserver;

  const MainApp({
    super.key,
    required this.router,
    required this.appSessionCubit,
    required this.enterAuthCubit,
    required this.lifecycleObserver,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: enterAuthCubit),
        BlocProvider.value(value: appSessionCubit),
      ],
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocalSumProvider()),
          ChangeNotifierProvider(create: (_) => CurrencyProvider()),
          Provider.value(value: lifecycleObserver),
        ],
        child: ValueListenableBuilder<ThemeMode>(
          valueListenable: ThemeService.themeNotifier,
          builder: (context, mode, _) {
            return MaterialApp.router(
              themeMode: mode,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: appAccentColor,
                  brightness: Brightness.light,
                  surface: appSurfaceColor,
                ),
                useMaterial3: true,
                scaffoldBackgroundColor: appBackgroundColor,
                cardColor: appSurfaceColor,
                appBarTheme: const AppBarTheme(
                  foregroundColor: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                ),
                inputDecorationTheme: InputDecorationTheme(
                  filled: true,
                  fillColor: appSurfaceColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: Color(0xFFE7D8C2)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: Color(0xFFE7D8C2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: appAccentColor, width: 2),
                  ),
                ),
                filledButtonTheme: FilledButtonThemeData(
                  style: FilledButton.styleFrom(
                    backgroundColor: appAccentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                chipTheme: ChipThemeData(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  side: BorderSide.none,
                  backgroundColor: appSurfaceMutedColor,
                  selectedColor: appAccentSoftColor,
                  labelStyle: const TextStyle(color: appTextColor),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                ),
              ),
              darkTheme: ThemeData.dark(useMaterial3: true),
              debugShowCheckedModeBanner: false,
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
