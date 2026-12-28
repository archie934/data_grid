## 0.4.0 - 2026-12-28

* Auto row height (`DataGrid.autoRowHeight` / `AutoRowHeight`) is now marked **experimental**. It works, but it's slower to scroll than a fixed row height, especially in debug builds, and its API and behavior may change in a minor release.
* **BREAKING**: the controller's operations moved to sub-controllers, and the old root methods were removed: `controller.data`, `.columns`, `.selection`, `.editing`, `.sorting`, `.filtering`, `.paging`, `.grouping`. Renamed on the way: `sortColumn` → `sorting.sort`, `filterColumn` → `filtering.filter`, `clearFilter` → `filtering.clear`, `enablePagination` → `paging.enable`, `setServerSidePagination` → `paging.setServerSide`, `expandAllGroups` → `grouping.expandAll`, `collapseAllGroups` → `grouping.collapseAll`, `toggleGroupExpansion` → `grouping.toggleExpansion`. Each method dispatches the same event as before, so behavior is unchanged. See README's Migration Guide (v0.3 → v0.4).
* **BREAKING**: removed `selection$`, `sort$`, `filter$` and `group$`. Use `controller.selection.state$`, `sorting.state$`, `filtering.state$` and `grouping.state$`.
* **BREAKING**: removed the no-op `filterDebounce` parameter of `DataGridController` and `DefaultFilterDelegate`, and `DefaultFilterWidget.debounce`.
* **BREAKING**: `RowHeightDelegate` has new `invalidateRow(rowId)` and `invalidateAll()` methods, which custom delegates must implement. They mark one row, or every row, unmeasured so the next layout measures it again, keeping the current height until then.
* **BREAKING** (visual): with `autoRowHeight`, the built-in text cell (columns without a `cellWidget`) now wraps, so the row grows to fit long text, clipped at `AutoRowHeight.maxHeight`. Before, it was always one line with an ellipsis, so auto row height couldn't size it beyond one line. Fixed row height still shows one line with an ellipsis.
* **BREAKING**: `DataGridStateScope` is now an `InheritedModel<Object>` (aspects are `DataGridAspect`s or custom state types). `context.dataGridState<T>({...})` is unchanged; only subclasses and direct `InheritedModel.inheritFrom` calls are affected.
* Added custom state: `GridStateExtension`, `DataGridController(stateExtensions: [...])`, `controller.ext<E>()` / `extension$<E>()`, `DataGridState.withExtension` / `ext<E>()`, and `context.dataGridExtension<T, E>()`, which rebuilds only when that extension changes. See README's "Custom state".
* `grid_events.dart` now also exports `EventContext` and the edit events, so custom events no longer need deep imports.
* **Fixed**: with `autoRowHeight`, a row now resizes to its new content after a cell edit is committed, after `data.updateCell`, and after `data.refreshCells`. Before, the row kept the height measured before the change until it was rebuilt for another reason.
* **Fixed**: with `autoRowHeight`, rows are measured again when a visible column's width changes or a column is shown or hidden, so wrapped content fits its new width. During a resize drag this waits until the width has stopped changing for 150ms, so the rows are re-measured once, after the drag.
* **Performance**: with `autoRowHeight`, measuring rows ahead of the viewport is much cheaper and no longer keeps the UI busy. It starts after 300ms of idle scrolling (was 150ms) and spaces batches 80ms apart instead of running one every frame. Its cells are content-only, with no stream subscriptions, gestures or decoration, and a batch is built once. Batches that only measure off-screen rows no longer relayout the visible cells.
* **Performance**: `DataGrid` no longer creates a new state stream on every rebuild, which made it resubscribe and build the grid a second time whenever its parent rebuilt.
* **Fixed**: grid keyboard shortcuts (Enter to edit, arrows, Ctrl+A/C, Escape) no longer fire while focus is in a widget inside the grid, such as a filter field. Pressing Enter in a filter field now submits the filter instead of starting a cell edit.
* Internal: the state slices live in their own files (still exported from `grid_state.dart`), change detection is a single table in `state_diff.dart`, the event loop moved into an internal pipeline, and the filter → sort → paginate recompute that was copied across the data, filter, sort and pagination events is shared.

