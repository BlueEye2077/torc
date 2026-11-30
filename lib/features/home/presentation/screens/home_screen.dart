import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/theming/text_styles.dart';
import 'package:torc/features/home/presentation/widgets/camera_scan_tab.dart';
import 'package:torc/features/home/presentation/widgets/home_bottom_nav_bar.dart';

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
                const _TabPlaceholder(label: AppStrings.navLibrary),
                const _TabPlaceholder(label: AppStrings.navSystem),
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

// TODO: Remove once the actual tabs are implemented.
class _TabPlaceholder extends StatelessWidget {
  final String label;

  const _TabPlaceholder({required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(label, style: TextStyles.font11GreyJetBrainsMonoNav),
    );
  }
}
