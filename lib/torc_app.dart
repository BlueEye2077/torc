import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'core/routing/app_router.dart';
import 'core/routing/routes.dart';
import 'core/theming/colors_manager.dart';

class TorcApp extends StatelessWidget {
  final AppRouter appRouter;
  final bool hasSeenOnboarding;
  final ScrollBehavior? scrollBehavior;
  final GlobalKey<NavigatorState>? navigatorKey;

  const TorcApp({
    super.key,
    required this.appRouter,
    this.hasSeenOnboarding = false,
    this.scrollBehavior,
    this.navigatorKey,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(402, 874),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          scrollBehavior: scrollBehavior,
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: ColorsManager.backgroundPrimary,
            canvasColor: ColorsManager.backgroundPrimary,
            dialogTheme: const DialogThemeData(
              backgroundColor: ColorsManager.surface,
            ),
            scrollbarTheme: const ScrollbarThemeData(
              thumbVisibility: WidgetStatePropertyAll(false),
              trackVisibility: WidgetStatePropertyAll(false),
              thickness: WidgetStatePropertyAll(0),
            ),
            pageTransitionsTheme: PageTransitionsTheme(
              builders: {
                for (final platform in TargetPlatform.values)
                  platform: const ZoomPageTransitionsBuilder(),
              },
            ),
            colorScheme: const ColorScheme.dark(
              primary: ColorsManager.accentAmber,
              surface: ColorsManager.surface,
              onSurface: ColorsManager.textPrimary,
            ),
          ),
          debugShowCheckedModeBanner: false,
          initialRoute: hasSeenOnboarding
              ? Routes.homeScreen
              : Routes.onBoardingScreen,
          onGenerateRoute: appRouter.generateRoute,
          onUnknownRoute: appRouter.unknownRoute,
        );
      },
    );
  }
}
