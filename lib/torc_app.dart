import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/routing/app_router.dart';
import 'package:torc/core/routing/routes.dart';
import 'package:torc/core/theming/colors_manager.dart';

class TorcApp extends StatelessWidget {
  final AppRouter appRouter;
  final bool hasSeenOnboarding;

  const TorcApp({
    super.key,
    required this.appRouter,
    this.hasSeenOnboarding = false,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(402, 874),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) {
        return MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: ColorsManager.backgroundPrimary,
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
