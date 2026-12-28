import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_data_grid/controllers/data_grid_controller.dart';
import 'package:flutter_data_grid/controllers/grid_scroll_controller.dart';
import 'package:flutter_data_grid/delegates/row_height_delegate.dart';
import 'package:flutter_data_grid/models/auto_height.dart';
import 'package:flutter_data_grid/models/auto_header_height.dart';
import 'package:flutter_data_grid/models/data/column.dart';
import 'package:flutter_data_grid/models/data/grid_display_row.dart';
import 'package:flutter_data_grid/models/data/row.dart';
import 'package:flutter_data_grid/models/enums/selection_mode.dart';
import 'package:flutter_data_grid/models/state/grid_state.dart';
import 'package:flutter_data_grid/models/state/state_diff.dart';
import 'package:flutter_data_grid/models/events/grid_events.dart';
import 'package:flutter_data_grid/utils/grid_display_rows.dart';
import 'package:flutter_data_grid/widgets/data_grid_header.dart';
import 'package:flutter_data_grid/widgets/custom_layout/custom_layout_grid_body.dart';
import 'package:flutter_data_grid/widgets/custom_layout/row_metrics.dart';
import 'package:flutter_data_grid/widgets/data_grid_inherited.dart';
import 'package:flutter_data_grid/widgets/data_grid_pagination.dart';
import 'package:flutter_data_grid/widgets/overlays/loading_overlay.dart';
import 'package:flutter_data_grid/widgets/filters/default_filter_widget.dart';
import 'package:flutter_data_grid/theme/data_grid_theme.dart';
import 'package:flutter_data_grid/theme/data_grid_theme_data.dart';
import 'package:rxdart/rxdart.dart';

/// A high-performance, virtualized data grid widget for displaying tabular data.
///
/// The [DataGrid] supports sorting, filtering, cell editing, row selection,
/// column pinning, and keyboard navigation. It uses virtualization to render
/// only visible rows for smooth scrolling with large datasets.
///
/// Example:
/// ```dart
/// DataGrid<MyRow>(
///   controller: controller,
///   headerHeight: 48.0,
///   rowHeight: 48.0,
/// )
/// ```
class DataGrid<T extends DataGridRow> extends StatefulWidget {
  /// The controller that manages the grid's state and data.
  final DataGridController<T> controller;

  /// Optional scroll controller for external scroll synchronization.
  final GridScrollController? scrollController;

  /// Height of the header row. Defaults to theme value if not specified.
  final double? headerHeight;

  /// Height of each data row. Defaults to theme value if not specified.
  /// Ignored when [autoRowHeight] is set.
  final double? rowHeight;

  /// Opts rows into content-measured height instead of the fixed [rowHeight]
  /// scalar. **Experimental**: see [AutoRowHeight] for details and
  /// limitations.
  final AutoRowHeight? autoRowHeight;

  /// Opts the header row into content-measured height instead of the fixed
  /// [headerHeight] scalar. See [AutoHeaderHeight] for details.
  final AutoHeaderHeight? autoHeaderHeight;

  /// Default filter widget used for all filterable columns.
  ///
  /// Per-column overrides can be set via [DataGridColumn.filterWidget].
  /// If null, [DefaultFilterWidget] is used.
  final Widget? filterWidget;

  /// Whether to show the loading overlay (default: true)
  final bool showLoadingOverlay;

  /// Custom loading overlay builder. If null, uses default overlay.
  final Widget Function(BuildContext context, String? message)?
  loadingOverlayBuilder;

  /// Backdrop color for the loading overlay (default: black with 30% opacity)
  final Color? loadingBackdropColor;

  /// Color of the loading indicator (default: theme primary color)
  final Color? loadingIndicatorColor;

  /// Optional theme data to customize the appearance of the data grid.
  /// If not provided, uses the default theme.
  final DataGridThemeData? theme;

  /// Whether to show pagination controls (default: true)
  final bool showPagination;

