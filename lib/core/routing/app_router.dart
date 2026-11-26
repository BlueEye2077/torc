import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/di/dependency_injection.dart';
import 'package:torc/core/routing/routes.dart';
import 'package:torc/features/home/presentation/cubit/scan_cubit.dart';
import 'package:torc/features/home/presentation/screens/home_screen.dart';
import 'package:torc/features/onboarding/presentation/screens/onboarding_screen.dart';

class AppRouter {
  const AppRouter();

  Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.onBoardingScreen:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case Routes.homeScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => getIt<ScanCubit>(),
            child: const HomeScreen(),
          ),
        );
      default:
        return null;
    }
  }

  Route<dynamic> unknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) =>
          const Scaffold(body: Center(child: Text(AppStrings.unknownRoute))),
    );
  }
}
