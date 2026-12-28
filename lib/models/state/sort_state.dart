import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_data_grid/models/enums/sort_direction.dart';

part 'sort_state.freezed.dart';

/// Current sort configuration.
@freezed
abstract class SortState with _$SortState {
  const factory SortState({SortColumn? sortColumn}) = _SortState;

  const SortState._();

  /// Creates an initial state with no active sort.
  factory SortState.initial() => const SortState();

  /// Whether any column sort is active.
  bool get hasSort => sortColumn != null;
}

/// Identifies a sorted column and its direction.
@freezed
abstract class SortColumn with _$SortColumn {
  const factory SortColumn({
    required int columnId,
    required SortDirection direction,
  }) = _SortColumn;
}
