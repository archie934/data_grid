import 'package:freezed_annotation/freezed_annotation.dart';

part 'group_state.freezed.dart';

/// Row grouping state.
@freezed
abstract class GroupState with _$GroupState {
  const factory GroupState({
    required List<int> groupedColumnIds,
    required Map<String, bool> expandedGroups,
  }) = _GroupState;

  const GroupState._();

  /// Creates an initial state with no groups.
  factory GroupState.initial() =>
      const GroupState(groupedColumnIds: [], expandedGroups: {});

  /// Whether any column grouping is active.
  bool get hasGroups => groupedColumnIds.isNotEmpty;

  /// Returns `true` if the group identified by [groupKey] is expanded.
  ///
  /// Groups default to collapsed until explicitly toggled, so grouping a
  /// column doesn't dump every row into view at once.
  bool isGroupExpanded(String groupKey) => expandedGroups[groupKey] ?? false;
}
