import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_data_grid/data_grid.dart';
import 'package:flutter_data_grid/delegates/default_filter_delegate.dart';
import 'package:flutter_data_grid/delegates/default_sort_delegate.dart';
import 'package:flutter_data_grid/utils/data_indexer.dart';
import 'package:flutter_data_grid/utils/view_pipeline.dart';

class _Row extends DataGridRow {
  final String city;
  final int value;
  _Row(double id, this.city, this.value) {
    this.id = id;
  }
}

final _columns = [
  DataGridColumn<_Row>(
    id: 1,
    title: 'City',
    width: 100,
    valueAccessor: (r) => r.city,
  ),
  DataGridColumn<_Row>(
    id: 2,
    title: 'Value',
    width: 100,
    valueAccessor: (r) => r.value,
  ),
];

final _rowsById = {
  for (var i = 1; i <= 23; i++)
    i.toDouble(): _Row(i.toDouble(), i % 3 == 0 ? 'NY' : 'LA', (i * 7) % 11),
};

EventContext<_Row> _context(DataGridState<_Row> state) {
  final indexer = DataIndexer<_Row>()..setData(state.rowsById);
  final filter = DefaultFilterDelegate<_Row>(dataIndexer: indexer);
  return EventContext<_Row>(
    state: state,
    sortDelegate: DefaultSortDelegate<_Row>(
      dataIndexer: indexer,
      sortDebounce: Duration.zero,
      filterDelegate: filter,
    ),
    filterDelegate: filter,
    dataIndexer: indexer,
    dispatchEvent: (_) {},
  );
}

/// The filter → sort → paginate block as it was inlined in the events before
/// `recomputeView` (FilterEvent / LoadDataEvent shape).
Future<(List<double>, int, PaginationState)> _oldInline(
  EventContext<_Row> context, {
  required List<ColumnFilter> filters,
  required List<double> unfilteredIds,
  required bool resetPage,
  required bool paginate,
}) async {
  final filteredIds = filters.isNotEmpty
      ? await context.filterDelegate.applyFilters(
          rowsById: context.state.rowsById,
          filters: filters,
          columns: context.state.columns,
        )
      : unfilteredIds;

  final sortedIds = context.state.sort.hasSort
      ? context.dataIndexer.sortIds(
          context.state.rowsById,
          filteredIds,
          context.state.sort.sortColumn!,
          context.state.columns,
        )
      : filteredIds;

  if (!paginate) return (sortedIds, sortedIds.length, context.state.pagination);

  final totalItems = sortedIds.length;
  var newPagination = context.state.pagination;
  if (resetPage && context.state.pagination.enabled) {
    newPagination = newPagination.copyWith(currentPage: 1);
  }

  List<double> finalDisplayOrder;
  if (context.state.pagination.enabled &&
      !context.state.pagination.serverSide) {
    final startIndex = newPagination.startIndex(totalItems);
    final endIndex = newPagination.endIndex(totalItems);
    finalDisplayOrder = sortedIds.sublist(
      math.min(startIndex, sortedIds.length),
      math.min(endIndex, sortedIds.length),
    );
  } else {
    finalDisplayOrder = sortedIds;
  }
  return (finalDisplayOrder, totalItems, newPagination);
}