  /// Custom pagination widget builder. If null, uses default pagination widget.
  final Widget Function(BuildContext context, DataGridState<T> state)?
  paginationBuilder;

  /// Cache extent for the scroll view. Controls how many pixels of content
  /// are pre-rendered beyond the visible viewport in each direction.
  /// Defaults to 1000.0 (~40 extra rows at default row height).
  /// Automatically capped to 500.0 in debug mode to keep debug builds usable.
  final double cacheExtent;

  /// Creates a [DataGrid] widget.
  const DataGrid({
    super.key,
    required this.controller,
    this.scrollController,
    this.headerHeight,
    this.rowHeight,
    this.autoRowHeight,
    this.autoHeaderHeight,
    this.filterWidget,
    this.showLoadingOverlay = true,
    this.loadingOverlayBuilder,
    this.loadingBackdropColor,
    this.loadingIndicatorColor,
    this.theme,
    this.showPagination = true,
    this.paginationBuilder,
    this.cacheExtent = 1000.0,
  });

  @override
  State<DataGrid<T>> createState() => _DataGridState<T>();
}

class _DataGridState<T extends DataGridRow> extends State<DataGrid<T>> {
  late GridScrollController _scrollController;
  late Widget _filterWidget;
  late DataGridThemeData _themeData;

  final FocusNode _gridFocusNode = FocusNode();
  StreamSubscription<String?>? _activeCellSubscription;
  StreamSubscription<bool>? _editSubscription;
  double _viewportHeight = 0;
  double _viewportWidth = 0;
  RowMetrics _rowMetrics = const FixedRowMetrics(48.0);

  // -- Derived-view memoization ---------------------------------------------
  // `computeDisplayRows` and `state.effectiveColumns` both allocate a fresh
  // list on every call. The quadrants key their `_cellCache` on list
  // *identity* (see GridUnpinnedQuadrant.didUpdateWidget), so recomputing
  // these per emission would leave the cache permanently cold and rebuild the
  // whole viewport for state changes the cells don't even depend on. Memoize
  // each on exactly the state slices it derives from.
  List<GridDisplayRow<T>> _displayRows = const [];
  List<double>? _displayRowsOrderRef;
  Map<double, T>? _displayRowsByIdRef;
  GroupState? _displayRowsGroupRef;
  List<DataGridColumn<T>>? _displayRowsColumnsRef;

  List<DataGridColumn<T>> _effectiveColumns = const [];
  List<DataGridColumn<T>>? _effectiveColumnsRef;
  SelectionMode? _effectiveColumnsModeRef;

  // -- Stable views over the Freezed collections -----------------------------
  // `DataGridState.columns` / `rowsById` / `displayOrder` are Freezed
  // collection getters, and Freezed wraps those in a **fresh**
  // `EqualUnmodifiable*View` on every single access:
  //
  //   Map<double, T> get rowsById {
  //     if (_rowsById is EqualUnmodifiableMapView) return _rowsById;
  //     return EqualUnmodifiableMapView(_rowsById);   // new object, every call
  //   }
  //
  // So `identical(state.rowsById, state.rowsById)` is **false**, and every
  // identity-based reuse check downstream (the quadrants' `_cellCache`, the
  // row-height delegate's structural-change guard) silently always fired.
  // These views do override `==` to compare their *sources*, which for a plain
  // List/Map is identity — so `==` is an O(1) "same underlying collection?"
  // test. Latch the view whenever that test says the source is unchanged, and
  // hand the latched instance downstream so `identical` works again.
  List<DataGridColumn<T>> _columnsView = const [];
  Map<double, T> _rowsByIdView = const {};
  List<double> _displayOrderView = const [];

  void _syncStateViews(DataGridState<T> state) {
    final columns = state.columns;
    if (_columnsView != columns) _columnsView = columns;
    final rowsById = state.rowsById;
    if (_rowsByIdView != rowsById) _rowsByIdView = rowsById;
    final displayOrder = state.displayOrder;
    if (_displayOrderView != displayOrder) _displayOrderView = displayOrder;
  }

