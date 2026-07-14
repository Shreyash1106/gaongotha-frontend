import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_storage/get_storage.dart';
import '../core/annotations/verified.dart';
import '../utils/constants/app_colors.dart';
import '../utils/dependency_locator.dart';
import '../utils/misc/logger_service.dart';
import '../utils/navigation/route_manager.dart';
import '../utils/service/app_state_service.dart';
import '../utils/themes/v4_app_theme.dart';
import 'environment_config.dart';
import 'package:get/get.dart';

const Verified appLoaderVerified = Verified(
  responsibility: Developer.jalindarJagtap,
  veriefiedBy: Developer.jalindarJagtap,
  impediments: '',
  comments: 'Verified .env setup and GetStorage initialization sequence.',
  changeLogs: [
    ChangeLog(
      madeBy: Developer.jalindarJagtap,
      reason: 'Integrated dotenv environment loader',
      description: 'Added multi-environment (dev, qa, prod) app loader.',
    ),
    ChangeLog(
      madeBy: Developer.jalindarJagtap,
      reason: 'Integrated dotenv environment loader',
      description:
          'Added multi-environment support: dev, qa, prod, preprod, demo, and uat in the app loader.',
    ),
  ],
);


class AppLoader {
  void loadApp(String path) async {
    WidgetsFlutterBinding.ensureInitialized();
    await dotEnv.load(fileName: path);
    await GetStorage.init();
    await _preInit();
    runApp(const MyApp());
  }
}

Future<void> _preInit() async {
  initDependencyLocator();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: AppColors.hintTextColor),
  );
  Get.put(AppStateService(), permanent: true);
  await getIt.allReady();
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppRouter appRouter;

  @override
  void initState() {
    final appStateService = Get.find<AppStateService>();
    appRouter = AppRouter(appStateService);

    WidgetsBinding.instance.addPostFrameCallback((_) {});

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      LoggerService.log(EnvironmentConfiguration.baseUrlApi);
      LoggerService.log(EnvironmentConfiguration.deploymentMode);
    });
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
        systemStatusBarContrastEnforced: false,
      ),

      child: GetBuilder<AppStateService>(
        builder: (controller) {
          return MaterialApp.router(
            locale: controller.locale,
            supportedLocales: const [Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            debugShowCheckedModeBanner: false,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.0)),
              child: child!,
            ),
            theme: V4AppTheme.lightTheme,
            darkTheme: V4AppTheme.lightTheme,
            themeMode: ThemeMode.system,
            routerDelegate: appRouter.router.routerDelegate,
            routeInformationParser: appRouter.router.routeInformationParser,
            routeInformationProvider: appRouter.router.routeInformationProvider,
          );
        },
      ),
    );
  }
}
