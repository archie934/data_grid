import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_data_grid/delegates/row_height_delegate.dart';
import 'package:flutter_data_grid/widgets/custom_layout/row_metrics.dart';

/// The exact formula every quadrant used inline before [RowMetrics] existed.
/// Kept here, independent of [FixedRowMetrics], as the ground truth
/// [FixedRowMetrics.visibleRowRange] must reproduce bit-for-bit.
VisibleRowRange _legacyVisibleRowRange({
  required double rowHeight,
  required double scrollOffset,
  required double viewportExtent,
  required double cacheExtent,
  required int rowCount,
}) {
  final effectiveCacheExtent = kDebugMode
      ? cacheExtent.clamp(0.0, 500.0)
      : cacheExtent;

  final firstVisibleRow = (scrollOffset / rowHeight).floor().clamp(0, rowCount);
  final visibleRowCount = (viewportExtent / rowHeight).ceil() + 1;
  final lastVisibleRow = (firstVisibleRow + visibleRowCount).clamp(0, rowCount);
  final bufferRows = (effectiveCacheExtent / rowHeight).ceil();

  final firstRow = (firstVisibleRow - bufferRows).clamp(0, rowCount);
  final lastRow = (lastVisibleRow + bufferRows).clamp(0, rowCount);

  return VisibleRowRange(firstRow, lastRow);
}

