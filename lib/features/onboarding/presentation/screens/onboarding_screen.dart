import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/navigation_extensions.dart';
import '../../../../core/helpers/shared_preference_helper.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../widgets/animated_slider_dots.dart';
import '../widgets/camera_permission_content.dart';
import '../widgets/how_it_works_section.dart';
import '../widgets/linear_gradient_box.dart';
import '../widgets/onboarding_background.dart';
import '../widgets/onboarding_branding_header.dart';
import '../widgets/onboarding_screen_content.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _totalPages = 3;

  late final PageController _pageController;
  late final ValueNotifier<int> _currentIndexNotifier;
  bool _isCompleting = false;

  static final List<Color> _verticalColors = [
    ColorsManager.backgroundPrimary.withValues(alpha: 0.5),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.52),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.72),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.92),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.97),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.97),
  ];

  static final List<Color> _horizontalColors = [
    ColorsManager.backgroundPrimary.withValues(alpha: 0.82),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.5),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.0),
  ];

  static final List<Color> _secondPageColors = [
    ColorsManager.backgroundPrimary.withValues(alpha: 0.91),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.88),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.93),
  ];

  static final List<Color> _thirdPageColors = [
    ColorsManager.backgroundPrimary.withValues(alpha: 0.95),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.93),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.68),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.88),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _currentIndexNotifier = ValueNotifier<int>(0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _currentIndexNotifier.dispose();
    super.dispose();
  }

  Future<void> _onNextPage() async {
    if (_currentIndexNotifier.value == _totalPages - 1) {
      if (_isCompleting) return;
      _isCompleting = true;
      try {
        await SharedPreferenceHelper.saveSeenOnBoarding();
      } catch (_) {
        // Proceed to Home even if local persistence fails.
      }
      if (!mounted) return;
      context.pushNamedAndRemoveUntil(
        Routes.homeScreen,
        predicate: (route) => false,
      );
    } else {
      if (!_pageController.hasClients) return;
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  Widget _buildOnboardingPageView() {
    return PageView(
      controller: _pageController,
      onPageChanged: (index) => _currentIndexNotifier.value = index,
      children: [
        _buildFirstOnboardingScreenContent(),
        _buildSecondOnboardingScreenContent(),
        _buildThirdOnboardingScreenContent(),
      ],
    );
  }

  Widget _buildAnimatedSliderDotsValueListenableBuilder() {
    return ValueListenableBuilder<int>(
      valueListenable: _currentIndexNotifier,
      builder: (context, currentIndex, _) {
        return AnimatedSliderDots(
          currentIndex: currentIndex,
          totalDots: _totalPages,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Controls the icons in the upper bar like battery
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            _buildOnboardingPageView(),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 16.h,
                      left: 32.w,
                      right: 32.w,
                    ),
                    child: _buildAnimatedSliderDotsValueListenableBuilder(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFirstOnboardingScreenContent() {
    return OnboardingScreenContent(
      buttonTitle: AppStrings.getStarted,
      footerTopWidget: Text(
        AppStrings.appVersionLabel,
        style: TextStyles.font10GreyJetBrainsMonoRegular,
      ),
      onboardingBackground: OnboardingBackground(
        background: AppAssets.firstOnboardingImage,
        gradientList: [
          LinearGradientBox(
            colors: _verticalColors,
            stops: const [0.0, 0.18, 0.38, 0.54, 0.68, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          LinearGradientBox(
            colors: _horizontalColors,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ],
      ),
      onPressed: _onNextPage,
      child: const Align(
        alignment: Alignment.centerLeft,
        child: OnboardingBrandingHeader(),
      ),
    );
  }

  Widget _buildSecondOnboardingScreenContent() {
    return OnboardingScreenContent(
      onPressed: _onNextPage,
      buttonTitle: AppStrings.continueText,
      onboardingBackground: OnboardingBackground(
        background: AppAssets.secondOnboardingImage,
        imageOpacity: 0.2,
        gradientList: [
          LinearGradientBox(
            colors: _secondPageColors,
            stops: const [0.0, 0.5, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ],
      ),
      child: const HowItWorksSection(),
    );
  }

  Widget _buildThirdOnboardingScreenContent() {
    return OnboardingScreenContent(
      onPressed: _onNextPage,
      buttonTitle: AppStrings.allowAndBegin,
      showFooterDivider: true,
      onboardingBackground: OnboardingBackground(
        background: AppAssets.thirdOnboardingImage,
        imageOpacity: 0.4,
        gradientList: [
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.75,
                  colors: _thirdPageColors,
                  stops: const [0.0, 0.28, 0.65, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
      child: const Center(child: CameraPermissionContent()),
    );
  }
}
