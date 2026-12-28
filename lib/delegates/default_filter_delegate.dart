import 'package:flutter/foundation.dart';
import 'package:flutter_data_grid/models/data/row.dart';
import 'package:flutter_data_grid/models/data/column.dart';
import 'package:flutter_data_grid/models/state/grid_state.dart';
import 'package:flutter_data_grid/utils/data_indexer.dart';
import 'package:flutter_data_grid/utils/isolate_filter.dart';
import 'package:flutter_data_grid/delegates/filter_delegate.dart';

/// Default [FilterDelegate]. Filters synchronously below the isolate
/// threshold and on a background isolate above it.
///
/// Filters run as soon as they are requested. There is no debounce: the
/// default filter UI submits explicitly, and a debounce here would leave
/// superseded calls waiting forever.
class DefaultFilterDelegate<T extends DataGridRow> extends FilterDelegate<T> {
  final DataIndexer<T> _dataIndexer;
  final int _isolateThreshold;

  DefaultFilterDelegate({
    required this._dataIndexer,
    @Deprecated('Filters are no longer debounced; this has no effect.')
    Duration? filterDebounce,
    this._isolateThreshold = 10000,
  });

  @override
  Future<List<double>> applyFilters({
    required Map<double, T> rowsById,
    required List<ColumnFilter> filters,
    required List<DataGridColumn<T>> columns,
  }) async {
    if (filters.isEmpty) {
      return rowsById.keys.toList();
    }

    if (rowsById.length > _isolateThreshold) {
      final rowValues = <double, Map<int, dynamic>>{};

      for (final entry in rowsById.entries) {
        final values = <int, dynamic>{};
        for (final filter in filters) {
          final column = columns.firstWhere((c) => c.id == filter.columnId);
          values[column.id] = _dataIndexer.getCellValue(entry.value, column);
        }
        rowValues[entry.key] = values;
      }

      return compute(
        performFilterInIsolate,
        FilterParameters(rowValues: rowValues, filters: filters),
      );
    }

    return _dataIndexer.filter(rowsById, filters, columns);
  }

  @override
  void dispose() {}
}
