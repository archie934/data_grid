import 'dart:async';

import 'package:rxdart/rxdart.dart';
import 'package:flutter_data_grid/controllers/internal/grid_event_pipeline.dart';
import 'package:flutter_data_grid/models/data/column.dart';
import 'package:flutter_data_grid/models/data/row.dart';
import 'package:flutter_data_grid/models/state/grid_state.dart';
import 'package:flutter_data_grid/models/events/grid_events.dart';
import 'package:flutter_data_grid/models/enums/selection_mode.dart';
import 'package:flutter_data_grid/models/enums/sort_direction.dart';
import 'package:flutter_data_grid/models/enums/filter_operator.dart';
import 'package:flutter_data_grid/utils/data_indexer.dart';
import 'package:flutter_data_grid/delegates/sort_delegate.dart';
import 'package:flutter_data_grid/delegates/default_sort_delegate.dart';
import 'package:flutter_data_grid/delegates/filter_delegate.dart';
import 'package:flutter_data_grid/delegates/default_filter_delegate.dart';
import 'package:flutter_data_grid/interceptors/data_grid_interceptor.dart';

export 'package:flutter_data_grid/interceptors/data_grid_interceptor.dart';
export 'package:flutter_data_grid/delegates/sort_delegate.dart';
export 'package:flutter_data_grid/delegates/filter_delegate.dart';

part 'sub/grid_data_controller.dart';
part 'sub/grid_columns_controller.dart';
part 'sub/grid_selection_controller.dart';
part 'sub/grid_editing_controller.dart';
part 'sub/grid_sorting_controller.dart';
part 'sub/grid_filtering_controller.dart';
part 'sub/grid_paging_controller.dart';
part 'sub/grid_grouping_controller.dart';

/// Controller for managing [DataGrid] state, data, and events.
///
/// The controller owns the grid's state stream and event loop. Operations are
/// grouped by concern into sub-controllers:
///
/// | Accessor | Concern |
/// |---|---|
/// | [data] | rows: load, insert, delete, update, refresh |
/// | [columns] | column definitions, visibility, pinning, width, order |
/// | [selection] | row and cell selection, keyboard navigation, copy |
/// | [editing] | inline cell editing |
/// | [sorting] | sorting |
/// | [filtering] | filtering |
/// | [paging] | pagination |
/// | [grouping] | row grouping |
///
/// Each sub-controller only dispatches [DataGridEvent]s through [addEvent],
/// so interceptors see every operation. Custom behavior follows the same
/// pattern: write a [DataGridEvent], and optionally a small wrapper class
/// taking the controller.
///
/// Example:
/// ```dart
/// final controller = DataGridController<MyRow>(
///   initialColumns: columns,
///   initialRows: rows,
///   rowHeight: 48.0,
/// );
/// controller.sorting.sort(0, SortDirection.ascending);
/// controller.selection.selectRow(rows.first.id);
/// ```
class DataGridController<T extends DataGridRow> {
  late final GridEventPipeline<T> _pipeline;
  final BehaviorSubject<Set<double>> _renderedRowIds = BehaviorSubject.seeded(
    {},
  );

  final DataIndexer<T> _dataIndexer;

  late final SortDelegate<T> _sortDelegate;
  late final FilterDelegate<T> _filterDelegate;

  /// Callback to determine if a cell can be edited.
  final bool Function(double rowId, int columnId)? canEditCell;

  /// Callback to determine if a row can be selected.
  final bool Function(double rowId)? canSelectRow;

  /// Callback invoked when a cell edit is committed. Return false to reject.
  final Future<bool> Function(
    double rowId,
    int columnId,
    dynamic oldValue,
    dynamic newValue,
  )?
  onCellCommit;

  /// Callback for server-side pagination to load a specific page.
  /// Returns the list of rows for the requested page.
  final Future<List<T>> Function(int page, int pageSize)? onLoadPage;

  /// Callback for server-side pagination to get the total item count.
  /// Returns the total number of items across all pages.
  final Future<int> Function()? onGetTotalCount;

