import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/dependency_injection.dart';
import 'core/helpers/shared_preference_helper.dart';
import 'core/routing/app_router.dart';
import 'torc_app.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  try {
    await ScreenUtil.ensureScreenSize();
    setupGetIt();
    await SharedPreferenceHelper.prefsInit();
    final hasSeenOnboarding = SharedPreferenceHelper.getSeenOnBoarding();
    runApp(
      TorcApp(
        appRouter: const AppRouter(),
        hasSeenOnboarding: hasSeenOnboarding,
      ),
    );
  } finally {
    FlutterNativeSplash.remove();
  }
}