void main() {
  const filterSets = <String, List<ColumnFilter>>{
    'no filter': [],
    'city = NY': [
      ColumnFilter(columnId: 1, operator: FilterOperator.equals, value: 'NY'),
    ],
    'city = none': [
      ColumnFilter(columnId: 1, operator: FilterOperator.equals, value: 'SF'),
    ],
  };
  const sorts = <String, SortState>{
    'unsorted': SortState(),
    'value asc': SortState(
      sortColumn: SortColumn(columnId: 2, direction: SortDirection.ascending),
    ),
    'value desc': SortState(
      sortColumn: SortColumn(columnId: 2, direction: SortDirection.descending),
    ),
  };
  const paginations = <String, PaginationState>{
    'disabled': PaginationState(currentPage: 2, pageSize: 5),
    'page 2 of 5': PaginationState(currentPage: 2, pageSize: 5, enabled: true),
    'past the end': PaginationState(currentPage: 9, pageSize: 5, enabled: true),
    'server-side': PaginationState(
      currentPage: 2,
      pageSize: 5,
      enabled: true,
      serverSide: true,
    ),
  };

  group('recomputeView matches the old inline block', () {
    for (final f in filterSets.entries) {
      for (final s in sorts.entries) {
        for (final p in paginations.entries) {
          for (final resetPage in [false, true]) {
            for (final paginate in [true, false]) {
              test('${f.key}, ${s.key}, ${p.key}, resetPage: $resetPage, '
                  'paginate: $paginate', () async {
                final state = DataGridState<_Row>.initial().copyWith(
                  columns: _columns,
                  rowsById: _rowsById,
                  displayOrder: _rowsById.keys.toList(),
                  sort: s.value,
                  pagination: p.value,
                );
                final context = _context(state);
                final unfiltered = _rowsById.keys.toList().reversed.toList();

                final expected = await _oldInline(
                  context,
                  filters: f.value,
                  unfilteredIds: unfiltered,
                  resetPage: resetPage,
                  paginate: paginate,
                );
                final pending = recomputeView(
                  context,
                  filters: f.value,
                  unfilteredIds: () => unfiltered,
                  resetPage: resetPage,
                  paginate: paginate,
                );
                final view = pending is ViewResult ? pending : await pending;

                expect(view.displayOrder, expected.$1);
                expect(view.totalItems, expected.$2);
                expect(view.pagination, expected.$3);
              });
            }
          }
        }
      }
    }
  });

  test(
    'filters default to the state, and no filters returns synchronously',
    () {
      final state = DataGridState<_Row>.initial().copyWith(
        columns: _columns,
        rowsById: _rowsById,
      );
      final result = recomputeView(
        _context(state),
        unfilteredIds: () => [3, 2, 1],
      );
      expect(result, isA<ViewResult>());
      expect((result as ViewResult).displayOrder, [3, 2, 1]);

      final filtered = state.copyWith(
        filter: const FilterState(
          columnFilters: {
            1: ColumnFilter(
              columnId: 1,
              operator: FilterOperator.equals,
              value: 'NY',
            ),
          },
        ),
      );
      var called = false;
      final pending = recomputeView(
        _context(filtered),
        unfilteredIds: () {
          called = true;
          return const [];
        },
      );
      expect(pending, isA<Future<ViewResult>>());
      expect(
        called,
        isFalse,
        reason: 'unfilteredIds only runs without filters',
      );
    },
  );

  test('rowsById overrides the state rows', () async {
    final state = DataGridState<_Row>.initial().copyWith(
      columns: _columns,
      rowsById: _rowsById,
      sort: sorts['value asc']!,
    );
    final newRows = {1.0: _Row(1, 'LA', 5), 2.0: _Row(2, 'LA', 1)};
    final view = recomputeView(
      _context(state),
      rowsById: newRows,
      unfilteredIds: () => newRows.keys.toList(),
    ) as ViewResult;
    expect(view.displayOrder, [2.0, 1.0]);
    expect(view.totalItems, 2);
  });

  group('slicePage', () {
    const page2 = PaginationState(currentPage: 2, pageSize: 3, enabled: true);
    final ids = [for (var i = 1; i <= 8; i++) i.toDouble()];

    test('cuts the page', () {
      expect(slicePage(ids, page2), [4.0, 5.0, 6.0]);
    });

    test('clamps to the list length', () {
      expect(slicePage(ids, page2.copyWith(currentPage: 3)), [7.0, 8.0]);
      expect(slicePage(ids, page2.copyWith(currentPage: 5)), isEmpty);
    });

    test('computes bounds from totalItems when given', () {
      // The page events slice all rows by the stored totalItems.
      expect(slicePage(ids, page2, totalItems: 5), [4.0, 5.0]);
    });

    test('returns everything when pagination is disabled', () {
      expect(slicePage(ids, page2.copyWith(enabled: false)), ids);
    });
  });

  group('paginateView', () {
    final ids = [for (var i = 1; i <= 8; i++) i.toDouble()];

    test('resetPage goes to page 1 only when enabled', () {
      const enabled = PaginationState(
        currentPage: 2,
        pageSize: 3,
        enabled: true,
      );
      final reset = paginateView(ids, enabled, resetPage: true);
      expect(reset.pagination.currentPage, 1);
      expect(reset.displayOrder, [1.0, 2.0, 3.0]);
      expect(reset.totalItems, 8);

      final disabled = paginateView(
        ids,
        enabled.copyWith(enabled: false),
        resetPage: true,
      );
      expect(disabled.pagination.currentPage, 2);
      expect(disabled.displayOrder, ids);
    });

    test('server-side keeps the ids unsliced', () {
      const serverSide = PaginationState(
        currentPage: 2,
        pageSize: 3,
        enabled: true,
        serverSide: true,
      );
      final view = paginateView(ids, serverSide);
      expect(view.displayOrder, ids);
      expect(view.totalItems, 8);
    });
  });
}
