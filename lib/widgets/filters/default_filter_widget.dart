import 'package:flutter/widgets.dart';
import 'package:flutter_data_grid/widgets/filters/filter_scope.dart';
import 'package:flutter_data_grid/widgets/filters/filter_text_field.dart';

/// Default filter widget: a text input with a submit button.
///
/// The filter is applied when the user presses the submit button or Enter,
/// and cleared as soon as the field is emptied.
///
/// Reads column and filter state from the nearest [FilterScope] ancestor,
/// which is provided automatically by the grid for each filterable column.
class DefaultFilterWidget extends StatelessWidget {
  /// Creates the default filter widget.
  const DefaultFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FilterScope.of(context);
    return FilterTextField(
      column: scope.column,
      currentFilter: scope.currentFilter,
      onChange: scope.onChange,
      onClear: scope.onClear,
    );
  }
}
