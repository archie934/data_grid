// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'grid_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DataGridState<T extends DataGridRow> {

 List<DataGridColumn<T>> get columns; Map<double, T> get rowsById; List<double> get displayOrder; SelectionState get selection; SortState get sort; FilterState get filter; GroupState get group; EditState get edit; PaginationState get pagination; int get totalItems; bool get isLoading; String? get loadingMessage;/// Custom state registered by the application. See [GridStateExtension].
 GridStateExtensions get extensions;
/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DataGridStateCopyWith<T, DataGridState<T>> get copyWith => _$DataGridStateCopyWithImpl<T, DataGridState<T>>(this as DataGridState<T>, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DataGridState<T>;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DataGridState<T>&&const DeepCollectionEquality().equals(other.columns, _this.columns)&&const DeepCollectionEquality().equals(other.rowsById, _this.rowsById)&&const DeepCollectionEquality().equals(other.displayOrder, _this.displayOrder)&&(identical(other.selection, _this.selection) || other.selection == _this.selection)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.edit, _this.edit) || other.edit == _this.edit)&&(identical(other.pagination, _this.pagination) || other.pagination == _this.pagination)&&(identical(other.totalItems, _this.totalItems) || other.totalItems == _this.totalItems)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.loadingMessage, _this.loadingMessage) || other.loadingMessage == _this.loadingMessage)&&(identical(other.extensions, _this.extensions) || other.extensions == _this.extensions));
}


@override
int get hashCode {
  final _this = this as DataGridState<T>;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.columns),const DeepCollectionEquality().hash(_this.rowsById),const DeepCollectionEquality().hash(_this.displayOrder),_this.selection,_this.sort,_this.filter,_this.group,_this.edit,_this.pagination,_this.totalItems,_this.isLoading,_this.loadingMessage,_this.extensions);
}

@override
String toString() {
  final _this = this as DataGridState<T>;
  return 'DataGridState<$T>(columns: ${_this.columns}, rowsById: ${_this.rowsById}, displayOrder: ${_this.displayOrder}, selection: ${_this.selection}, sort: ${_this.sort}, filter: ${_this.filter}, group: ${_this.group}, edit: ${_this.edit}, pagination: ${_this.pagination}, totalItems: ${_this.totalItems}, isLoading: ${_this.isLoading}, loadingMessage: ${_this.loadingMessage}, extensions: ${_this.extensions})';
}


}

