import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/theming/text_styles.dart';
import 'package:torc/features/home/presentation/widgets/home_bottom_nav_bar.dart';
import 'package:torc/features/home/presentation/widgets/scan_tab_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ValueNotifier<int> _currentTabNotifier;
  late final Widget _scanTab;

  @override
  void initState() {
    super.initState();
    _currentTabNotifier = ValueNotifier<int>(0);
    _scanTab = ScanTabView(
      onCapturePressed: _onCapturePressed,
      onChooseFromLibraryPressed: _onChooseFromLibraryPressed,
    );
  }

  @override
  void dispose() {
    _currentTabNotifier.dispose();
    super.dispose();
  }

  void _onCapturePressed() {
    // TODO: Wire to ScanCubit / ImagePicker camera capture & TFLite classification.
  }

  void _onChooseFromLibraryPressed() {
    // TODO: Wire to ScanCubit / ImagePicker gallery selection & TFLite classification.
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: ValueListenableBuilder<int>(
          valueListenable: _currentTabNotifier,
          builder: (context, currentIndex, _) {
            return IndexedStack(
              index: currentIndex,
              children: [
                TickerMode(enabled: currentIndex == 0, child: _scanTab),
                const _TabPlaceholder(label: AppStrings.navLibrary),
                const _TabPlaceholder(label: AppStrings.navSystem),
              ],
            );
          },
        ),
        bottomNavigationBar: ValueListenableBuilder<int>(
          valueListenable: _currentTabNotifier,
          builder: (context, currentIndex, _) {
            return HomeBottomNavBar(
              currentIndex: currentIndex,
              onTabSelected: (index) => _currentTabNotifier.value = index,
            );
          },
        ),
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
