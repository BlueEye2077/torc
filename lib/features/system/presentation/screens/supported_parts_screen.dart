import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/navigation_extensions.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../domain/entities/catalog_part_entity.dart';
import '../utils/system_formatters.dart';
import '../widgets/catalog_part_row.dart';
import '../widgets/supported_parts_header.dart';
import '../widgets/system_filter_bar.dart';

class SupportedPartsArgs {
  final List<CatalogPartEntity> parts;

  const SupportedPartsArgs({required this.parts});
}

class SupportedPartsScreen extends StatefulWidget {
  final List<CatalogPartEntity> parts;

  const SupportedPartsScreen({super.key, required this.parts});

  @override
  State<SupportedPartsScreen> createState() => _SupportedPartsScreenState();
}

class _SupportedPartsScreenState extends State<SupportedPartsScreen> {
  String? _selectedSystem;
  String? _expandedCatalogCode;
  late final List<String> _systems;
  late List<CatalogPartEntity> _filteredParts;

  static final Color _primaryDividerColor = ColorsManager.textPrimary
      .withValues(alpha: 0.18);
  static final Color _subtleDividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.09,
  );

  @override
  void initState() {
    super.initState();
    _systems =
        widget.parts.map((part) => part.system).toSet().toList()..sort();
    _filteredParts = widget.parts;
  }

  void _onSystemSelected(String? system) {
    if (_selectedSystem == system) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedSystem = system;
      _expandedCatalogCode = null;
      _filteredParts = system == null
          ? widget.parts
          : widget.parts.where((part) => part.system == system).toList();
    });
  }

  void _onPartTapped(String catalogCode) {
    HapticFeedback.selectionClick();
    setState(() {
      _expandedCatalogCode =
          _expandedCatalogCode == catalogCode ? null : catalogCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String countLabel = formatCountLabel(
      _filteredParts.length,
      AppStrings.partSingular,
      AppStrings.partsPlural,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ColorsManager.backgroundPrimary,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SupportedPartsHeader(
                countLabel: countLabel,
                onBackPressed: () => context.pop(),
              ),
              SizedBox(
                height: 1,
                child: ColoredBox(color: _primaryDividerColor),
              ),
              SystemFilterBar(
                systems: _systems,
                selectedSystem: _selectedSystem,
                onSystemSelected: _onSystemSelected,
              ),
              SizedBox(
                height: 1,
                child: ColoredBox(color: _subtleDividerColor),
              ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.only(bottom: 24.h),
                  itemCount: _filteredParts.length,
                  separatorBuilder: (_, _) => SizedBox(
                    height: 1,
                    child: ColoredBox(color: _subtleDividerColor),
                  ),
                  itemBuilder: (context, index) {
                    final CatalogPartEntity part = _filteredParts[index];
                    return CatalogPartRow(
                      key: ValueKey(part.catalogCode),
                      part: part,
                      isExpanded: _expandedCatalogCode == part.catalogCode,
                      onTap: () => _onPartTapped(part.catalogCode),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
