import 'dart:async';

import 'package:rxdart/rxdart.dart';
import 'package:flutter_data_grid/delegates/filter_delegate.dart';
import 'package:flutter_data_grid/delegates/sort_delegate.dart';
import 'package:flutter_data_grid/interceptors/data_grid_interceptor.dart';
import 'package:flutter_data_grid/models/data/row.dart';
import 'package:flutter_data_grid/models/events/grid_events.dart';
import 'package:flutter_data_grid/models/state/grid_state.dart';
import 'package:flutter_data_grid/utils/data_indexer.dart';

/// The grid's event loop: owns the state stream, runs each dispatched
/// [DataGridEvent] through the interceptors, applies it, and publishes the
/// result.
///
/// Internal. `DataGridController` owns one and exposes its public surface.
/// Behavior contract (guarded by `test/widget/behavior_snapshot_test.dart`):
/// - Events are not awaited by the listener, so an async event runs
///   concurrently with the events dispatched after it.
/// - When an async result lands, `selection` and `edit` are taken from the
///   *current* state, and extension changes are rebased onto the current
///   extensions, so concurrent changes aren't overwritten.
/// - A loading-flagged event emits `isLoading: true` before applying and
///   `isLoading: false` after a non-null result.
class GridEventPipeline<T extends DataGridRow> {
  GridEventPipeline({
    required DataGridState<T> initialState,
    required this.dataIndexer,
    required this.sortDelegate,
    required this.filterDelegate,
    Iterable<DataGridInterceptor<T>> interceptors = const [],
    this.canEditCell,
    this.canSelectRow,
    this.onCellCommit,
  }) : _stateSubject = BehaviorSubject<DataGridState<T>>.seeded(initialState) {
    _interceptors.addAll(interceptors);
    _eventSubject
        .takeUntil(_disposeController.stream)
        .listen((event) => _handleEvent(event));
  }

  final BehaviorSubject<DataGridState<T>> _stateSubject;
  final PublishSubject<DataGridEvent> _eventSubject = PublishSubject();
  final StreamController<void> _disposeController =
      StreamController.broadcast();
  final PublishSubject<CellValueChange> _cellValueChanges = PublishSubject();
  final List<DataGridInterceptor<T>> _interceptors = [];

  final DataIndexer<T> dataIndexer;
  final SortDelegate<T> sortDelegate;
  final FilterDelegate<T> filterDelegate;
  final bool Function(double rowId, int columnId)? canEditCell;
  final bool Function(double rowId)? canSelectRow;
  final Future<bool> Function(
    double rowId,
    int columnId,
    dynamic oldValue,
    dynamic newValue,
  )?
  onCellCommit;

  DataGridState<T> get state => _stateSubject.value;

  Stream<DataGridState<T>> get state$ => _stateSubject.stream;

  Stream<CellValueChange> get cellValueChanges => _cellValueChanges.stream;

  /// Replaces the state without running interceptors. Only for seeding the
  /// initial data in the controller's constructor.
  void seed(DataGridState<T> state) => _stateSubject.add(state);

  void addEvent(DataGridEvent event) => _eventSubject.add(event);

  /// Publishes [newState] synchronously through the state-update
  /// interceptors, bypassing the event loop. Only for `setColumns`, which has
  /// always been a direct update with a `null` event.
  void updateState(DataGridState<T> newState, DataGridEvent? event) =>
      _updateStateWithInterceptors(newState, event);

  void addInterceptor(DataGridInterceptor<T> interceptor) =>
      _interceptors.add(interceptor);

  void removeInterceptor(DataGridInterceptor<T> interceptor) =>
      _interceptors.remove(interceptor);

  void clearInterceptors() => _interceptors.clear();

