import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_data_grid/models/enums/selection_mode.dart';

part 'selection_state.freezed.dart';

/// Row and cell selection state.
@freezed
abstract class SelectionState with _$SelectionState {
  const factory SelectionState({
    required Set<double> selectedRowIds,
    double? focusedRowId,
    @Default([]) List<String> focusedCells,
    required SelectionMode mode,
  }) = _SelectionState;

  const SelectionState._();

  /// Creates an initial selection state with no selection.
  factory SelectionState.initial() =>
      const SelectionState(selectedRowIds: {}, mode: SelectionMode.none);

  /// Returns `true` if the row with [rowId] is currently selected.
  bool isRowSelected(double rowId) => selectedRowIds.contains(rowId);

  /// Returns `true` if [cellId] is anywhere in the focused cells path.
  bool isCellFocused(String cellId) => focusedCells.contains(cellId);

  /// Returns `true` if [cellId] is the active (last) cell in the focused path.
  bool isActiveCellId(String cellId) =>
      focusedCells.isNotEmpty && focusedCells.last == cellId;

  /// The anchor cell (first in path), or `null` if no cells are focused.
  String? get anchorCellId => focusedCells.isEmpty ? null : focusedCells.first;

  /// The active/cursor cell (last in path), or `null` if no cells are focused.
  String? get activeCellId => focusedCells.isEmpty ? null : focusedCells.last;
}
