import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/dependency_injection.dart';
import 'core/helpers/shared_preference_helper.dart';
import 'core/routing/app_navigator_key.dart';
import 'core/routing/app_router.dart';
import 'core/web/torc_web_bridge.dart';
import 'torc_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  setupGetIt();
  await SharedPreferenceHelper.prefsInit();
  final bool hasSeenOnboarding = SharedPreferenceHelper.getSeenOnBoarding();

  TorcWebBridge.registerBackHandler(() {
    final NavigatorState? navigator = torcNavigatorKey.currentState;
    if (navigator == null) return false;
    navigator.maybePop();
    return true;
  });

  WidgetsBinding.instance.addPostFrameCallback((_) {
    TorcWebBridge.removeSplashFromWeb();
  });

  runApp(
    TorcApp(
      appRouter: const AppRouter(),
      hasSeenOnboarding: hasSeenOnboarding,
      navigatorKey: torcNavigatorKey,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        scrollbars: false,
        dragDevices: {.touch, .mouse, .trackpad},
      ),
    ),
  );
}
