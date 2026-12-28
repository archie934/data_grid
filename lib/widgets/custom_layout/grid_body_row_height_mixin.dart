part of 'custom_layout_grid_body.dart';

/// Auto-row-height measurement batching and scroll-anchor correction.
///
/// Individual cells report measured heights (via [GridLayoutDelegate]'s
/// [RowHeightMeasurement] hook) as they're laid out; this mixin batches every
/// report from a single frame and applies them together in one post-frame
/// callback — so a fling that reveals 20 new rows produces one patch to the
/// [RowHeightDelegate] and one scroll-offset correction, not 20.
///
/// The correction itself is the standard fix for the "dynamic-extent
/// virtualized list" jump problem: rows whose content-space offset was above
/// the current viewport top get their height delta summed and applied as a
/// single [_vOffset] adjustment, so on-screen content doesn't visibly jump.
/// Rows at or below the viewport are left to reflow (expected — the same way
/// a web page reflows when an image loads).
///
/// Notifying quadrants after a patch is dispatched via [_rowHeightVersion],
/// a targeted [ValueNotifier] each quadrant listens to directly and reacts
/// to with its own local `setState` — never via a `setState` on
/// [CustomLayoutGridBody] itself. That keeps this path consistent with the
/// two-layer scroll trick (see AGENTS.md): most frames still touch no widget
/// tree at all, and even a frame that does needs a patch only rebuilds the
/// quadrants that are actually listening, not the whole grid body.
mixin _GridBodyRowHeightMixin<T extends DataGridRow>
    on State<CustomLayoutGridBody<T>>, _GridBodyScrollMixin<T> {
  final Map<int, double> _pendingRowMeasurements = {};
  bool _rowMeasurementScheduled = false;

  /// Rows in the pending batch that a quadrant laid out (loose, to measure
  /// them), as opposed to rows measured only by [OffstageRowMeasurer].
  final Set<int> _pendingQuadrantRows = {};

  /// Bumped once per applied measurement batch (auto mode only). Quadrants
  /// listen directly and do their own local setState + cell/band-list
  /// rebuild — this never triggers [CustomLayoutGridBody]'s `build()`.
  final ValueNotifier<int> _rowHeightVersion = ValueNotifier(0);

  void _rowHeightMixinDispose() => _rowHeightVersion.dispose();

  /// Auto row height was toggled, reconfigured or its delegate replaced
  /// (the metrics differ — see [AutoRowMetrics.generation]): drop everything
  /// tied to the previous setup. Pending measurements were taken under the
  /// old settings, and the cached hook still points at the old delegate.
  void _rowHeightDidUpdateWidget(CustomLayoutGridBody<T> oldWidget) {
    if (oldWidget.rowMetrics == widget.rowMetrics) return;
    _pendingRowMeasurements.clear();
    _pendingQuadrantRows.clear();
    _cachedRowHeightMeasurement = null;
    _cachedOffstageMeasurement = null;
  }

  /// Exposed to quadrants only when auto mode is active — mirrors
  /// [_buildRowHeightMeasurement]'s null-when-disabled pattern.
  ValueNotifier<int>? get _rowHeightVersionOrNull =>
      widget.autoRowHeight != null ? _rowHeightVersion : null;

  RowHeightMeasurement? _cachedRowHeightMeasurement;

  /// Returns the [RowHeightMeasurement] hook for the quadrants, or `null` when
  /// auto row-height isn't enabled.
  ///
  /// Memoized on the delegate and clamp: `GridLayoutDelegate.shouldRelayout`
  /// compares the hook by identity, so a fresh instance per build would force
  /// every quadrant to relayout on every build.
  RowHeightMeasurement? _buildRowHeightMeasurement(RowMetrics rowMetrics) {
    final autoRowHeight = widget.autoRowHeight;
    if (autoRowHeight == null || rowMetrics is! AutoRowMetrics) {
      return _cachedRowHeightMeasurement = null;
    }

    final cached = _cachedRowHeightMeasurement;
    if (cached != null &&
        identical(cached.delegate, rowMetrics.delegate) &&
        cached.maxHeightClamp == autoRowHeight.maxHeight) {
      return cached;
    }
    return _cachedRowHeightMeasurement = RowHeightMeasurement(
      delegate: rowMetrics.delegate,
      maxHeightClamp: autoRowHeight.maxHeight,
      onMeasured: _onRowMeasured,
    );
  }

  RowHeightMeasurement? _cachedOffstageMeasurement;

  /// The [OffstageRowMeasurer]'s hook: the same as the quadrants' one, but
  /// its reports don't mark rows as laid out by a quadrant. See
  /// [_applyPendingRowMeasurements].
  RowHeightMeasurement _buildOffstageMeasurement(RowHeightMeasurement forGrid) {
    final cached = _cachedOffstageMeasurement;
    if (cached != null &&
        identical(cached.delegate, forGrid.delegate) &&
        cached.maxHeightClamp == forGrid.maxHeightClamp) {
      return cached;
    }
    return _cachedOffstageMeasurement = RowHeightMeasurement(
      delegate: forGrid.delegate,
      maxHeightClamp: forGrid.maxHeightClamp,
      onMeasured: _onRowMeasuredOffstage,
    );
  }

  final Set<double> _pendingRemeasureRowIds = {};
  bool _remeasureScheduled = false;

  /// Passed to cells through [RowRemeasureScope], or `null` while auto row
  /// height is off. Must stay a stable tear-off.
  void Function(double rowId)? get _requestRemeasureOrNull =>
      widget.autoRowHeight != null ? _requestRowRemeasure : null;

  /// A cell's content changed and its row may need a different height.
  ///
  /// Requests are collected and applied in a transient frame callback, at the
  /// start of the next frame, before build. By then the stream deliveries
  /// that triggered them (edit end, value changes) have all run, so the
  /// cells already hold their new content. Bumping [_rowHeightVersion] there
  /// makes the quadrants relayout in that same frame and measure the row
  /// loosely, so the new height lands with no extra frame at the old height.
  void _requestRowRemeasure(double rowId) {
    _pendingRemeasureRowIds.add(rowId);
    if (_remeasureScheduled) return;
    _remeasureScheduled = true;
    SchedulerBinding.instance.scheduleFrameCallback(
      (_) => _flushRowRemeasure(),
    );
  }

  void _flushRowRemeasure() {
    _remeasureScheduled = false;
    if (_pendingRemeasureRowIds.isEmpty) return;
    final rowIds = _pendingRemeasureRowIds.toList();
    _pendingRemeasureRowIds.clear();

    if (!mounted) return;
    final rowMetrics = widget.rowMetrics;
    if (widget.autoRowHeight == null || rowMetrics is! AutoRowMetrics) return;

    // A row still showing an editor would be measured at the editor's
    // height. The cell asks again when the edit ends.
    final editingCellId = context
        .dataGridController<T>()
        ?.state
        .edit
        .editingCellId;
    final editingRowId = editingCellId == null
        ? null
        : parseCellId(editingCellId).$1;

    var invalidated = false;
    for (final rowId in rowIds) {
      if (rowId == editingRowId) continue;
      rowMetrics.delegate.invalidateRow(rowId);
      invalidated = true;
    }
    // The quadrants only relayout when rowMetricsVersion changes; the
    // measurement then comes back through _onRowMeasured as usual.
    if (invalidated) _rowHeightVersion.value++;
  }

  void _onRowMeasured(int row, double measuredHeight) {
    _pendingQuadrantRows.add(row);
    _onRowMeasuredOffstage(row, measuredHeight);
  }

  void _onRowMeasuredOffstage(int row, double measuredHeight) {
    final current = _pendingRowMeasurements[row];
    if (current == null || measuredHeight > current) {
      _pendingRowMeasurements[row] = measuredHeight;
    }
    if (!_rowMeasurementScheduled) {
      _rowMeasurementScheduled = true;
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => _applyPendingRowMeasurements(),
      );
    }
  }

  void _applyPendingRowMeasurements() {
    _rowMeasurementScheduled = false;
    if (_pendingRowMeasurements.isEmpty) return;

    final entries = _pendingRowMeasurements.entries.toList();
    _pendingRowMeasurements.clear();
    final quadrantRows = _pendingQuadrantRows.toList();
    _pendingQuadrantRows.clear();

    if (!mounted) return;
    final autoRowHeight = widget.autoRowHeight;
    final rowMetrics = widget.rowMetrics;
    if (autoRowHeight == null || rowMetrics is! AutoRowMetrics) return;

    final delegate = rowMetrics.delegate;
    final vScroll = _vOffset.value;
    double deltaAboveViewport = 0;
    bool anyChanged = false;
    bool anyQuadrantRowChanged = false;

    for (final entry in entries) {
      final row = entry.key;
      final clamped = entry.value.clamp(
        autoRowHeight.minHeight,
        autoRowHeight.maxHeight,
      );
      final preOffset = delegate.offsetOf(row);
      final preHeight = delegate.heightOf(row);
      if (!delegate.reportMeasured(row, clamped)) continue;

      anyChanged = true;
      if (quadrantRows.contains(row)) anyQuadrantRowChanged = true;
      if (preOffset < vScroll) {
        deltaAboveViewport += clamped - preHeight;
      }
    }

    if (!anyChanged) {
      // Every reported row was laid out loose to be measured, so its cells
      // are still at their natural sizes (shorter than the row, or 0 for an
      // empty cell). Relayout once so they go back to tight row-height
      // constraints. Skipped if the delegate didn't flag them, since they'd
      // only be measured loose again.
      // Rows measured only offstage were never laid out loose on screen.
      if (quadrantRows.any(delegate.isMeasured)) {
        _rowHeightVersion.value++;
      }
      return;
    }

    if (deltaAboveViewport != 0) {
      _vOffset.value = (_vOffset.value + deltaAboveViewport).clamp(
        0.0,
        double.infinity,
      );
    }

    // Refresh _maxVScroll/scrollbar dimensions from the freshly-patched
    // delegate without re-running CustomLayoutGridBody's LayoutBuilder.
    final wasVScrollable = _maxVScroll > 0;
    _resyncScrollExtent(delegate.totalExtent);

    // Notify the quadrants, even on the full-rebuild path below: their
    // GridLayoutDelegate only relayouts when rowMetricsVersion changes (the
    // delegate and measurement hook keep their identity across a patch).
    //
    // Skipped when only offstage-measured rows changed. Those rows weren't
    // built by a quadrant: a quadrant lays out every unmeasured row it builds
    // and reports it, so it would be in quadrantRows. So they sit outside
    // every built range. Rows below it don't move anything built. Rows above
    // it shift the built rows, but the anchor correction above moves _vOffset
    // by the same amount, and that relayouts the quadrants through their
    // relayout listenable anyway. Measure-ahead runs one batch per frame
    // while idle, so this saves a full relayout of both quadrants per batch.
    if (anyQuadrantRowChanged || quadrantRows.any(delegate.isMeasured)) {
      _rowHeightVersion.value++;
    }

    if ((_maxVScroll > 0) != wasVScrollable) {
      // The vertical scrollbar's presence in the widget tree is gated on
      // `_maxVScroll > 0` inside CustomLayoutGridBody.build() (a conditional
      // Positioned child, not something a relayout listener can toggle) — so
      // this is the one case that still needs a full body rebuild. It only
      // fires when total content height crosses the viewport-height
      // threshold, not on every corrective frame, so it isn't a fling-jank
      // contributor.
      setState(() {});
    }
  }
}
