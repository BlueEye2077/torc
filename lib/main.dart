import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/di/dependency_injection.dart';
import 'package:torc/core/helpers/shared_preference_helper.dart';
import 'package:torc/core/routing/app_router.dart';
import 'package:torc/torc_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
}
