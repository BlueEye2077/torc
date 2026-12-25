import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../library/presentation/cubit/library_cubit.dart';
import '../../../library/presentation/widgets/library_tab.dart';
import '../../../system/presentation/widgets/system_tab.dart';
import '../cubit/scan_cubit.dart';
import '../widgets/camera_scan_tab.dart';
import '../widgets/home_bottom_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ValueNotifier<int> _currentTabNotifier;

  @override
  void initState() {
    super.initState();
    _currentTabNotifier = ValueNotifier<int>(0);
  }

  @override
  void dispose() {
    _currentTabNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ValueListenableBuilder<int>(
        valueListenable: _currentTabNotifier,
        builder: (context, currentIndex, _) {
          return Scaffold(
            body: IndexedStack(
              index: currentIndex,
              children: [
                TickerMode(
                  enabled: currentIndex == 0,
                  child: CameraScanTab(isActive: currentIndex == 0),
                ),
                TickerMode(
                  enabled: currentIndex == 1,
                  child: LibraryTab(
                    isActive: currentIndex == 1,
                    onScanPartPressed: () => _currentTabNotifier.value = 0,
                  ),
                ),
                TickerMode(
                  enabled: currentIndex == 2,
                  child: SystemTab(
                    isActive: currentIndex == 2,
                    onClearLibrary: () async {
                      final String? error = await context
                          .read<LibraryCubit>()
                          .clearAllScans();
                      if (error == null && context.mounted) {
                        context.read<ScanCubit>().clearSavedCandidates();
                      }
                      return error;
                    },
                  ),
                ),
              ],
            ),
            bottomNavigationBar: HomeBottomNavBar(
              currentIndex: currentIndex,
              onTabSelected: (index) => _currentTabNotifier.value = index,
            ),
          );
        },
      ),
    );
  }
}