void main() {
  group('FixedRowMetrics', () {
    test('heightOf returns the uniform row height for any index', () {
      const metrics = FixedRowMetrics(48.0);
      expect(metrics.heightOf(0), 48.0);
      expect(metrics.heightOf(999), 48.0);
    });

    test('offsetOf is row * rowHeight', () {
      const metrics = FixedRowMetrics(40.0);
      expect(metrics.offsetOf(0), 0.0);
      expect(metrics.offsetOf(5), 200.0);
      expect(metrics.offsetOf(1000), 40000.0);
    });

    test('indexAtOffset is the inverse of offsetOf (floor division)', () {
      const metrics = FixedRowMetrics(40.0);
      expect(metrics.indexAtOffset(0.0), 0);
      expect(metrics.indexAtOffset(39.9), 0);
      expect(metrics.indexAtOffset(40.0), 1);
      expect(metrics.indexAtOffset(200.0), 5);
    });

    test('== and hashCode are value-based on rowHeight', () {
      expect(const FixedRowMetrics(48.0), const FixedRowMetrics(48.0));
      expect(
        const FixedRowMetrics(48.0).hashCode,
        const FixedRowMetrics(48.0).hashCode,
      );
      expect(const FixedRowMetrics(48.0), isNot(const FixedRowMetrics(40.0)));
    });

    test('visibleRowRange matches the legacy inline formula bit-for-bit '
        'across a range of scroll positions, viewport sizes, cache extents '
        'and row heights', () {
      const rowHeights = [24.0, 36.0, 40.0, 48.0, 52.5];
      const viewportExtents = [0.0, 300.0, 600.0, 833.0];
      const cacheExtents = [0.0, 100.0, 250.0, 500.0, 1000.0];
      const rowCounts = [0, 1, 10, 100, 100000];

      for (final rowHeight in rowHeights) {
        final metrics = FixedRowMetrics(rowHeight);
        for (final viewportExtent in viewportExtents) {
          for (final cacheExtent in cacheExtents) {
            for (final rowCount in rowCounts) {
              // Sample scroll offsets across the full scrollable range,
              // including the exact top/bottom and odd fractional values.
              final maxOffset = (rowCount * rowHeight).clamp(
                0.0,
                double.infinity,
              );
              final scrollOffsets = <double>{
                0.0,
                1.0,
                rowHeight - 0.01,
                rowHeight,
                rowHeight + 0.01,
                maxOffset / 2,
                maxOffset,
              }..removeWhere((o) => o < 0 || o > maxOffset);

              for (final scrollOffset in scrollOffsets) {
                final actual = metrics.visibleRowRange(
                  scrollOffset: scrollOffset,
                  viewportExtent: viewportExtent,
                  cacheExtent: cacheExtent,
                  rowCount: rowCount,
                );
                final expected = _legacyVisibleRowRange(
                  rowHeight: rowHeight,
                  scrollOffset: scrollOffset,
                  viewportExtent: viewportExtent,
                  cacheExtent: cacheExtent,
                  rowCount: rowCount,
                );

                expect(
                  actual.firstRow,
                  expected.firstRow,
                  reason:
                      'firstRow mismatch for rowHeight=$rowHeight '
                      'viewportExtent=$viewportExtent '
                      'cacheExtent=$cacheExtent rowCount=$rowCount '
                      'scrollOffset=$scrollOffset',
                );
                expect(
                  actual.lastRow,
                  expected.lastRow,
                  reason:
                      'lastRow mismatch for rowHeight=$rowHeight '
                      'viewportExtent=$viewportExtent '
                      'cacheExtent=$cacheExtent rowCount=$rowCount '
                      'scrollOffset=$scrollOffset',
                );
              }
            }
          }
        }
      }
    });
  });

  group('IndexedRowHeightDelegate', () {
    test('measuring at the estimate still caches the row as measured', () {
      final delegate = IndexedRowHeightDelegate()
        ..rebuild([1, 2, 3], estimatedHeight: 48.0);

      expect(delegate.reportMeasured(1, 48.2), isFalse);
      expect(delegate.isMeasured(1), isTrue);
      expect(delegate.heightOf(1), 48.0);
      expect(delegate.totalExtent, 144.0);
    });

    test('changed measurement updates height and offsets', () {
      final delegate = IndexedRowHeightDelegate()
        ..rebuild([1, 2, 3], estimatedHeight: 48.0);

      expect(delegate.reportMeasured(0, 100.0), isTrue);
      expect(delegate.isMeasured(0), isTrue);
      expect(delegate.offsetOf(1), 100.0);
      expect(delegate.totalExtent, 196.0);
    });

    test('invalidateRow unflags the row and keeps its height', () {
      final delegate = IndexedRowHeightDelegate()
        ..rebuild([1, 2, 3], estimatedHeight: 48.0)
        ..reportMeasured(1, 100.0);

      delegate.invalidateRow(2);

      expect(delegate.isMeasured(1), isFalse);
      expect(delegate.heightOf(1), 100.0);
      expect(delegate.totalExtent, 196.0);

      // The cached height is dropped, so a rebuild doesn't restore it as
      // measured before the row is measured again.
      delegate.rebuild([3, 2, 1], estimatedHeight: 48.0);
      expect(delegate.isMeasured(1), isFalse);
      expect(delegate.heightOf(1), 48.0);

      // Unknown ids and group-band slots are ignored.
      delegate.invalidateRow(99);
      delegate.rebuild([null, 1], estimatedHeight: 48.0);
      delegate.invalidateRow(1);
      expect(delegate.isMeasured(0), isFalse);
    });

    test('invalidateAll unflags every row and keeps their heights', () {
      // Safe before the first rebuild.
      IndexedRowHeightDelegate().invalidateAll();

      final delegate = IndexedRowHeightDelegate()
        ..rebuild([1, 2, 3], estimatedHeight: 48.0)
        ..reportMeasured(0, 100.0)
        ..reportMeasured(2, 60.0);

      delegate.invalidateAll();

      for (var i = 0; i < 3; i++) {
        expect(delegate.isMeasured(i), isFalse);
      }
      expect(delegate.heightOf(0), 100.0);
      expect(delegate.heightOf(2), 60.0);
      expect(delegate.totalExtent, 208.0);

      // The cache is dropped too, so a rebuild falls back to the estimate.
      delegate.rebuild([3, 2, 1], estimatedHeight: 48.0);
      expect(delegate.heightOf(0), 48.0);
      expect(delegate.isMeasured(0), isFalse);
    });

    test('measured flag survives rebuild by rowId', () {
      final delegate = IndexedRowHeightDelegate()
        ..rebuild([1, 2, 3], estimatedHeight: 48.0)
        ..reportMeasured(0, 48.0)
        ..reportMeasured(2, 80.0)
        ..rebuild([3, null, 1], estimatedHeight: 48.0);

      expect(delegate.isMeasured(0), isTrue);
      expect(delegate.heightOf(0), 80.0);
      expect(delegate.isMeasured(1), isFalse);
      expect(delegate.isMeasured(2), isTrue);
    });
  });

  group('VisibleRowRange', () {
    test('== and hashCode are value-based', () {
      expect(const VisibleRowRange(2, 10), const VisibleRowRange(2, 10));
      expect(
        const VisibleRowRange(2, 10).hashCode,
        const VisibleRowRange(2, 10).hashCode,
      );
      expect(const VisibleRowRange(2, 10), isNot(const VisibleRowRange(2, 11)));
    });
  });
}
