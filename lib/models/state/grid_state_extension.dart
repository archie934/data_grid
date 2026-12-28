import 'package:flutter/foundation.dart';

/// A piece of custom state stored alongside the built-in grid state.
///
/// Subclass it to keep your own immutable state in [DataGridState], next to
/// selection, sort, filter and the other built-in slices. Parameterize it
/// with its own type, the same way Flutter's `ThemeExtension` works:
///
/// ```dart
/// class HighlightState extends GridStateExtension<HighlightState> {
///   final Set<double> rowIds;
///   const HighlightState(this.rowIds);
/// }
/// ```
///
/// Seed it with `DataGridController(stateExtensions: [HighlightState({})])`,
/// change it from your own [DataGridEvent] by returning
/// `context.state.withExtension(next)`, and read it with
/// `controller.ext<HighlightState>()`, `controller.extension$<HighlightState>()`
/// or, in a widget, `context.dataGridExtension<MyRow, HighlightState>()`.
///
/// Keep extensions immutable: replace them, never mutate them. Change
/// detection compares the previous and next instance.
abstract class GridStateExtension<E extends GridStateExtension<E>> {
  const GridStateExtension();

  /// The key this extension is stored under. Defaults to [E], so lookups by
  /// the declared type work even when the runtime type is a generated
  /// subclass (e.g. a Freezed `_HighlightState`).
  Object get type => E;

  /// Whether this instance differs from [old] in a way widgets should
  /// rebuild for. Defaults to `!=`; override it to compare fewer fields, or
  /// to make an expensive `==` cheap.
  bool changedFrom(E old) => this != old;
}

/// An immutable set of [GridStateExtension]s, keyed by their [type].
///
/// `==` is deliberately shallow: two sets are equal when they hold the same
/// keys with *identical* values. That keeps it O(number of extensions) and
/// stops Freezed's generated `DataGridState ==` from deep-comparing custom
/// state on every emission.
@immutable
class GridStateExtensions {
  final Map<Object, GridStateExtension> _byType;

  const GridStateExtensions._(this._byType);

  /// No extensions.
  static const GridStateExtensions empty = GridStateExtensions._({});

  /// Builds a set from [extensions]. A later entry replaces an earlier one
  /// with the same [GridStateExtension.type].
  factory GridStateExtensions.of(Iterable<GridStateExtension> extensions) {
    if (extensions.isEmpty) return empty;
    return GridStateExtensions._(
      Map.unmodifiable({for (final e in extensions) e.type: e}),
    );
  }

  /// Whether no extensions are stored.
  bool get isEmpty => _byType.isEmpty;

  /// The stored keys.
  Iterable<Object> get types => _byType.keys;

  /// The extension stored for [E], or null.
  E? get<E extends GridStateExtension<E>>() => _byType[E] as E?;

  /// A copy with [value] stored under its [GridStateExtension.type].
  GridStateExtensions put<E extends GridStateExtension<E>>(E value) {
    if (identical(_byType[value.type], value)) return this;
    return GridStateExtensions._(
      Map.unmodifiable({..._byType, value.type: value}),
    );
  }

  /// Rebases an async event's extension changes onto [current].
  ///
  /// An async event computes its result from the snapshot it started with
  /// ([start]). By the time it finishes, other events may have changed
  /// extensions ([current]). This keeps [current] and re-applies only the
  /// extensions the event itself replaced or removed (those that differ by
  /// identity between [start] and [result]).
  static GridStateExtensions rebase({
    required GridStateExtensions current,
    required GridStateExtensions start,
    required GridStateExtensions result,
  }) {
    if (identical(result, start)) return current;
    final merged = Map<Object, GridStateExtension>.of(current._byType);
    var changed = false;
    for (final type in {...start._byType.keys, ...result._byType.keys}) {
      final before = start._byType[type];
      final after = result._byType[type];
      if (identical(before, after)) continue;
      changed = true;
      if (after == null) {
        merged.remove(type);
      } else {
        merged[type] = after;
      }
    }
    if (!changed) return current;
    return merged.isEmpty
        ? empty
        : GridStateExtensions._(Map.unmodifiable(merged));
  }

  /// Whether the extension stored under [type] changed from [old]'s.
  ///
  /// Identical instances never count as changed. Otherwise a value that
  /// appeared or disappeared counts as changed, and two present values are
  /// compared with [GridStateExtension.changedFrom].
  bool changedFor(Object type, GridStateExtensions old) {
    final current = _byType[type];
    final previous = old._byType[type];
    if (identical(current, previous)) return false;
    if (current == null || previous == null) return true;
    // Same key means same type, so the covariant parameter check passes.
    return current.changedFrom(previous);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GridStateExtensions) return false;
    if (other._byType.length != _byType.length) return false;
    for (final entry in _byType.entries) {
      if (!identical(other._byType[entry.key], entry.value)) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAllUnordered(
    _byType.entries.map((e) => Object.hash(e.key, identityHashCode(e.value))),
  );
}
