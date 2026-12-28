import 'package:freezed_annotation/freezed_annotation.dart';

part 'edit_state.freezed.dart';

/// Inline cell editing state.
@freezed
abstract class EditState with _$EditState {
  const factory EditState({String? editingCellId, dynamic editingValue}) =
      _EditState;

  const EditState._();

  /// Creates an initial state with no active edit.
  factory EditState.initial() => const EditState();

  /// Whether a cell is currently being edited.
  bool get isEditing => editingCellId != null;

  /// Returns `true` if the cell at [rowId] / [columnId] is being edited.
  bool isCellEditing(double rowId, int columnId) {
    return editingCellId == '${rowId}_$columnId';
  }

  /// Builds a composite cell ID string from [rowId] and [columnId].
  String createCellId(double rowId, int columnId) => '${rowId}_$columnId';
}