/// @nodoc
abstract mixin class $DataGridStateCopyWith<T extends DataGridRow,$Res>  {
  factory $DataGridStateCopyWith(DataGridState<T> value, $Res Function(DataGridState<T>) _then) = _$DataGridStateCopyWithImpl;
@useResult
$Res call({
 List<DataGridColumn<T>> columns, Map<double, T> rowsById, List<double> displayOrder, SelectionState selection, SortState sort, FilterState filter, GroupState group, EditState edit, PaginationState pagination, int totalItems, bool isLoading, String? loadingMessage, GridStateExtensions extensions
});


$SelectionStateCopyWith<$Res> get selection;$SortStateCopyWith<$Res> get sort;$FilterStateCopyWith<$Res> get filter;$GroupStateCopyWith<$Res> get group;$EditStateCopyWith<$Res> get edit;$PaginationStateCopyWith<$Res> get pagination;

}
/// @nodoc
class _$DataGridStateCopyWithImpl<T extends DataGridRow,$Res>
    implements $DataGridStateCopyWith<T, $Res> {
  _$DataGridStateCopyWithImpl(this._self, this._then);

  final DataGridState<T> _self;
  final $Res Function(DataGridState<T>) _then;

/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? columns = null,Object? rowsById = null,Object? displayOrder = null,Object? selection = null,Object? sort = null,Object? filter = null,Object? group = null,Object? edit = null,Object? pagination = null,Object? totalItems = null,Object? isLoading = null,Object? loadingMessage = freezed,Object? extensions = null,}) {
  return _then(DataGridState(
columns: null == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as List<DataGridColumn<T>>,rowsById: null == rowsById ? _self.rowsById : rowsById // ignore: cast_nullable_to_non_nullable
as Map<double, T>,displayOrder: null == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as List<double>,selection: null == selection ? _self.selection : selection // ignore: cast_nullable_to_non_nullable
as SelectionState,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as SortState,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as FilterState,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as GroupState,edit: null == edit ? _self.edit : edit // ignore: cast_nullable_to_non_nullable
as EditState,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as PaginationState,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,loadingMessage: freezed == loadingMessage ? _self.loadingMessage : loadingMessage // ignore: cast_nullable_to_non_nullable
as String?,extensions: null == extensions ? _self.extensions : extensions // ignore: cast_nullable_to_non_nullable
as GridStateExtensions,
  ));
}
/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SelectionStateCopyWith<$Res> get selection {
  
  return $SelectionStateCopyWith<$Res>(_self.selection, (value) {
    return _then(_self.copyWith(selection: value));
  });
}/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SortStateCopyWith<$Res> get sort {
  
  return $SortStateCopyWith<$Res>(_self.sort, (value) {
    return _then(_self.copyWith(sort: value));
  });
}/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FilterStateCopyWith<$Res> get filter {
  
  return $FilterStateCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupStateCopyWith<$Res> get group {
  
  return $GroupStateCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EditStateCopyWith<$Res> get edit {
  
  return $EditStateCopyWith<$Res>(_self.edit, (value) {
    return _then(_self.copyWith(edit: value));
  });
}/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationStateCopyWith<$Res> get pagination {
  
  return $PaginationStateCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// Adds pattern-matching-related methods to [DataGridState].
extension DataGridStatePatterns<T extends DataGridRow> on DataGridState<T> {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DataGridState<T> value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DataGridState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DataGridState<T> value)  $default,){
final _that = this;
switch (_that) {
case _DataGridState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DataGridState<T> value)?  $default,){
final _that = this;
switch (_that) {
case _DataGridState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<DataGridColumn<T>> columns,  Map<double, T> rowsById,  List<double> displayOrder,  SelectionState selection,  SortState sort,  FilterState filter,  GroupState group,  EditState edit,  PaginationState pagination,  int totalItems,  bool isLoading,  String? loadingMessage,  GridStateExtensions extensions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DataGridState() when $default != null:
return $default(_that.columns,_that.rowsById,_that.displayOrder,_that.selection,_that.sort,_that.filter,_that.group,_that.edit,_that.pagination,_that.totalItems,_that.isLoading,_that.loadingMessage,_that.extensions);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<DataGridColumn<T>> columns,  Map<double, T> rowsById,  List<double> displayOrder,  SelectionState selection,  SortState sort,  FilterState filter,  GroupState group,  EditState edit,  PaginationState pagination,  int totalItems,  bool isLoading,  String? loadingMessage,  GridStateExtensions extensions)  $default,) {final _that = this;
switch (_that) {
case _DataGridState():
return $default(_that.columns,_that.rowsById,_that.displayOrder,_that.selection,_that.sort,_that.filter,_that.group,_that.edit,_that.pagination,_that.totalItems,_that.isLoading,_that.loadingMessage,_that.extensions);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<DataGridColumn<T>> columns,  Map<double, T> rowsById,  List<double> displayOrder,  SelectionState selection,  SortState sort,  FilterState filter,  GroupState group,  EditState edit,  PaginationState pagination,  int totalItems,  bool isLoading,  String? loadingMessage,  GridStateExtensions extensions)?  $default,) {final _that = this;
switch (_that) {
case _DataGridState() when $default != null:
return $default(_that.columns,_that.rowsById,_that.displayOrder,_that.selection,_that.sort,_that.filter,_that.group,_that.edit,_that.pagination,_that.totalItems,_that.isLoading,_that.loadingMessage,_that.extensions);case _:
  return null;

}
}

}

/// @nodoc


class _DataGridState<T extends DataGridRow> extends DataGridState<T> {
  const _DataGridState({required  List<DataGridColumn<T>> columns, required  Map<double, T> rowsById, required  List<double> displayOrder, required this.selection, required this.sort, required this.filter, required this.group, required this.edit, required this.pagination, this.totalItems = 0, this.isLoading = false, this.loadingMessage, this.extensions = GridStateExtensions.empty}): _columns = columns,_rowsById = rowsById,_displayOrder = displayOrder,super._();
  

 final  List<DataGridColumn<T>> _columns;
@override List<DataGridColumn<T>> get columns {
  if (_columns is EqualUnmodifiableListView) return _columns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_columns);
}

 final  Map<double, T> _rowsById;
@override Map<double, T> get rowsById {
  if (_rowsById is EqualUnmodifiableMapView) return _rowsById;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_rowsById);
}

 final  List<double> _displayOrder;
@override List<double> get displayOrder {
  if (_displayOrder is EqualUnmodifiableListView) return _displayOrder;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_displayOrder);
}

@override final  SelectionState selection;
@override final  SortState sort;
@override final  FilterState filter;
@override final  GroupState group;
@override final  EditState edit;
@override final  PaginationState pagination;
@override@JsonKey() final  int totalItems;
@override@JsonKey() final  bool isLoading;
@override final  String? loadingMessage;
/// Custom state registered by the application. See [GridStateExtension].
@override@JsonKey() final  GridStateExtensions extensions;

