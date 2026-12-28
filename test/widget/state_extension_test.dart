import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_data_grid/data_grid.dart';

class _Row extends DataGridRow {
  final String name;
  _Row(double id, this.name) {
    this.id = id;
  }
}

class HighlightState extends GridStateExtension<HighlightState> {
  final Set<double> rowIds;
  const HighlightState(this.rowIds);

  @override
  bool changedFrom(HighlightState old) =>
      rowIds.length != old.rowIds.length || !rowIds.containsAll(old.rowIds);
}

class OtherState extends GridStateExtension<OtherState> {
  final int value;
  const OtherState(this.value);

  @override
  bool operator ==(Object other) => other is OtherState && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

class SetHighlightEvent extends DataGridEvent {
  final Set<double> rowIds;
  SetHighlightEvent(this.rowIds);

  @override
  DataGridState<T>? apply<T extends DataGridRow>(EventContext<T> context) =>
      context.state.withExtension(HighlightState(rowIds));
}

class SetOtherEvent extends DataGridEvent {
  final int value;
  SetOtherEvent(this.value);

  @override
  DataGridState<T>? apply<T extends DataGridRow>(EventContext<T> context) =>
      context.state.withExtension(OtherState(value));
}

/// The README's client-side wrapper pattern.
class HighlightController<T extends DataGridRow> {
  HighlightController(this._controller);
  final DataGridController<T> _controller;

  HighlightState? get state => _controller.ext<HighlightState>();
  Stream<HighlightState?> get state$ =>
      _controller.extension$<HighlightState>();
  void highlight(Set<double> rowIds) =>
      _controller.addEvent(SetHighlightEvent(rowIds));
}

/// Waits, then sets [OtherState] — an async event changing its own extension.
class _AsyncSetOtherEvent extends DataGridEvent {
  final int value;
  _AsyncSetOtherEvent(this.value);

  @override
  Future<DataGridState<T>?> apply<T extends DataGridRow>(
    EventContext<T> context,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return context.state.withExtension(OtherState(value));
  }
}

/// A filter delegate that keeps every row but takes a while, so sync events
/// land while it runs.
class _SlowFilterDelegate extends FilterDelegate<_Row> {
  @override
  Future<List<double>> applyFilters({
    required Map<double, _Row> rowsById,
    required List<ColumnFilter> filters,
    required List<DataGridColumn<_Row>> columns,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return rowsById.keys.toList();
  }

  @override
  void dispose() {}
}

/// Re-emits the current state unchanged.
class _NoopEvent extends DataGridEvent {
  @override
  DataGridState<T>? apply<T extends DataGridRow>(EventContext<T> context) =>
      context.state.copyWith();
}

class _SeenInterceptor extends DataGridInterceptor<_Row> {
  final List<HighlightState?> seen = [];

