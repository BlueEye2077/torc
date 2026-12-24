import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/home/presentation/cubit/scan_cubit.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/library/presentation/cubit/library_cubit.dart';
import '../../features/library/presentation/screens/library_scan_detail_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/system/presentation/cubit/system_cubit.dart';
import '../../features/system/presentation/screens/supported_parts_screen.dart';
import '../constants/app_strings.dart';
import '../di/dependency_injection.dart';
import 'routes.dart';

class AppRouter {
  const AppRouter();

  Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.onBoardingScreen:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case Routes.homeScreen:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<ScanCubit>()),
              BlocProvider(
                create: (_) => getIt<LibraryCubit>()..loadScanHistory(),
              ),
              BlocProvider(
                create: (_) => getIt<SystemCubit>()..loadSystemInfo(),
              ),
            ],
            child: const HomeScreen(),
          ),
        );
      case Routes.libraryScanDetailScreen:
        if (settings.arguments case final LibraryScanDetailArgs args) {
          return LibraryScanDetailScreen.route(
            result: args.result,
            heroTag: args.heroTag,
            settings: settings,
          );
        }
        return null;
      case Routes.supportedPartsScreen:
        if (settings.arguments case final SupportedPartsArgs args) {
          return MaterialPageRoute(
            builder: (_) => SupportedPartsScreen(parts: args.parts),
            settings: settings,
          );
        }
        return null;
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
