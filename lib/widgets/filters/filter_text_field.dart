import 'package:material_ui/material_ui.dart';
import 'package:flutter_data_grid/models/data/column.dart';
import 'package:flutter_data_grid/models/state/grid_state.dart';
import 'package:flutter_data_grid/models/enums/filter_operator.dart';
import 'package:flutter_data_grid/theme/data_grid_theme.dart';
import 'package:flutter_data_grid/widgets/filters/filter_scope.dart';

/// A text input used as the default filter UI for a column.
///
/// Typing does not filter by itself. The filter is applied with
/// [FilterOperator.contains] when the user presses the submit button or
/// Enter. Emptying the field clears an active filter immediately. Not
/// intended for direct use — instantiated by [DefaultFilterWidget] via
/// [FilterScope].
class FilterTextField extends StatefulWidget {
  final DataGridColumn column;
  final ColumnFilter? currentFilter;
  final void Function(FilterOperator operator, dynamic value) onChange;
  final void Function() onClear;

  const FilterTextField({
    super.key,
    required this.column,
    required this.currentFilter,
    required this.onChange,
    required this.onClear,
  });

  @override
  State<FilterTextField> createState() => _FilterTextFieldState();
}

class _FilterTextFieldState extends State<FilterTextField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _appliedText);
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(FilterTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentFilter?.value != oldWidget.currentFilter?.value) {
      _controller.text = _appliedText;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  String get _appliedText => widget.currentFilter?.value?.toString() ?? '';

  /// Text differs from the applied filter, so it can be submitted.
  bool get _hasPendingValue =>
      _controller.text.isNotEmpty && _controller.text != _appliedText;

  void _onControllerChanged() {
    // Rebuild so the suffix icon tracks the current text.
    if (mounted) setState(() {});
  }

  void _onTextChanged(String value) {
    if (value.isEmpty && widget.currentFilter != null) {
      widget.onClear();
    }
  }

  void _submit() {
    final value = _controller.text;
    if (value.isEmpty) {
      if (widget.currentFilter != null) widget.onClear();
      return;
    }
    if (value == _appliedText) return;
    widget.onChange(FilterOperator.contains, value);
  }

  void _clear() {
    _controller.clear();
    widget.onClear();
  }

  Widget? _buildSuffix(ColorScheme colorScheme) {
    if (_hasPendingValue) {
      return IconButton(
        icon: Icon(Icons.search, size: 16, color: colorScheme.primary),
        tooltip: 'Apply filter',
        onPressed: _submit,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        iconSize: 16,
      );
    }
    if (widget.currentFilter != null) {
      return IconButton(
        icon: Icon(Icons.clear, size: 16, color: colorScheme.onSurfaceVariant),
        tooltip: 'Clear filter',
        onPressed: _clear,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        iconSize: 16,
      );
    }
    // Keep the slot so the field doesn't change width.
    return const SizedBox(width: 32, height: 32);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gridTheme = DataGridTheme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border:
            FilterScope.maybeOf(context)?.borderOverride ??
            gridTheme.borders.filterBorder,
      ),
      padding: gridTheme.padding.filterPadding,
      child: TextField(
        controller: _controller,
        onChanged: _onTextChanged,
        onSubmitted: (_) => _submit(),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Filter ${widget.column.title}...',
          hintStyle: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          isDense: true,
          contentPadding: gridTheme.padding.filterInputPadding,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(color: colorScheme.outline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(color: colorScheme.outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(color: colorScheme.primary, width: 2),
          ),
          suffixIcon: _buildSuffix(colorScheme),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 32,
          ),
        ),
        style: textTheme.bodySmall,
      ),
    );
  }
}