  @override
  void onAfterStateUpdate(
    DataGridState<_Row> newState,
    DataGridState<_Row> oldState,
    DataGridEvent? event,
  ) {
    if (event is SetHighlightEvent) seen.add(newState.ext<HighlightState>());
  }
}

int extBuilds = 0;
int sortBuilds = 0;

class _ExtProbe extends StatelessWidget {
  const _ExtProbe();
  @override
  Widget build(BuildContext context) {
    extBuilds++;
    final ids = context.dataGridExtension<_Row, HighlightState>()?.rowIds;
    return Text('hl:${ids?.length ?? '-'}');
  }
}

class _SortProbe extends StatelessWidget {
  const _SortProbe();
  @override
  Widget build(BuildContext context) {
    sortBuilds++;
    final s = context.dataGridState<_Row>({DataGridAspect.sort});
    return Text('sort:${s?.sort.hasSort}');
  }
}

DataGridController<_Row> _controller({
  List<GridStateExtension> extensions = const [],
  List<DataGridInterceptor<_Row>>? interceptors,
}) {
  final c = DataGridController<_Row>(
    sortDebounce: Duration.zero,
    stateExtensions: extensions,
    interceptors: interceptors,
    initialColumns: [
      DataGridColumn<_Row>(
        id: 1,
        title: 'A',
        width: 120,
        filterable: false,
        valueAccessor: (r) => r.name,
        cellWidget: const _ExtProbe(),
      ),
      DataGridColumn<_Row>(
        id: 2,
        title: 'B',
        width: 120,
        filterable: false,
        valueAccessor: (r) => r.name,
        cellWidget: const _SortProbe(),
      ),
    ],
    initialRows: [_Row(1, 'a')],
  );
  addTearDown(c.dispose);
  return c;
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 40));

void main() {
  group('GridStateExtensions', () {
    test('equality is shallow: same keys, identical values', () {
      final a = HighlightState(<double>{1});
      final x = GridStateExtensions.of([a]);
      expect(x, GridStateExtensions.of([a]));
      expect(x.hashCode, GridStateExtensions.of([a]).hashCode);
      expect(
        x ==
            GridStateExtensions.of([
              HighlightState(<double>{1}),
            ]),
        isFalse,
      );
      expect(identical(x.put(a), x), isTrue);
    });

    test('changedFor uses changedFrom and handles missing values', () {
      final a = GridStateExtensions.of([
        HighlightState({1, 2}),
      ]);
      final b = GridStateExtensions.of([
        HighlightState({2, 1}),
      ]);
      expect(a.changedFor(HighlightState, b), isFalse);
      expect(a.changedFor(HighlightState, GridStateExtensions.empty), isTrue);
      expect(a.changedFor(OtherState, b), isFalse);
    });
  });

  group('controller', () {
    test(
      'seeded extension is readable synchronously and as a stream',
      () async {
        final c = _controller(
          extensions: [
            HighlightState(<double>{5}),
          ],
        );
        expect(c.ext<HighlightState>()!.rowIds, {5});
        expect(c.ext<OtherState>(), isNull);
        expect((await c.extension$<HighlightState>().first)!.rowIds, {5});
      },
    );

    test('custom event updates it and goes through interceptors', () async {
      final interceptor = _SeenInterceptor();
      final c = _controller(interceptors: [interceptor]);
      final emitted = <Set<double>?>[];
      final sub = c.extension$<HighlightState>().listen(
        (e) => emitted.add(e?.rowIds),
      );
      addTearDown(sub.cancel);

      c.addEvent(SetHighlightEvent({1}));
      await _settle();
      c.addEvent(SetHighlightEvent({1})); // equal per changedFrom: no emit
      await _settle();
      c.sorting.sort(1, SortDirection.ascending); // unrelated: no emit
      await _settle();
      c.addEvent(SetHighlightEvent({1, 2}));
      await _settle();

      expect(emitted, [
        null,
        {1},
        {1, 2},
      ]);
      expect(interceptor.seen.map((e) => e?.rowIds), [
        {1},
        {1},
        {1, 2},
      ]);
      expect(c.ext<HighlightState>()!.rowIds, {1, 2});
    });
  });

  test(
    'a client controller wraps an extension like the built-in ones',
    () async {
      final c = _controller(extensions: [HighlightState(<double>{})]);
      final highlights = HighlightController(c);
      final emitted = <Set<double>?>[];
      final sub = highlights.state$.listen((e) => emitted.add(e?.rowIds));
      addTearDown(sub.cancel);

      highlights.highlight({1});
      await _settle();

      expect(highlights.state!.rowIds, {1});
      expect(emitted, [
        <double>{},
        {1},
      ]);
    },
  );

  group('async merge', () {
    test(
      'a sync extension change survives a concurrent async filter',
      () async {
        final c = DataGridController<_Row>(
          sortDebounce: Duration.zero,
          filterDelegate: _SlowFilterDelegate(),
          initialColumns: [
            DataGridColumn<_Row>(
              id: 1,
              title: 'A',
              width: 120,
              valueAccessor: (r) => r.name,
            ),
          ],
          initialRows: [_Row(1, 'a'), _Row(2, 'b')],
        );
        addTearDown(c.dispose);

        c.addEvent(
          FilterEvent(
            columnId: 1,
            operator: FilterOperator.contains,
            value: 'a',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        c.addEvent(SetHighlightEvent({2}));
        await _settle();

        expect(c.state.filter.hasFilters, isTrue);
        expect(c.ext<HighlightState>()!.rowIds, {2});
      },
    );

    test('an async event keeps its own extension change and the concurrent '
        'one', () async {
      final c = _controller(extensions: [const OtherState(0)]);

      c.addEvent(_AsyncSetOtherEvent(9));
      await Future<void>.delayed(Duration.zero);
      c.addEvent(SetHighlightEvent({1}));
      await _settle();

      expect(c.ext<OtherState>()!.value, 9);
      expect(c.ext<HighlightState>()!.rowIds, {1});
    });
  });

  group('widgets', () {
    Future<DataGridController<_Row>> pump(WidgetTester tester) async {
      final c = _controller(
        extensions: [HighlightState(<double>{}), const OtherState(0)],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DataGrid<_Row>(
              controller: c,
              showPagination: false,
              cacheExtent: 0,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return c;
    }

    Future<void> run(WidgetTester tester, void Function() action) async {
      await tester.runAsync(() async {
        action();
        await _settle();
      });
      await tester.pumpAndSettle();
    }

    testWidgets('extension dependents rebuild only for their extension', (
      tester,
    ) async {
      final c = await pump(tester);
      expect(find.text('hl:0'), findsOneWidget);

      var ext0 = extBuilds, sort0 = sortBuilds;
      await run(tester, () => c.addEvent(SetHighlightEvent({1})));
      expect(find.text('hl:1'), findsOneWidget);
      expect(extBuilds - ext0, 1);
      expect(sortBuilds - sort0, 0, reason: 'sort dependent must not rebuild');

      ext0 = extBuilds;
      sort0 = sortBuilds;
      await run(tester, () => c.addEvent(SetOtherEvent(7)));
      expect(extBuilds - ext0, 0, reason: 'another extension changed');
      expect(sortBuilds - sort0, 0);

      ext0 = extBuilds;
      sort0 = sortBuilds;
      await run(tester, () => c.sorting.sort(1, SortDirection.ascending));
      expect(sortBuilds - sort0, 1);
      expect(extBuilds - ext0, 0, reason: 'extension dependent ignores sort');
    });

    testWidgets('an emission that changes nothing rebuilds nothing', (
      tester,
    ) async {
      final c = await pump(tester);
      final ext0 = extBuilds, sort0 = sortBuilds;

      await run(tester, () => c.addEvent(_NoopEvent()));
      await run(tester, () => c.addEvent(SetHighlightEvent({})));

      expect(extBuilds - ext0, 0);
      expect(sortBuilds - sort0, 0);
    });
  });
}