  /// Creates a [DataGridController] with optional initial data and configuration.
  ///
  /// [stateExtensions] seeds custom state slices; see [GridStateExtension].
  DataGridController({
    List<DataGridColumn<T>>? initialColumns,
    List<T>? initialRows,
    double rowHeight = 48.0,
    Duration sortDebounce = const Duration(milliseconds: 300),
    int sortIsolateThreshold = 10000,
    int filterIsolateThreshold = 10000,
    SortDelegate<T>? sortDelegate,
    FilterDelegate<T>? filterDelegate,
    List<DataGridInterceptor<T>>? interceptors,
    List<GridStateExtension> stateExtensions = const [],
    this.canEditCell,
    this.canSelectRow,
    this.onCellCommit,
    this.onLoadPage,
    this.onGetTotalCount,
  }) : _dataIndexer = DataIndexer<T>() {
    _filterDelegate =
        filterDelegate ??
        DefaultFilterDelegate<T>(
          dataIndexer: _dataIndexer,
          isolateThreshold: filterIsolateThreshold,
        );
    _sortDelegate =
        sortDelegate ??
        DefaultSortDelegate<T>(
          dataIndexer: _dataIndexer,
          sortDebounce: sortDebounce,
          isolateThreshold: sortIsolateThreshold,
          filterDelegate: _filterDelegate,
        );

    _pipeline = GridEventPipeline<T>(
      initialState: DataGridState<T>.initial().copyWith(
        extensions: GridStateExtensions.of(stateExtensions),
      ),
      dataIndexer: _dataIndexer,
      sortDelegate: _sortDelegate,
      filterDelegate: _filterDelegate,
      interceptors: interceptors ?? const [],
      canEditCell: canEditCell,
      canSelectRow: canSelectRow,
      onCellCommit: onCellCommit,
    );

    _initialize(initialColumns ?? [], initialRows ?? []);
  }

  /// Row data operations: load, insert, delete, update and refresh.
  late final GridDataController<T> data = GridDataController<T>(this);

  /// Column configuration: definitions, visibility, pinning, width and order.
  late final GridColumnsController<T> columns = GridColumnsController<T>(this);

  /// Row and cell selection, keyboard cell navigation and copy.
  late final GridSelectionController<T> selection = GridSelectionController<T>(
    this,
  );

  /// Inline cell editing.
  late final GridEditingController<T> editing = GridEditingController<T>(this);

  /// Sorting.
  late final GridSortingController<T> sorting = GridSortingController<T>(this);

  /// Filtering.
  late final GridFilteringController<T> filtering = GridFilteringController<T>(
    this,
  );

  /// Pagination.
  late final GridPagingController<T> paging = GridPagingController<T>(this);

  /// Row grouping.
  late final GridGroupingController<T> grouping = GridGroupingController<T>(
    this,
  );

  /// Stream of the complete grid state for reactive updates.
  Stream<DataGridState<T>> get state$ => _pipeline.state$;

  /// Current snapshot of the grid state.
  DataGridState<T> get state => _pipeline.state;

  /// Stream of currently rendered row IDs.
  Stream<Set<double>> get renderedRowIds$ => _renderedRowIds.stream;

  /// Emitted when a single cell value is persisted without replacing the row map.
  Stream<CellValueChange> get cellValueChanges => _pipeline.cellValueChanges;

  /// Current set of rendered row IDs.
  Set<double> get renderedRowIds => _renderedRowIds.value;

  /// The custom state [E] in the current snapshot, or null if none is
  /// registered. See [GridStateExtension].
  E? ext<E extends GridStateExtension<E>>() => state.ext<E>();

  /// Stream of the custom state [E]. Emits the current value first, then
  /// only when it changes (per [GridStateExtension.changedFrom]).
  Stream<E?> extension$<E extends GridStateExtension<E>>() => state$
      .map((s) => s.ext<E>())
      .distinct(
        (a, b) =>
            identical(a, b) || (a != null && b != null && !b.changedFrom(a)),
      );

  void _initialize(List<DataGridColumn<T>> columns, List<T> rows) {
    final rowsById = {for (var row in rows) row.id: row};
    final displayOrder = rows.map((r) => r.id).toList();
    _dataIndexer.setData(rowsById);

    _pipeline.seed(
      state.copyWith(
        columns: columns,
        rowsById: rowsById,
        displayOrder: displayOrder,
        totalItems: displayOrder.length,
      ),
    );
  }

  /// Dispatches an event to be processed by the controller.
  ///
  /// The event runs through the interceptors' `onBeforeEvent`, then its
  /// [DataGridEvent.apply] produces the next state. Events are not awaited:
  /// an async event runs concurrently with the ones dispatched after it.
  void addEvent(DataGridEvent event) => _pipeline.addEvent(event);

  /// Adds an interceptor for event and state change hooks.
  void addInterceptor(DataGridInterceptor<T> interceptor) =>
      _pipeline.addInterceptor(interceptor);

  /// Removes a previously added interceptor.
  void removeInterceptor(DataGridInterceptor<T> interceptor) =>
      _pipeline.removeInterceptor(interceptor);

  /// Removes all interceptors.
  void clearInterceptors() => _pipeline.clearInterceptors();

  /// Registers [rowId] as currently rendered in the viewport.
  void registerRenderedRow(double rowId) {
    final updated = Set<double>.from(_renderedRowIds.value)..add(rowId);
    _renderedRowIds.add(updated);
  }

  /// Unregisters [rowId] when it leaves the viewport.
  void unregisterRenderedRow(double rowId) {
    final updated = Set<double>.from(_renderedRowIds.value)..remove(rowId);
    _renderedRowIds.add(updated);
  }

  /// Releases all resources held by this controller.
  void dispose() {
    _sortDelegate.dispose();
    _filterDelegate.dispose();
    _pipeline.dispose();
    _renderedRowIds.close();
  }
}
