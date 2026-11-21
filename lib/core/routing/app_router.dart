import 'package:material_ui/material_ui.dart';

import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../constants/app_strings.dart';
import 'routes.dart';

class AppRouter {
  const AppRouter();

  Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.onBoardingScreen:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text(AppStrings.unknownRoute)),
          ),
        );
    }
  }
}