## 0.3.1 - 2026-12-28

* Fixed static analysis and formatting issues reported by pub.dev (code formatted with the current `dart format`, null-aware collection element in `grid_display_rows.dart`). No behavior changes.

## 0.3.0 - 2026-12-28

* **Behavior change**: the default filter field no longer filters while you type. Press the search button or Enter to apply; emptying the field clears the filter immediately, and the clear button appears once a filter is applied. `DefaultFilterWidget.debounce` is deprecated and has no effect.
* Filters are no longer debounced in `DefaultFilterDelegate`. `DataGridController.filterDebounce` and `DefaultFilterDelegate.filterDebounce` are deprecated and ignored.
* **Fixed**: a filter could be silently lost. The filter delegate's debounce cancelled earlier calls without completing their futures, so a sort (which also runs the filter delegate) started while a filter was pending dropped that filter.

## 0.2.0 - 2026-11-22

* Added `AutoRowHeight` and `DataGrid.autoRowHeight` — rows measure their content and size themselves between `minHeight`/`maxHeight`, with offsets indexed by a swappable `RowHeightDelegate` (default `IndexedRowHeightDelegate`, Fenwick-tree-backed). Rows near the viewport are measured ahead in the background while scrolling is idle (`measureAheadExtent`).
* Added multi-level (nested) row grouping. **Behavior change:** `GroupByColumnEvent` / `controller.groupByColumn` now appends the column as the innermost level instead of replacing the existing grouping; pass `replace: true` for the old behavior (see README Migration Guide).
* Added `SetGroupedColumnsEvent` / `controller.setGroupedColumns`, `ExpandAllGroupsEvent` / `controller.expandAllGroups`, `CollapseAllGroupsEvent` / `controller.collapseAllGroups`
* `UngroupColumnEvent` on an outer level moves deeper levels up and prunes that level's expansion keys
* `GridGroupHeaderRow` gained `depth` and `subgroupCount`; outer group bands show their subgroup count and are indented by the new `DataGridPadding.groupIndentWidth` (default `20`)
* Header context menu shows **Add to Grouping** when another column is already grouped
* Added headless usage support: `DataGridController` can drive a fully custom UI, or no UI, without the `DataGrid` widget. See the new README "Headless Usage" section.
* Added controller methods for events that previously needed `addEvent`: `sortColumn` (`SortEvent`), `filterColumn`/`clearFilter` (`FilterEvent`/`ClearFilterEvent`), `selectRow`/`selectRowsRange`/`selectAllRows`/`clearSelection` (`SelectRowEvent`/`SelectRowsRangeEvent`/`SelectAllRowsEvent`/`ClearSelectionEvent`), `focusCell`/`shiftSelectCell`/`toggleCellInSelection`/`clearCellSelection`/`navigateCell`/`copyCells` (`FocusCellEvent`/`ShiftSelectCellEvent`/`ToggleCellInSelectionEvent`/`ClearCellSelectionEvent`/`NavigateCellEvent`/`CopyCellsEvent`), `resizeColumn`/`reorderColumn` (`ColumnResizeEvent`/`ColumnReorderEvent`)
* `package:flutter_data_grid/data_grid.dart` now exports `SortDirection`, `FilterOperator` and `SelectionMode`; separate `models/enums/...` imports are no longer needed

## 0.1.0 - 2026-11-21

