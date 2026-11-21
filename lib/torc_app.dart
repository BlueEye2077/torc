import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'core/routing/app_router.dart';
import 'core/theming/colors_manager.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';

class TorcApp extends StatelessWidget {
  final AppRouter appRouter;
  const TorcApp({super.key, required this.appRouter});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(402, 874),
      minTextAdapt: true,
      splitScreenMode: true,
      child: const OnboardingScreen(),
      builder: (context, child) {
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
          home: child,
          debugShowCheckedModeBanner: false,
          onGenerateRoute: appRouter.generateRoute,
        );
      },
    );
  }
}