  Future<void> _handleEvent(DataGridEvent event) async {
    try {
      final interceptedEvent = _runBeforeEventInterceptors(event);
      if (interceptedEvent == null) return;

      if (interceptedEvent is CommitCellEditEvent && state.edit.isEditing) {
        final cellId = state.edit.editingCellId!;
        final parts = cellId.split('_');
        final rowId = double.parse(parts[0]);
        final columnId = int.parse(parts[1]);

        final row = state.rowsById[rowId];
        final column = state.columns.firstWhere((c) => c.id == columnId);
        final oldValue = row != null
            ? dataIndexer.getCellValue(row, column)
            : null;
        final newValue = state.edit.editingValue;

        if (column.validator != null) {
          final isValid = column.validator!(oldValue, newValue);
          if (!isValid) {
            addEvent(CancelCellEditEvent());
            return;
          }
        }

        if (onCellCommit != null) {
          final allowed = await onCellCommit!(
            rowId,
            columnId,
            oldValue,
            newValue,
          );
          if (!allowed) {
            addEvent(CancelCellEditEvent());
            return;
          }
        }
      }

      final shouldShowLoading = interceptedEvent.shouldShowLoading(state);
      if (shouldShowLoading) {
        _updateStateWithInterceptors(
          state.copyWith(
            isLoading: true,
            loadingMessage: interceptedEvent.loadingMessage(),
          ),
          null,
        );
      }

      final context = _createContext();
      final result = interceptedEvent.apply(context);

      DataGridState<T>? newState;
      if (result is Future) {
        // Async events (sort, filter, custom) run concurrently with other events
        // because the listener does not await the returned Future. When the
        // async work completes, the state may have been updated by other events
        // (e.g. the user selected cells while a filter was running). To avoid
        // silently overwriting those concurrent changes, we re-read the current
        // state and restore selection and edit from it before applying.
        // Extensions are rebased: the current ones are kept, plus whatever
        // this event itself changed.
        final asyncResult = await (result as Future<DataGridState<T>?>);

        if (asyncResult != null) {
          final current = state;
          newState = asyncResult.copyWith(
            selection: current.selection,
            edit: current.edit,
            extensions: GridStateExtensions.rebase(
              current: current.extensions,
              start: context.state.extensions,
              result: asyncResult.extensions,
            ),
          );
        }
      } else {
        newState = result;
      }

      if (newState != null) {
        _updateStateWithInterceptors(newState, interceptedEvent);

        if (shouldShowLoading) {
          _updateStateWithInterceptors(state.copyWith(isLoading: false), null);
        }
      }
    } catch (error, stackTrace) {
      _runErrorInterceptors(error, stackTrace, event);
    }
  }

  EventContext<T> _createContext() {
    return EventContext<T>(
      state: state,
      sortDelegate: sortDelegate,
      filterDelegate: filterDelegate,
      dataIndexer: dataIndexer,
      dispatchEvent: addEvent,
      canEditCell: canEditCell,
      canSelectRow: canSelectRow,
      onCellCommit: onCellCommit,
      notifyCellValueChanged: _cellValueChanges.add,
    );
  }

  DataGridEvent? _runBeforeEventInterceptors(DataGridEvent event) {
    DataGridEvent? currentEvent = event;
    for (final interceptor in _interceptors) {
      currentEvent = interceptor.onBeforeEvent(currentEvent!, state);
      if (currentEvent == null) break;
    }
    return currentEvent;
  }

  void _updateStateWithInterceptors(
    DataGridState<T> newState,
    DataGridEvent? event,
  ) {
    final oldState = state;
    DataGridState<T>? interceptedState = newState;

    for (final interceptor in _interceptors) {
      interceptedState = interceptor.onBeforeStateUpdate(
        interceptedState!,
        oldState,
        event,
      );
      if (interceptedState == null) return;
    }

    final finalState = interceptedState!;
    _stateSubject.add(finalState);

    for (final interceptor in _interceptors) {
      interceptor.onAfterStateUpdate(finalState, oldState, event);
    }
  }

  void _runErrorInterceptors(
    Object error,
    StackTrace stackTrace,
    DataGridEvent? event,
  ) {
    for (final interceptor in _interceptors) {
      interceptor.onError(error, stackTrace, event);
    }
  }

  /// Stops the event loop and closes every stream, in the controller's
  /// original order.
  void dispose() {
    _disposeController.add(null);
    _disposeController.close();
    _eventSubject.close();
    _stateSubject.close();
    _cellValueChanges.close();
  }
}