  /// The flattened display-row list for [state], reusing the previous list
  /// whenever every input it derives from is unchanged. Preserving list
  /// identity is what keeps the quadrants' cell caches warm across emissions.
  List<GridDisplayRow<T>> _resolveDisplayRows(DataGridState<T> state) {
    if (identical(_displayRowsOrderRef, _displayOrderView) &&
        identical(_displayRowsByIdRef, _rowsByIdView) &&
        identical(_displayRowsGroupRef, state.group) &&
        identical(_displayRowsColumnsRef, _columnsView)) {
      return _displayRows;
    }
    _displayRowsOrderRef = _displayOrderView;
    _displayRowsByIdRef = _rowsByIdView;
    _displayRowsGroupRef = state.group;
    _displayRowsColumnsRef = _columnsView;
    return _displayRows = computeDisplayRows<T>(
      displayOrder: _displayOrderView,
      rowsById: _rowsByIdView,
      columns: _columnsView,
      group: state.group,
    );
  }

  /// [DataGridState.effectiveColumns] is a getter that allocates a new list
  /// (and a new selection column) on every access under multi-select. Memoize
  /// it on the two slices it actually depends on.
  List<DataGridColumn<T>> _resolveEffectiveColumns(DataGridState<T> state) {
    if (identical(_effectiveColumnsRef, _columnsView) &&
        _effectiveColumnsModeRef == state.selection.mode) {
      return _effectiveColumns;
    }
    _effectiveColumnsRef = _columnsView;
    _effectiveColumnsModeRef = state.selection.mode;
    return _effectiveColumns = state.selection.mode == SelectionMode.multiple
        ? [DataGridColumn<T>.selection(pinned: true), ..._columnsView]
        : _columnsView;
  }

  /// [DataGridState]'s generated `==` deep-compares `columns`, `rowsById` and
  /// `displayOrder` with [DeepCollectionEquality] — an O(n) walk of every row,
  /// run on every emission if used as the stream's `distinct` predicate. These
  /// three are replaced wholesale on a real change and never mutated in place,
  /// so identity decides them correctly and in constant time; the small
  /// sub-states keep value equality.
  // Defined once in state_diff.dart, shared with DataGridStateScope. Never
  // Freezed's generated `==`, which deep-compares every row.
  bool _stateUnchanged(DataGridState<T> a, DataGridState<T> b) =>
      !stateObservablyChanged(a, b);

  // -- Auto row height ---------------------------------------------------
  RowHeightDelegate? _rowHeightDelegate;

  /// See [AutoRowMetrics.generation].
  int _rowHeightGeneration = 0;
  List<double>? _lastDisplayOrderRef;
  GroupState? _lastGroupStateRef;
  Map<double, T>? _lastRowsByIdRef;

  /// Visible column widths by id at the last auto-height build. Wrapped cell
  /// content depends on its width, so a change re-measures every row.
  List<DataGridColumn<T>>? _lastWidthColumnsRef;
  Map<int, double>? _lastColumnWidths;
  Timer? _widthRemeasureTimer;

  /// How long column widths must stay unchanged before rows are re-measured.
  /// A resize drag changes the width every frame; re-measuring on each one
  /// lays the visible rows out loose (cells at their natural size, gaps
  /// showing) and then tight on alternate frames, which flickers and costs
  /// two full layouts of the viewport per frame.
  static const _widthRemeasureDelay = Duration(milliseconds: 150);

  // -- Auto header height --------------------------------------------------
  double _headerHeight = 48.0;