* **Breaking**: migrated from the in-SDK `package:flutter/material.dart` (deprecated in Flutter 3.50) to the standalone [`material_ui`](https://pub.dev/packages/material_ui) package. Apps must build their `MaterialApp`/`Scaffold`/`Theme` from `material_ui` as well — the two libraries' types are distinct, so an old-library `MaterialApp` doesn't satisfy the grid's `Material`/`MaterialLocalizations` lookups. The public API is otherwise unchanged. See README's Migration Guide (v0.0.25 → v0.1.0).
* **Breaking**: now requires Flutter 3.47+ / Dart 3.13+
* Upgraded Freezed to 4.x and regenerated `grid_state.freezed.dart` — the 3.x output emits `required final` constructor parameters, which Dart 3.14 rejects
* Developed and tested against Flutter 3.50.1 / Dart 3.14.0

## 0.0.25 - 2026-08-30

* Added `AutoHeaderHeight` and `DataGrid.autoHeaderHeight` — the header row measures its content and sizes itself between `minHeight`/`maxHeight` instead of using the fixed `headerHeight`. Header cells are laid out loose once to find the tallest, then tight at that height; the result is memoized on the constraint width and `TextScaler`. Data rows remain a fixed `rowHeight`.
* Added `RefreshCellsEvent` and `DataGridController.refreshCells({rowIds, columnIds})` — asks cells to re-read their value without emitting any state. For rows mutated by application code rather than through `updateCell`/an inline edit, and for columns with no `valueAccessor` whose `cellWidget` reads fields straight off `CellScope.row`. Adds `CellValueChangeSource.refresh` and `CellValueChange.affectsRow`/`forcesRefresh`.
* Now exports `SortDelegate` and `FilterDelegate` so custom sort/filter strategies can be implemented without importing package internals
* **Fixed**: a column whose value derives from another column showed a stale value after an edit until something unrelated rebuilt it (selecting the row, scrolling it out of view and back). A `cellValueSetter` mutates the whole row — the example's Quantity setter calls `row.updateTotal()`, which the Total column reads — but only the *edited* cell was notified. Cell notification is now row-scoped, and each cell re-runs its own `valueAccessor` and rebuilds only if the value it renders actually changed, so an edit still costs one cell rebuild in the common case.
* **Fixed**: switching `SelectionMode` to `multiple` changed the header's height. The auto-generated selection column rendered a `SizedBox.expand`, which filled the loose measurement pass and reported `AutoHeaderHeight.maxHeight` as the header's content height.
* **Fixed**: non-sortable columns rendered a tap handler, ripple and `Semantics(button: true)` in the header even though the sort delegate ignored them; non-resizable columns still rendered a drag handle. Both now respect `DataGridColumn.sortable`/`resizable`.
* **Performance**: dragging the vertical scrollbar thumb on a large grid was far more expensive than wheel scrolling. Over 100k rows, ~2px of thumb travel is ~390 rows, so every drag frame lands on a row window sharing nothing with the previous one — no cell key matched, and the whole viewport was destroyed and re-inflated (new `State` objects, `RenderObject`s and gesture recognizers) every frame, cache-extent buffer included. Such frames now skip the buffer, which cannot prefetch anything across a discontinuity, and key cells by viewport slot so Flutter updates the existing elements instead. Measured over 20 jump frames on 100k×6: cell builds 3720 → 1560, element inflations 3720 → **0**. Continuous scrolling is unchanged.
* **Performance**: any state emission rebuilt every visible cell, even when nothing the cells depend on had changed. `DataGridState.columns`/`rowsById`/`displayOrder` are Freezed collection getters, and Freezed re-wraps the backing collection in a fresh `EqualUnmodifiable*View` on *every access* — so `identical(state.rowsById, state.rowsById)` is `false` and every identity-based reuse check downstream silently always fired. These views are now latched once per build and passed down, and `computeDisplayRows`/`effectiveColumns`/the pinned-unpinned column split are memoized on their inputs. A no-op emission now rebuilds **zero** cells (was the full viewport); selecting a row in a 100×40 grid costs 5 cell rebuilds instead of 70.
* **Performance**: the state stream's `distinct` no longer falls through to Freezed's generated `==`, which deep-compares every row via `DeepCollectionEquality` on each emission
* **Performance**: header cells no longer rebuild on hover or during a column-resize drag — the resize handle is its own widget, so its hover/drag state no longer invalidates the title text, sort icon and container decoration. The header row's callbacks are method tear-offs rather than closure literals, and the header row instance is cached so an unrelated state emission short-circuits the whole subtree.
* **Performance**: the quadrants no longer force a relayout on every build, rebind their scroll listeners per build, or allocate typed arrays per layout pass
* Example app: the column-visibility menu's `.distinct()` compared lists by identity and so never filtered anything, rebuilding the menu and every checkbox on each state emission

## 0.0.24 - 2026-08-22

* Added row grouping: group by a column's value with collapsible, full-width group header bands (`GroupByColumnEvent`, `UngroupColumnEvent`, `ToggleGroupExpansionEvent`, `controller.groupByColumn`/`ungroupColumn`/`toggleGroupExpansion`). v1 supports a single active grouped column. Groups default to **collapsed**.
* Added a header right-click context menu (suppressing the browser's native menu on web): Sort Ascending/Descending/Clear Sort, Group by This Column/Remove Grouping, Pin Column/Unpin Column, Hide Column
* Added `SetColumnVisibilityEvent`/`controller.setColumnVisibility` and `SetColumnPinnedEvent`/`controller.setColumnPinned`
* Added `DataGridColumn.groupable` flag to opt a column out of the "Group by This Column" menu item
* **Fixed**: keyboard cell navigation (`NavigateCellEvent`) and `CopyCellsEvent` indexed into raw row-insertion order (`displayOrder`), which is wrong once grouping is active — group header bands aren't real rows and rows in a collapsed group aren't on screen. Navigation now walks the same grouping-aware visual row order the grid renders.
* **Known issue**: copied cell/row order still doesn't fully match the on-screen grouped order in all cases — see README
* Example app: added a column-visibility toggle button (`MenuAnchor`-based checklist that stays open across multiple toggles)

## 0.0.23 - 2026-06-27

* Added GitHub Pages live demo: https://archie934.github.io/data_grid/ (100k-row WebAssembly build)
* Added GitHub Actions workflow to auto-deploy example to GitHub Pages on push to main

## 0.0.22 - 2026-05-19

* Docs: Added dartdoc for `CellValueChange` and `CellValueChangeSource`
* Fixed lint in `grid_body_scroll_mixin` (curly braces in flow control) for full pub.dev static analysis score
* Updated dependencies: `collection` ^1.19.1, `freezed` / `freezed_annotation` ^3.1.0, `build_runner` ^2.15.0, `mockito` ^5.6.4

## 0.0.21 - 2026-05-19

* **Performance**: `updateCell` and `commitCellEdit` no longer copy the entire `rowsById` map — single-cell updates are O(1) regardless of row count
* **Performance**: Cell-only updates skip body/quadrant rebuilds; only the affected visible cell refreshes via a targeted notification
* Added `CellValueChange`, `CellValueChangeSource`, and `DataGridController.cellValueChanges` for subscribing to persisted cell value updates
* **Note**: `updateCell` mutates row objects in place; `rowsById` and `DataGridState` references may be unchanged after a cell edit (listen to `cellValueChanges` or read row data directly)

## 0.0.20 - 2026-03-15

* **Breaking**: Removed `SelectionMode.single` — selection modes are now `none` and `multiple` only
* **Breaking**: `SelectionState.initial()` now defaults to `SelectionMode.none` (was `single`)
* **Breaking**: `enableMultiSelect(false)` now sets `SelectionMode.none` (was `single`)
* Added cell selection: `FocusCellEvent`, `ShiftSelectCellEvent`, `ToggleCellInSelectionEvent`, `ClearCellSelectionEvent`, `SetFocusedCellsEvent`, `NavigateCellEvent`
* Added `CopyCellsEvent` — copies focused cells to clipboard as CSV; also triggered by Ctrl+C / Cmd+C
* Added right-click drag-to-select rectangle over the grid body
* Refactored `CustomLayoutGridBody` into three focused part files: `grid_body_scroll_mixin.dart` and `grid_body_drag_select_mixin.dart`

## 0.0.19 - 2026-03-15

* Pub points changes

## 0.0.18 - 2026-03-14

* Updated README to remove all references to the removed `TwoDimensionalScrollView` renderer

## 0.0.17 - 2026-03-14

* **Breaking**: Removed `DataGridRendererType` enum and `renderer` parameter from `DataGrid` — only the `CustomMultiChildLayout` renderer is now supported
* **Breaking**: Removed `DataGridBody`, `DataGridScrollView`, and all `TwoDimensionalScrollView`-based viewport classes (`DataGridViewport`, `RenderDataGridViewport`, `DataGridChildDelegate`, `DataGridVicinity`)
* Fixed scrollbar drag throwing when a track-tap `animateTo` and a simultaneous drag `jumpTo` conflicted — `ExternalScrollPosition.animateTo` now resolves instantly via `syncPixels` instead of starting a `DrivenScrollActivity`

## 0.0.16 - 2026-03-14

* Fixed `CustomLayoutGridBody` touchpad and pointer device scrolling compatibility
* Added trackpad two-finger scroll support via `PointerPanZoom` events
* Added ballistic (momentum) scrolling with `ClampingScrollSimulation` on gesture end
* Added axis locking to prevent unintentional cross-axis scroll during imprecise gestures
* Fixed mouse drag-to-scroll (was silently ignored)
* Fixed ballistic animation stopping cleanly at scroll boundaries instead of overshooting

## 0.0.14 - 2026-02-23

* Added `DataGridRendererType` enum with `twoDimensional` and `customLayout` rendering strategies
* Added `renderer` parameter to `DataGrid` widget to choose between rendering strategies
* Added `CustomLayoutGridBody` — an alternative renderer using `CustomMultiChildLayout` with pointer-based scrolling, giving full control over scroll behaviour and per-axis rebuild optimisation
* Refactored custom layout into focused widgets: `GridUnpinnedQuadrant`, `GridPinnedQuadrant`, `GridCell`, `OffsetScrollbar`, `ExternalScrollPosition`, and `GridLayoutDelegate`
* Changed default `cacheExtent` from 2000.0 to 1000.0

## 0.0.13 - 2026-02-22

* Docs: Added dartdoc comments to all public API members for improved pub.dev documentation score
* Docs: Documented all event classes, state models, controller methods, and widget properties

## 0.0.12 - 2026-02-22

* **Breaking**: Removed `ViewportState` from `DataGridState` — Flutter's `TwoDimensionalScrollView` handles viewport tracking internally
* **Breaking**: Removed `ViewportDelegate`, `DefaultViewportDelegate`, and `ViewportCalculator`
* **Breaking**: Removed `ScrollEvent` and `ViewportResizeEvent`
* **Breaking**: Removed `FilterRenderer`, `RowRenderer`, and `RenderContext` — replaced by `filterWidget` + `FilterScope`
* Performance: Cells now use stream-scoped subscriptions instead of `InheritedModel` — only affected cells rebuild on selection/edit changes
* Performance: Loading overlay wrapped in `DataGridLoadingScope` to avoid unrelated rebuilds
* Added `FilterScope` inherited widget and `DefaultFilterWidget` for const-friendly filter rendering
* Moved filter widgets to `widgets/filters/` directory

## 0.0.11 - 2026-02-21

* Performance: Converted `DataGridCell` from `StatelessWidget` to `StatefulWidget` with content caching — cell renderers are only re-called when the row data, column, or selection state for that specific cell changes; unrelated state changes reuse the cached widget
* Performance: Replaced `GestureDetector` + `DecoratedBox` per cell with a single custom `RenderObject` (`_CellContainer`) — decoration changes are a `markNeedsPaint()` only, gesture callback updates are pointer swaps with zero framework cost
* Performance: Isolated `InheritedModel` dependencies in cells using `Builder` pattern — cell element has no inherited dependencies, only the inner `Builder` subscribes
* Performance: Cell content cache uses `identical()` row reference comparison and `valueAccessor` value comparison for accurate invalidation
* Fixed: Cell value not updating after edit commit due to row equality comparison missing actual data changes

## 0.0.10 - 2026-02-19

* Fixed: Pagination not re-rendering when rows are deleted — `totalItems` and `currentPage` are now updated in `DeleteRowEvent` and `DeleteRowsEvent`

## 0.0.9 - 2026-02-19

* Fix: Reduced rasterization thread overload during fast scrolling by isolating repaint-heavy subtrees, minimizing per-frame allocations, and preventing unnecessary rebuilds during scroll.
* Performance: Added targeted RepaintBoundary placements and tightened delegate rebuild logic to avoid per-cell subscriptions and costly per-frame work.

## 0.0.8

* Performance: Cell editing now only commits on Enter/focus loss instead of every keystroke
* Fixed: Scroll controller attachment error when changing page size
* Fixed: Keyboard handling in cell editor (Enter commits, Escape cancels)
* Improved: Consistent widget tree structure prevents scroll view conflicts during rebuilds
* Example: Added Actions column with delete button
* Example: Refactored into organized file structure (models, config, renderers)

## 0.0.7

* Fixed: Selection checkbox column now always pinned in multi-selection mode
* Fixed: Body viewport now invalidates column cache when columns change
* Fixed checkbox column alignment issue when switching selection modes

## 0.0.6

* Performance: Replaced AnimatedBuilder in header/filter rows with custom RenderObject (`RenderDataGridHeader`)
* Header and filter rows now use `markNeedsPaint()` on scroll instead of widget rebuilds
* Eliminated widget rebuilds during horizontal scrolling for smoother performance
* Added `DataGridHeaderViewport` widget for efficient header/filter rendering
* Added 8 new tests for header viewport with pinned/unpinned columns
* Fixed README image path
* Updated test count to 128 passing tests

## 0.0.5

* Performance: Refactored DataGridCell from StatefulWidget to StatelessWidget (StatefulWidget only used during editing)
* Performance: Removed nested StreamBuilders from cells - now using direct state access
* Performance: Added column caching in viewport renderer to avoid recalculating pinned/unpinned columns on every layout
* Performance: Added RepaintBoundary to grid body
* Performance: Removed scroll debounce timer from GridScrollController
* Added `cacheExtent` parameter to DataGrid for controlling pre-rendered content
* Added smooth scroll physics for better horizontal scrolling momentum
* Simplified DataGridCheckboxCell by removing StreamBuilder
* Removed unused `rowRenderer` parameter from DataGrid
* Removed unused `default_row_renderer.dart` file
* Fixed conditional updateRenderObject to avoid unnecessary updates
* Fixed scroll handling - viewport now handles scroll internally via ViewportOffset

## 0.0.4

* Removed unnecessary import in data_grid_controller.dart

## 0.0.3

* Added pagination support with client-side and server-side modes
* New `DataGridPagination` widget with page navigation and page size selector
* Pagination controller methods: `enablePagination()`, `setServerSidePagination()`, `setPage()`, `setPageSize()`, `nextPage()`, `previousPage()`, `firstPage()`, `lastPage()`
* Server-side pagination with `onLoadPage` and `onGetTotalCount` callbacks
* Loading overlay during async operations
* New `SetTotalItemsEvent` for server-side pagination total count

## 0.0.2

* Updated dependencies to latest versions
* Added dartdoc documentation to public API
* Added topics for pub.dev discoverability
* Fixed example directory structure
* Migrated to freezed v3

## 0.0.1

* Initial release
* High-performance virtualized data grid with support for 100k+ rows
* Core features:
  * Column management (resize, pin, hide/show)
  * Multi-column sorting with isolate support for large datasets
  * Column filtering with multiple operators
  * Row selection (none/single/multiple modes)
  * Inline cell editing with validation
  * Keyboard navigation
  * Fully customizable theming
  * Event-driven architecture with interceptors
* Performance optimizations:
  * Viewport virtualization for 60fps scrolling
  * Background isolate processing for sort/filter operations
  * Debounced operations