/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DataGridStateCopyWith<T, _DataGridState<T>> get copyWith => __$DataGridStateCopyWithImpl<T, _DataGridState<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DataGridState<T>&&const DeepCollectionEquality().equals(other.columns, _columns)&&const DeepCollectionEquality().equals(other.rowsById, _rowsById)&&const DeepCollectionEquality().equals(other.displayOrder, _displayOrder)&&(identical(other.selection, selection) || other.selection == selection)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.group, group) || other.group == group)&&(identical(other.edit, edit) || other.edit == edit)&&(identical(other.pagination, pagination) || other.pagination == pagination)&&(identical(other.totalItems, totalItems) || other.totalItems == totalItems)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.loadingMessage, loadingMessage) || other.loadingMessage == loadingMessage)&&(identical(other.extensions, extensions) || other.extensions == extensions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_columns),const DeepCollectionEquality().hash(_rowsById),const DeepCollectionEquality().hash(_displayOrder),selection,sort,filter,group,edit,pagination,totalItems,isLoading,loadingMessage,extensions);
}

@override
String toString() {
    return 'DataGridState<$T>(columns: $columns, rowsById: $rowsById, displayOrder: $displayOrder, selection: $selection, sort: $sort, filter: $filter, group: $group, edit: $edit, pagination: $pagination, totalItems: $totalItems, isLoading: $isLoading, loadingMessage: $loadingMessage, extensions: $extensions)';
}


}

/// @nodoc
abstract mixin class _$DataGridStateCopyWith<T extends DataGridRow,$Res> implements $DataGridStateCopyWith<T, $Res> {
  factory _$DataGridStateCopyWith(_DataGridState<T> value, $Res Function(_DataGridState<T>) _then) = __$DataGridStateCopyWithImpl;
@override @useResult
$Res call({
 List<DataGridColumn<T>> columns, Map<double, T> rowsById, List<double> displayOrder, SelectionState selection, SortState sort, FilterState filter, GroupState group, EditState edit, PaginationState pagination, int totalItems, bool isLoading, String? loadingMessage, GridStateExtensions extensions
});


@override $SelectionStateCopyWith<$Res> get selection;@override $SortStateCopyWith<$Res> get sort;@override $FilterStateCopyWith<$Res> get filter;@override $GroupStateCopyWith<$Res> get group;@override $EditStateCopyWith<$Res> get edit;@override $PaginationStateCopyWith<$Res> get pagination;

}
/// @nodoc
class __$DataGridStateCopyWithImpl<T extends DataGridRow,$Res>
    implements _$DataGridStateCopyWith<T, $Res> {
  __$DataGridStateCopyWithImpl(this._self, this._then);

  final _DataGridState<T> _self;
  final $Res Function(_DataGridState<T>) _then;

/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? columns = null,Object? rowsById = null,Object? displayOrder = null,Object? selection = null,Object? sort = null,Object? filter = null,Object? group = null,Object? edit = null,Object? pagination = null,Object? totalItems = null,Object? isLoading = null,Object? loadingMessage = freezed,Object? extensions = null,}) {
  return _then(_DataGridState<T>(
columns: null == columns ? _self._columns : columns // ignore: cast_nullable_to_non_nullable
as List<DataGridColumn<T>>,rowsById: null == rowsById ? _self._rowsById : rowsById // ignore: cast_nullable_to_non_nullable
as Map<double, T>,displayOrder: null == displayOrder ? _self._displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as List<double>,selection: null == selection ? _self.selection : selection // ignore: cast_nullable_to_non_nullable
as SelectionState,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as SortState,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as FilterState,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as GroupState,edit: null == edit ? _self.edit : edit // ignore: cast_nullable_to_non_nullable
as EditState,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as PaginationState,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,loadingMessage: freezed == loadingMessage ? _self.loadingMessage : loadingMessage // ignore: cast_nullable_to_non_nullable
as String?,extensions: null == extensions ? _self.extensions : extensions // ignore: cast_nullable_to_non_nullable
as GridStateExtensions,
  ));
}

/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SelectionStateCopyWith<$Res> get selection {
  
  return $SelectionStateCopyWith<$Res>(_self.selection, (value) {
    return _then(_self.copyWith(selection: value));
  });
}/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SortStateCopyWith<$Res> get sort {
  
  return $SortStateCopyWith<$Res>(_self.sort, (value) {
    return _then(_self.copyWith(sort: value));
  });
}/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FilterStateCopyWith<$Res> get filter {
  
  return $FilterStateCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupStateCopyWith<$Res> get group {
  
  return $GroupStateCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EditStateCopyWith<$Res> get edit {
  
  return $EditStateCopyWith<$Res>(_self.edit, (value) {
    return _then(_self.copyWith(edit: value));
  });
}/// Create a copy of DataGridState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationStateCopyWith<$Res> get pagination {
  
  return $PaginationStateCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}

// dart format on