  @override
  void initState() {
    super.initState();
    // The header context menu is triggered by right-click; on web that
    // would otherwise also open the browser's native context menu.
    if (kIsWeb) {
      BrowserContextMenu.disableContextMenu();
    }
    _scrollController = widget.scrollController ?? GridScrollController();
    _filterWidget = widget.filterWidget ?? const DefaultFilterWidget();
    _themeData = widget.theme ?? DataGridThemeData.defaultTheme();
    _headerHeight =
        widget.autoHeaderHeight?.estimatedHeight ??
        _themeData.dimensions.headerHeight;
    _activeCellSubscription = widget.controller.state$
        .map((s) => s.selection.activeCellId)
        .distinct()
        .skip(1)
        .listen((cellId) {
          if (cellId != null && mounted) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _ensureCellVisible(cellId),
            );
          }
        });
    // On WASM web the browser's focus system does not automatically return
    // keyboard focus to Flutter when the editing TextField is removed from the
    // widget tree.  Explicitly reclaim focus on the grid's Focus node so that
    // keyboard navigation (arrow keys, Ctrl+C, etc.) keeps working after an
    // edit is committed or cancelled.
    _editSubscription = widget.controller.state$
        .map((s) => s.edit.isEditing)
        .distinct()
        .listen((isEditing) {
          if (!isEditing && mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _gridFocusNode.requestFocus();
            });
          }
        });
  }

  /// The state stream the body builds from. Created once per controller: a
  /// new stream instance on every build would make the [StreamBuilder]
  /// resubscribe on any rebuild of this widget, re-delivering the current
  /// state one debounce later and building the grid twice.
  late Stream<DataGridState<T>> _stateStream = _createStateStream();

  Stream<DataGridState<T>> _createStateStream() => widget.controller.state$
      .debounceTime(const Duration(milliseconds: 10))
      .distinct(_stateUnchanged);

  @override
  void didUpdateWidget(covariant DataGrid<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.controller, oldWidget.controller)) {
      _stateStream = _createStateStream();
    }
    if (!identical(widget.theme, oldWidget.theme)) {
      _themeData = widget.theme ?? DataGridThemeData.defaultTheme();
    }
    if (!_sameAutoRowHeight(oldWidget.autoRowHeight, widget.autoRowHeight)) {
      // A consumer-supplied delegate may be handed back on re-enable, so its
      // cached measurements (taken under the old settings) must go too.
      _rowHeightDelegate?.clearMeasurements();
      oldWidget.autoRowHeight?.delegate?.clearMeasurements();
      _resetRowHeightTracking();
      _rowHeightGeneration++;
    }
  }

  /// Whether two [AutoRowHeight] configs can share one populated
  /// [RowHeightDelegate]: both off, or both on with the same delegate and the
  /// same estimate/clamps (measurements are clamped to min/max, and unmeasured
  /// rows are seeded with the estimate).
  static bool _sameAutoRowHeight(AutoRowHeight? a, AutoRowHeight? b) {
    if (a == null || b == null) return a == null && b == null;
    return identical(a.delegate, b.delegate) &&
        a.estimatedHeight == b.estimatedHeight &&
        a.minHeight == b.minHeight &&
        a.maxHeight == b.maxHeight;
  }

  /// Drops the row-height delegate and every reference derived from it, so
  /// the next build creates a fresh delegate and repopulates it from the
  /// current rows. Called whenever auto row height is toggled or
  /// reconfigured — keeping any of these across a toggle is what left a
  /// re-enabled grid with an empty delegate (zero rows, zero extent).
  void _resetRowHeightTracking() {
    _rowHeightDelegate = null;
    _lastDisplayOrderRef = null;
    _lastGroupStateRef = null;
    _lastRowsByIdRef = null;
    _lastWidthColumnsRef = null;
    _lastColumnWidths = null;
    _widthRemeasureTimer?.cancel();
    _widthRemeasureTimer = null;
  }

  /// Schedules a re-measure of every row when a visible column's width
  /// changed, or a column was shown or hidden, since the last call. Reorders
  /// and pinning don't change any cell's width, so they don't count. The
  /// column list only changes identity on a column update, so steady-state
  /// builds return after one identity check.
  ///
  /// The re-measure waits for [_widthRemeasureDelay] without further width
  /// changes, so a resize drag re-measures once, after it ends. Until then
  /// rows keep their heights and are laid out tight as usual.
  void _invalidateRowHeightsOnWidthChange(
    RowHeightDelegate delegate,
    List<DataGridColumn<T>> columns,
  ) {
    if (identical(_lastWidthColumnsRef, columns)) return;
    _lastWidthColumnsRef = columns;
    final widths = <int, double>{
      for (final c in columns)
        if (c.visible) c.id: c.width,
    };
    final previous = _lastColumnWidths;
    _lastColumnWidths = widths;
    if (previous == null || mapEquals(previous, widths)) return;
    _widthRemeasureTimer?.cancel();
    _widthRemeasureTimer = Timer(_widthRemeasureDelay, () {
      _widthRemeasureTimer = null;
      if (!mounted || !identical(_rowHeightDelegate, delegate)) return;
      delegate.invalidateAll();
      // Nothing else changed, so the quadrants need a new AutoRowMetrics
      // (generation) to relayout and measure the visible rows.
      setState(() => _rowHeightGeneration++);
    });
  }

  @override
  void dispose() {
    if (kIsWeb) {
      BrowserContextMenu.enableContextMenu();
    }
    _activeCellSubscription?.cancel();
    _editSubscription?.cancel();
    _widthRemeasureTimer?.cancel();
    _gridFocusNode.dispose();
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _ensureCellVisible(String cellId) {
    if (!mounted) return;
    final state = widget.controller.state;
    final (rowId, colId) = parseCellId(cellId);

    // --- Vertical ---
    // Resolved against the grouped display list, not raw displayOrder, so
    // scrolling stays correct when grouping reorders/interleaves rows. If the
    // row is hidden inside a collapsed group it isn't in this list at all —
    // skip the scroll rather than guessing a position (known v1 limitation).
    final rowIndex = _displayRows.indexWhere(
      (r) => r is GridDataRow<T> && r.rowId == rowId,
    );
    if (rowIndex >= 0) {
      final vCtrl = _scrollController.verticalController;
      if (vCtrl.hasClients) {
        final cellTop = _rowMetrics.offsetOf(rowIndex);
        final cellBottom = cellTop + _rowMetrics.heightOf(rowIndex);
        final vOffset = vCtrl.offset;
        final maxV = vCtrl.position.maxScrollExtent;
        if (cellTop < vOffset) {
          vCtrl.animateTo(
            cellTop.clamp(0.0, maxV),
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
          );
        } else if (cellBottom > vOffset + _viewportHeight) {
          vCtrl.animateTo(
            (cellBottom - _viewportHeight).clamp(0.0, maxV),
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
          );
        }
      }
    }

    // --- Horizontal ---
    final visibleColumns = _resolveEffectiveColumns(state)
        .where((c) => c.visible)
        .toList();
    final colIndex = visibleColumns.indexWhere((c) => c.id == colId);
    if (colIndex < 0) return;

    if (visibleColumns[colIndex].pinned) return; // always visible

    final pinnedWidth = visibleColumns
        .where((c) => c.pinned)
        .fold(0.0, (sum, c) => sum + c.width);

    final unpinnedColumns = visibleColumns.where((c) => !c.pinned).toList();
    final unpinnedColIndex = unpinnedColumns.indexWhere((c) => c.id == colId);
    if (unpinnedColIndex < 0) return;

    double cellLeft = 0;
    for (int i = 0; i < unpinnedColIndex; i++) {
      cellLeft += unpinnedColumns[i].width;
    }
    final cellRight = cellLeft + unpinnedColumns[unpinnedColIndex].width;
    final scrollableWidth = _viewportWidth - pinnedWidth;

    final hCtrl = _scrollController.horizontalController;
    if (hCtrl.hasClients) {
      final hOffset = hCtrl.offset;
      final maxH = hCtrl.position.maxScrollExtent;
      if (cellLeft < hOffset) {
        hCtrl.animateTo(
          cellLeft.clamp(0.0, maxH),
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
        );
      } else if (cellRight > hOffset + scrollableWidth) {
        hCtrl.animateTo(
          (cellRight - scrollableWidth).clamp(0.0, maxH),
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
        );
      }
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    // Grid shortcuts apply only while the grid itself holds focus. Events
    // bubbling up from a focused descendant — a filter field, a custom
    // header/filter widget, a button — belong to that widget: handling them
    // here would swallow Enter before a TextField can submit, and steal
    // arrows/Ctrl+A/Ctrl+C/Escape from text editing.
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;

    if (widget.controller.state.edit.isEditing) {
      return KeyEventResult.ignored;
    }

    final isShift = HardwareKeyboard.instance.isShiftPressed;
    final isCtrlOrMeta =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;

    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      widget.controller.selection.navigateCell(
        CellNavDirection.up,
        extend: isShift,
      );
      return KeyEventResult.handled;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      widget.controller.selection.navigateCell(
        CellNavDirection.down,
        extend: isShift,
      );
      return KeyEventResult.handled;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      widget.controller.selection.navigateCell(
        CellNavDirection.left,
        extend: isShift,
      );
      return KeyEventResult.handled;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      widget.controller.selection.navigateCell(
        CellNavDirection.right,
        extend: isShift,
      );
      return KeyEventResult.handled;
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.controller.selection.clearCellSelection();
      widget.controller.selection.clearSelection();
      return KeyEventResult.handled;
    } else if (isCtrlOrMeta && event.logicalKey == LogicalKeyboardKey.keyA) {
      widget.controller.addEvent(SelectAllVisibleEvent());
      return KeyEventResult.handled;
    } else if (isCtrlOrMeta && event.logicalKey == LogicalKeyboardKey.keyC) {
      if (widget.controller.state.selection.focusedCells.isNotEmpty) {
        widget.controller.selection.copyCells();
        return KeyEventResult.handled;
      }
    } else if (event.logicalKey == LogicalKeyboardKey.enter) {
      final activeCellId = widget.controller.state.selection.activeCellId;
      if (activeCellId != null) {
        final (rowId, colId) = parseCellId(activeCellId);
        final state = widget.controller.state;
        final colIndex = state.columns.indexWhere((c) => c.id == colId);
        if (colIndex != -1 && state.columns[colIndex].editable) {
          widget.controller.editing.startEditCell(rowId, colId);
          return KeyEventResult.handled;
        }
      }
    }

    return KeyEventResult.ignored;
  }

  void _onHeaderHeightChanged(double newHeight) {
    if (!mounted) return;
    if ((newHeight - _headerHeight).abs() < 0.5) return;
    setState(() => _headerHeight = newHeight);
  }

  @override
  Widget build(BuildContext context) {
    final autoHeaderHeight = widget.autoHeaderHeight;
    final effectiveHeaderHeight = autoHeaderHeight != null
        ? _headerHeight
        : widget.headerHeight ?? _themeData.dimensions.headerHeight;
    final effectiveRowHeight =
        widget.rowHeight ?? _themeData.dimensions.rowHeight;

    return DataGridTheme(
      data: _themeData,
      child: StreamBuilder<DataGridState<T>>(
        stream: _stateStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final state = snapshot.data!;
          _syncStateViews(state);
          final displayRows = _resolveDisplayRows(state);
          final effectiveColumns = _resolveEffectiveColumns(state);
          final rowCount = displayRows.length;
          final columnCount = effectiveColumns.length;

          final autoRowHeight = widget.autoRowHeight;
          if (autoRowHeight != null) {
            // A fresh delegate after _resetRowHeightTracking has null refs, so
            // the check below always populates it on its first build.
            final delegate = _rowHeightDelegate ??=
                autoRowHeight.delegate ?? IndexedRowHeightDelegate();
            final structuralChange =
                !identical(_lastDisplayOrderRef, _displayOrderView) ||
                !identical(_lastGroupStateRef, state.group) ||
                !identical(_lastRowsByIdRef, _rowsByIdView);
            if (structuralChange) {
              _lastDisplayOrderRef = _displayOrderView;
              _lastGroupStateRef = state.group;
              _lastRowsByIdRef = _rowsByIdView;
              final rowIds = <double?>[
                for (final r in displayRows)
                  if (r is GridDataRow<T>) r.rowId else null,
              ];
              delegate.rebuild(
                rowIds,
                estimatedHeight: autoRowHeight.estimatedHeight,
              );
            }
            _invalidateRowHeightsOnWidthChange(delegate, effectiveColumns);
            _rowMetrics = AutoRowMetrics(
              delegate,
              generation: _rowHeightGeneration,
            );
          } else {
            _resetRowHeightTracking();
            _rowMetrics = FixedRowMetrics(effectiveRowHeight);
          }

          return DataGridInherited<T>(
            controller: widget.controller,
            scrollController: _scrollController,
            state: state,
            displayRows: displayRows,
            effectiveColumns: effectiveColumns,
            rowsById: _rowsByIdView,
            gridFocusNode: _gridFocusNode,
            child: Focus(
              autofocus: true,
              focusNode: _gridFocusNode,
              onKeyEvent: _handleKeyEvent,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final paginationHeight =
                      (widget.showPagination && state.pagination.enabled)
                      ? 56.0
                      : 0.0;
                  final hasFilterableColumns = state.columns.any(
                    (col) => col.filterable && col.visible,
                  );
                  final filterRowHeight = hasFilterableColumns
                      ? _themeData.dimensions.filterRowHeight
                      : 0.0;
                  final availableHeight =
                      constraints.maxHeight -
                      effectiveHeaderHeight -
                      filterRowHeight -
                      paginationHeight;

                  final double bodyHeight;

                  final contentHeight = _rowMetrics.offsetOf(rowCount);
                  if (state.pagination.enabled &&
                      state.displayOrder.isNotEmpty) {
                    // Auto row-height can't know an unmeasured page's real
                    // height without pre-measuring it (which would defeat
                    // virtualization), so this falls back to the estimate —
                    // the body itself stays fully virtualized regardless.
                    final approxRowHeightForPagination =
                        autoRowHeight?.estimatedHeight ?? effectiveRowHeight;
                    final requiredHeight =
                        state.pagination.pageSize *
                        approxRowHeightForPagination;
                    bodyHeight = requiredHeight <= availableHeight
                        ? requiredHeight
                        : availableHeight;
                  } else {
                    bodyHeight = contentHeight < availableHeight
                        ? contentHeight
                        : availableHeight;
                  }

                  final Widget bodyChild = CustomLayoutGridBody<T>(
                    rowMetrics: _rowMetrics,
                    cacheExtent: widget.cacheExtent,
                    autoRowHeight: autoRowHeight,
                  );

                  final bodyWidget = SizedBox(
                    height: bodyHeight,
                    child: bodyChild,
                  );

                  final totalColumnWidth = effectiveColumns
                      .where((col) => col.visible)
                      .fold<double>(0.0, (sum, col) => sum + col.width);
                  final bodyWidth = totalColumnWidth < constraints.maxWidth
                      ? totalColumnWidth
                      : constraints.maxWidth;

                  _viewportHeight = bodyHeight;
                  _viewportWidth = bodyWidth;

                  return Semantics(
                    label:
                        'Data grid with $rowCount rows and $columnCount columns',
                    child: SizedBox(
                      width: bodyWidth,
                      child: Stack(
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DataGridHeader<T>(
                                defaultFilterWidget: _filterWidget,
                                headerHeight: effectiveHeaderHeight,
                                autoHeaderHeight: autoHeaderHeight,
                                onHeightChanged: autoHeaderHeight != null
                                    ? _onHeaderHeightChanged
                                    : null,
                              ),
                              bodyWidget,
                              if (widget.showPagination &&
                                  state.pagination.enabled)
                                widget.paginationBuilder != null
                                    ? widget.paginationBuilder!(context, state)
                                    : DataGridPagination<T>(),
                            ],
                          ),
                          DataGridLoadingScope<T>(
                            loadingOverlayBuilder: widget.loadingOverlayBuilder,
                            backdropColor: widget.loadingBackdropColor,
                            indicatorColor: widget.loadingIndicatorColor,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
