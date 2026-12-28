import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'pagination_state.freezed.dart';

/// Pagination configuration and position.
@freezed
abstract class PaginationState with _$PaginationState {
  const factory PaginationState({
    @Default(1) int currentPage,
    @Default(50) int pageSize,
    @Default(false) bool enabled,
    @Default(false) bool serverSide,
  }) = _PaginationState;

  const PaginationState._();

  /// Creates an initial state with pagination disabled, page 1, 50 rows/page.
  factory PaginationState.initial() => const PaginationState();

  /// Calculates the total number of pages for [totalItems].
  int totalPages(int totalItems) {
    if (totalItems == 0) return 1;
    return math.max(1, (totalItems / pageSize).ceil());
  }

  /// Returns the 0-based start index for the current page.
  int startIndex(int totalItems) {
    if (!enabled) return 0;
    return (currentPage - 1) * pageSize;
  }

  /// Returns the exclusive end index for the current page.
  int endIndex(int totalItems) {
    if (!enabled) return totalItems;
    return math.min(startIndex(totalItems) + pageSize, totalItems);
  }
}
