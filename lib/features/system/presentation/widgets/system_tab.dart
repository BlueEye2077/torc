import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/navigation_extensions.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/widgets/torc_confirm_dialog.dart';
import '../../../../core/widgets/torc_error_dialog.dart';
import '../../domain/entities/catalog_part_entity.dart';
import '../../domain/entities/system_info_entity.dart';
import '../cubit/system_cubit.dart';
import '../cubit/system_state.dart';
import '../screens/supported_parts_screen.dart';
import '../utils/system_formatters.dart';
import 'how_it_works_sheet.dart';
import 'system_about_section.dart';
import 'system_error_view.dart';
import 'system_header.dart';
import 'system_neural_engine_section.dart';
import 'system_preferences_section.dart';
import 'system_storage_section.dart';

class SystemTab extends StatefulWidget {
  final bool isActive;
  final Future<String?> Function() onClearLibrary;

  const SystemTab({
    super.key,
    required this.isActive,
    required this.onClearLibrary,
  });

  @override
  State<SystemTab> createState() => _SystemTabState();
}

class _SystemTabState extends State<SystemTab> {
  bool _isErrorDialogOpen = false;
  bool _isActionInProgress = false;

  @override
  void didUpdateWidget(covariant SystemTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      final SystemCubit cubit = context.read<SystemCubit>();
      cubit.loadSystemInfo(silent: true);

      final SystemState currentState = cubit.state;
      if (currentState case SystemLoaded(
        actionErrorMessage: final String message,
      )) {
        cubit.clearActionError();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && widget.isActive) {
            _showErrorDialog(message);
          }
        });
      }
    }
  }

  Future<void> _showErrorDialog(String message) async {
    if (_isErrorDialogOpen || !mounted || !widget.isActive) return;
    _isErrorDialogOpen = true;
    try {
      await TorcErrorDialog.show(
        context,
        title: AppStrings.systemErrorTitle,
        message: message,
      );
    } finally {
      _isErrorDialogOpen = false;
    }
  }

  Future<void> _onClearLibraryPressed(SystemInfoEntity info) async {
    if (_isActionInProgress || !mounted || !widget.isActive) return;
    _isActionInProgress = true;
    final bool confirmed;
    try {
      final String scansLabel = formatCountLabel(
        info.loggedScansCount,
        AppStrings.scanSingular,
        AppStrings.scansPlural,
      );
      final String sizeLabel = formatStorageBytes(info.storageBytes);
      confirmed = await TorcConfirmDialog.show(
        context,
        title: AppStrings.systemClearDialogTitle,
        message: AppStrings.systemClearDialogMessage(scansLabel, sizeLabel),
        confirmLabel: AppStrings.systemClearDialogConfirm,
      );
    } finally {
      _isActionInProgress = false;
    }

    if (confirmed && mounted) {
      await context.read<SystemCubit>().clearLibrary(widget.onClearLibrary);
    }
  }

  Future<void> _onBrowsePartsPressed(List<CatalogPartEntity> parts) async {
    if (_isActionInProgress || !mounted || !widget.isActive) return;
    _isActionInProgress = true;
    try {
      await context.pushNamed(
        Routes.supportedPartsScreen,
        arguments: SupportedPartsArgs(parts: parts),
      );
    } finally {
      _isActionInProgress = false;
    }
  }

  Future<void> _onHowItWorksPressed() async {
    if (_isActionInProgress || !mounted || !widget.isActive) return;
    _isActionInProgress = true;
    try {
      await HowItWorksSheet.show(context);
    } finally {
      _isActionInProgress = false;
    }
  }

  void _handleStateListener(BuildContext context, SystemState state) {
    if (!widget.isActive) return;
    if (state case SystemLoaded(actionErrorMessage: final String message)) {
      context.read<SystemCubit>().clearActionError();
      _showErrorDialog(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: ColorsManager.backgroundPrimary,
      child: SafeArea(
        bottom: false,
        child: BlocConsumer<SystemCubit, SystemState>(
          listenWhen: (_, _) => widget.isActive,
          listener: _handleStateListener,
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SystemHeader(),
                Expanded(child: _buildBody(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SystemState state) {
    return switch (state) {
      SystemInitial() || SystemLoading() => Center(
        child: SizedBox(
          width: 24.w,
          height: 24.w,
          child: const CircularProgressIndicator(
            strokeWidth: 1.5,
            color: ColorsManager.accentAmber,
          ),
        ),
      ),
      SystemError(:final message) => SystemErrorView(
        message: message,
        onRetryPressed: () => context.read<SystemCubit>().loadSystemInfo(),
      ),
      SystemLoaded(:final info, :final isClearingLibrary) => ListView(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 32.h),
        children: [
          SystemNeuralEngineSection(
            supportedPartsCount: info.supportedPartsCount,
            supportedSystemsCount: info.supportedSystemsCount,
            onBrowsePartsPressed: () =>
                _onBrowsePartsPressed(info.catalogParts),
          ),
          verticalSpace(24),
          SystemStorageSection(
            loggedScansCount: info.loggedScansCount,
            storageBytes: info.storageBytes,
            isClearingLibrary: isClearingLibrary,
            onClearPressed: () => _onClearLibraryPressed(info),
          ),
          verticalSpace(24),
          SystemPreferencesSection(
            autoSaveScans: info.autoSaveScans,
            onAutoSaveChanged: (enabled) =>
                context.read<SystemCubit>().toggleAutoSaveScans(enabled),
            onHowItWorksPressed: _onHowItWorksPressed,
          ),
          verticalSpace(24),
          const SystemAboutSection(),
        ],
      ),
    };
  }
}
