import 'package:flutter/widgets.dart';

/// Lets a cell ask the grid body to measure its row again (auto row height).
///
/// A measured row is laid out with tight constraints from then on (see
/// `GridLayoutDelegate`), which makes every cell a relayout boundary, so a
/// cell whose content grows or shrinks can't change its row height by
/// itself. When a cell's content changes (an edit ends, or a row mutation
/// refreshes it), it calls [requestRemeasure], and the body marks the row
/// unmeasured so the next layout measures it again.
///
/// [requestRemeasure] is `null` while auto row height is off.
class RowRemeasureScope extends InheritedWidget {
  const RowRemeasureScope({
    super.key,
    required this.requestRemeasure,
    required super.child,
  });

  final void Function(double rowId)? requestRemeasure;

  /// The nearest callback, or `null` when auto row height is off or there's
  /// no grid body above [context]. Doesn't register a dependency: the
  /// callback is a stable tear-off, so callers never need to rebuild for it.
  static void Function(double rowId)? maybeOf(BuildContext context) => context
      .getInheritedWidgetOfExactType<RowRemeasureScope>()
      ?.requestRemeasure;

  /// Whether auto row height is on. Registers a dependency, so the caller
  /// rebuilds when auto row height is toggled.
  static bool isAutoHeight(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<RowRemeasureScope>()
          ?.requestRemeasure !=
      null;

  @override
  bool updateShouldNotify(RowRemeasureScope oldWidget) =>
      (requestRemeasure == null) != (oldWidget.requestRemeasure == null);
}
