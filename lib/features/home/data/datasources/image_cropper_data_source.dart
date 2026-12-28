import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_navigator_key.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';

class ImageCropperDataSource {
  final ImageCropper _imageCropper;

  const ImageCropperDataSource(this._imageCropper);

  Future<String?> cropImage(String imagePath) async {
    final BuildContext? context = torcNavigatorKey.currentContext;
    if (context == null || !context.mounted) return null;

    final Size viewport = MediaQuery.sizeOf(context);
    final int cropWidth = (viewport.width - 32).clamp(240.0, 356.0).toInt();
    final int cropHeight = (viewport.height * 0.56).clamp(240.0, 440.0).toInt();

    final CroppedFile? croppedFile = await _imageCropper.cropImage(
      sourcePath: imagePath,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: AppStrings.cropPartTitle,
          toolbarColor: ColorsManager.backgroundPrimary,
          toolbarWidgetColor: ColorsManager.textPrimary,
          backgroundColor: ColorsManager.backgroundPrimary,
          activeControlsWidgetColor: ColorsManager.accentAmber,
          cropFrameColor: ColorsManager.accentAmber,
          cropGridColor: ColorsManager.surfaceAlt,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: false,
          freeStyleCropEnabled: true,
          statusBarLight: false,
          navBarLight: false,
        ),
        IOSUiSettings(title: AppStrings.cropPartTitle),
        WebUiSettings(
          context: context,
          presentStyle: WebPresentStyle.page,
          viewMode: WebViewMode.mode_1,
          dragMode: WebDragMode.move,
          background: false,
          guides: true,
          center: true,
          highlight: false,
          size: CropperSize(width: cropWidth, height: cropHeight),
          minContainerWidth: cropWidth,
          minContainerHeight: cropHeight,
          customRouteBuilder: (cropper, initCropper, crop, rotate, scale) {
            return MaterialPageRoute<String>(
              builder: (_) => _TorcWebCropperPage(
                cropper: cropper,
                initCropper: initCropper,
                crop: crop,
                rotate: rotate,
                cropperWidth: cropWidth.toDouble(),
                cropperHeight: cropHeight.toDouble(),
              ),
            );
          },
        ),
      ],
    );
    return croppedFile?.path;
  }
}

class _TorcWebCropperPage extends StatefulWidget {
  final Widget cropper;
  final void Function() initCropper;
  final Future<String?> Function() crop;
  final void Function(RotationAngle) rotate;
  final double cropperWidth;
  final double cropperHeight;

  const _TorcWebCropperPage({
    required this.cropper,
    required this.initCropper,
    required this.crop,
    required this.rotate,
    required this.cropperWidth,
    required this.cropperHeight,
  });

  @override
  State<_TorcWebCropperPage> createState() => _TorcWebCropperPageState();
}

class _TorcWebCropperPageState extends State<_TorcWebCropperPage> {
  bool _processing = false;
  bool _isReady = false;
  String? _errorMessage;
  Timer? _readyTimer;

  @override
  void initState() {
    super.initState();
    widget.initCropper();
    // image_cropper_for_web creates the Cropper.js instance after a 200ms delay.
    _readyTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() => _isReady = true);
      }
    });
  }

  @override
  void dispose() {
    _readyTimer?.cancel();
    super.dispose();
  }

  Future<void> _onConfirmPressed() async {
    if (_processing || !_isReady) return;
    setState(() {
      _processing = true;
      _errorMessage = null;
    });
    try {
      final String? result = await widget.crop();
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _processing = false;
        _errorMessage = AppStrings.errorImageDecodeFailed;
      });
    }
  }

  void _onRotatePressed(RotationAngle angle) {
    if (!_isReady || _processing) return;
    try {
      widget.rotate(angle);
    } catch (_) {
      // Ignore if Cropper.js has not finished initializing yet.
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_processing,
      child: Scaffold(
        backgroundColor: ColorsManager.backgroundPrimary,
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double width = widget.cropperWidth
                        .clamp(0.0, constraints.maxWidth)
                        .toDouble();
                    final double height = widget.cropperHeight
                        .clamp(0.0, constraints.maxHeight)
                        .toDouble();
                    return Center(
                      child: Container(
                        width: width,
                        height: height,
                        decoration: BoxDecoration(
                          color: ColorsManager.surface,
                          border: Border.all(color: ColorsManager.surfaceAlt),
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: widget.cropper,
                      ),
                    );
                  },
                ),
              ),
              if (_errorMessage != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 0),
                  child: Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyles.font10GreyJetBrainsMonoTracking22
                        .copyWith(color: ColorsManager.errorRed),
                  ),
                ),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 56.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: const BoxDecoration(
        color: ColorsManager.backgroundPrimary,
        border: Border(
          bottom: BorderSide(color: ColorsManager.surfaceAlt, width: 1),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _processing ? null : () => Navigator.of(context).pop(),
            tooltip: AppStrings.cancel,
            icon: Icon(
              Icons.close,
              size: 20.w,
              color: ColorsManager.textPrimary,
            ),
          ),
          Expanded(
            child: Text(
              AppStrings.cropPartTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyles.font10LightWhiteJetBrainsMonoTracking22,
            ),
          ),
          if (_processing)
            SizedBox(
              width: 64.w,
              child: Center(
                child: SizedBox(
                  width: 18.w,
                  height: 18.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: ColorsManager.accentAmber,
                  ),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _isReady ? _onConfirmPressed : null,
              style: TextButton.styleFrom(
                foregroundColor: ColorsManager.accentAmber,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
              ),
              child: Text(
                AppStrings.cropApply,
                style: TextStyles.font10LightWhiteJetBrainsMonoTracking22
                    .copyWith(
                      color: _isReady
                          ? ColorsManager.accentAmber
                          : ColorsManager.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: const BoxDecoration(
        color: ColorsManager.backgroundPrimary,
        border: Border(
          top: BorderSide(color: ColorsManager.surfaceAlt, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Flexible(
            child: _RotateButton(
              icon: Icons.rotate_left,
              label: AppStrings.cropRotateLeft,
              enabled: _isReady && !_processing,
              onPressed: () =>
                  _onRotatePressed(RotationAngle.counterClockwise90),
            ),
          ),
          Flexible(
            child: _RotateButton(
              icon: Icons.rotate_right,
              label: AppStrings.cropRotateRight,
              enabled: _isReady && !_processing,
              onPressed: () => _onRotatePressed(RotationAngle.clockwise90),
            ),
          ),
        ],
      ),
    );
  }
}

class _RotateButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  const _RotateButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = enabled
        ? ColorsManager.textPrimary
        : ColorsManager.textSecondary.withValues(alpha: 0.4);
    return InkWell(
      onTap: enabled ? onPressed : null,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18.w, color: color),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.font10GreyJetBrainsMonoTracking22.copyWith(
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
