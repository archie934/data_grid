part of '../data_grid_controller.dart';

/// Pagination of a [DataGridController], reached through
/// [DataGridController.paging].
///
/// Navigation is a no-op while pagination is disabled.
class GridPagingController<T extends DataGridRow> {
  /// Creates the paging controller for [_controller]. Use
  /// [DataGridController.paging] rather than constructing one.
  GridPagingController(this._controller);

  final DataGridController<T> _controller;

  /// The current [PaginationState].
  PaginationState get state => _controller.state.pagination;

  /// Navigates to [page] (1-based, clamped to the valid range). Dispatches
  /// [SetPageEvent].
  void setPage(int page) => _controller.addEvent(SetPageEvent(page: page));

  /// Changes the number of rows per page. Dispatches [SetPageSizeEvent].
  void setPageSize(int pageSize) =>
      _controller.addEvent(SetPageSizeEvent(pageSize: pageSize));

  /// Navigates to the next page. Dispatches [NextPageEvent].
  void nextPage() => _controller.addEvent(NextPageEvent());

  /// Navigates to the previous page. Dispatches [PreviousPageEvent].
  void previousPage() => _controller.addEvent(PreviousPageEvent());

  /// Navigates to the first page. Dispatches [FirstPageEvent].
  void firstPage() => _controller.addEvent(FirstPageEvent());

  /// Navigates to the last page. Dispatches [LastPageEvent].
  void lastPage() => _controller.addEvent(LastPageEvent());

  /// Enables or disables pagination. Dispatches [EnablePaginationEvent].
  void enable(bool enabled) =>
      _controller.addEvent(EnablePaginationEvent(enabled: enabled));

  /// Switches server-side pagination on or off. In server-side mode the grid
  /// shows the loaded rows as-is and doesn't slice them into pages.
  /// Dispatches [SetServerSidePaginationEvent].
  void setServerSide(bool serverSide) => _controller.addEvent(
    SetServerSidePaginationEvent(serverSide: serverSide),
  );
}
