import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/theming/text_styles.dart';
import 'package:torc/features/home/presentation/cubit/scan_cubit.dart';
import 'package:torc/features/home/presentation/cubit/scan_state.dart';
import 'package:torc/features/home/presentation/widgets/home_bottom_nav_bar.dart';
import 'package:torc/features/home/presentation/widgets/scan_analyzing_view.dart';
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
    context.read<ScanCubit>().pickPartImage(ImageSource.camera);
  }

  void _onChooseFromLibraryPressed() {
    context.read<ScanCubit>().pickPartImage(ImageSource.gallery);
  }

  void _onCancelAnalysisPressed() {
    context.read<ScanCubit>().reset();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: BlocListener<ScanCubit, ScanState>(
          listener: (context, state) {
            switch (state) {
              case ScanSuccess(:final result):
                final percentage = (result.confidence * 100).toStringAsFixed(1);
                // todo: implement the result screen
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${result.displayName} ($percentage%) · ${result.system}',
                    ),
                  ),
                );
              // todo: show the error message in a beautiful dialog
              case ScanError(:final message):
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(message)));
              case ScanIdle() || ScanPicking() || ScanAnalyzing():
                break;
            }
          },
          child: ValueListenableBuilder<int>(
            valueListenable: _currentTabNotifier,
            builder: (context, currentIndex, _) {
              return IndexedStack(
                index: currentIndex,
                children: [
                  TickerMode(
                    enabled: currentIndex == 0,
                    child: BlocBuilder<ScanCubit, ScanState>(
                      builder: (context, state) {
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: switch (state) {
                            ScanAnalyzing(:final imagePath) =>
                              ScanAnalyzingView(
                                key: ValueKey(imagePath),
                                imagePath: imagePath,
                                onCancelPressed: _onCancelAnalysisPressed,
                              ),
                            // Allows you to pass a key to the widget if it's stored in a variable (you can assign it directly in initState)
                            _ => KeyedSubtree(
                              key: const ValueKey('scan_tab'),
                              child: _scanTab,
                            ),
                          },
                        );
                      },
                    ),
                  ),
                  const _TabPlaceholder(label: AppStrings.navLibrary),
                  const _TabPlaceholder(label: AppStrings.navSystem),
                ],
              );
            },
          ),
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
