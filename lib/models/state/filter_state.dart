import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_data_grid/models/enums/filter_operator.dart';

part 'filter_state.freezed.dart';

/// Active column filters, keyed by column ID.
@freezed
abstract class FilterState with _$FilterState {
  const factory FilterState({required Map<int, ColumnFilter> columnFilters}) =
      _FilterState;

  const FilterState._();

  /// Creates an initial state with no filters applied.
  factory FilterState.initial() => const FilterState(columnFilters: {});

  /// Whether any column filter is active.
  bool get hasFilters => columnFilters.isNotEmpty;
}

/// A single column filter with an operator and comparison value.
@freezed
abstract class ColumnFilter with _$ColumnFilter {
  const factory ColumnFilter({
    required int columnId,
    required FilterOperator operator,
    required dynamic value,
  }) = _ColumnFilter;
}
