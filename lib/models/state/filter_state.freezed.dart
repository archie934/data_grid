// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'filter_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FilterState {

 Map<int, ColumnFilter> get columnFilters;
/// Create a copy of FilterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilterStateCopyWith<FilterState> get copyWith => _$FilterStateCopyWithImpl<FilterState>(this as FilterState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FilterState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilterState&&const DeepCollectionEquality().equals(other.columnFilters, _this.columnFilters));
}


@override
int get hashCode {
  final _this = this as FilterState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.columnFilters));
}

@override
String toString() {
  final _this = this as FilterState;
  return 'FilterState(columnFilters: ${_this.columnFilters})';
}


}

/// @nodoc
abstract mixin class $FilterStateCopyWith<$Res>  {
  factory $FilterStateCopyWith(FilterState value, $Res Function(FilterState) _then) = _$FilterStateCopyWithImpl;
@useResult
$Res call({
 Map<int, ColumnFilter> columnFilters
});




}
/// @nodoc
class _$FilterStateCopyWithImpl<$Res>
    implements $FilterStateCopyWith<$Res> {
  _$FilterStateCopyWithImpl(this._self, this._then);

  final FilterState _self;
  final $Res Function(FilterState) _then;

/// Create a copy of FilterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? columnFilters = null,}) {
  return _then(FilterState(
columnFilters: null == columnFilters ? _self.columnFilters : columnFilters // ignore: cast_nullable_to_non_nullable
as Map<int, ColumnFilter>,
  ));
}

}


/// Adds pattern-matching-related methods to [FilterState].
extension FilterStatePatterns on FilterState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FilterState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FilterState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FilterState value)  $default,){
final _that = this;
switch (_that) {
case _FilterState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FilterState value)?  $default,){
final _that = this;
switch (_that) {
case _FilterState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<int, ColumnFilter> columnFilters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FilterState() when $default != null:
return $default(_that.columnFilters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<int, ColumnFilter> columnFilters)  $default,) {final _that = this;
switch (_that) {
case _FilterState():
return $default(_that.columnFilters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<int, ColumnFilter> columnFilters)?  $default,) {final _that = this;
switch (_that) {
case _FilterState() when $default != null:
return $default(_that.columnFilters);case _:
  return null;

}
}

}

/// @nodoc


class _FilterState extends FilterState {
  const _FilterState({required  Map<int, ColumnFilter> columnFilters}): _columnFilters = columnFilters,super._();
  

 final  Map<int, ColumnFilter> _columnFilters;
@override Map<int, ColumnFilter> get columnFilters {
  if (_columnFilters is EqualUnmodifiableMapView) return _columnFilters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_columnFilters);
}


/// Create a copy of FilterState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FilterStateCopyWith<_FilterState> get copyWith => __$FilterStateCopyWithImpl<_FilterState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FilterState&&const DeepCollectionEquality().equals(other.columnFilters, _columnFilters));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_columnFilters));
}

@override
String toString() {
    return 'FilterState(columnFilters: $columnFilters)';
}


}

/// @nodoc
abstract mixin class _$FilterStateCopyWith<$Res> implements $FilterStateCopyWith<$Res> {
  factory _$FilterStateCopyWith(_FilterState value, $Res Function(_FilterState) _then) = __$FilterStateCopyWithImpl;
@override @useResult
$Res call({
 Map<int, ColumnFilter> columnFilters
});




}
/// @nodoc
class __$FilterStateCopyWithImpl<$Res>
    implements _$FilterStateCopyWith<$Res> {
  __$FilterStateCopyWithImpl(this._self, this._then);

  final _FilterState _self;
  final $Res Function(_FilterState) _then;

/// Create a copy of FilterState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? columnFilters = null,}) {
  return _then(_FilterState(
columnFilters: null == columnFilters ? _self._columnFilters : columnFilters // ignore: cast_nullable_to_non_nullable
as Map<int, ColumnFilter>,
  ));
}


}

/// @nodoc
mixin _$ColumnFilter {

 int get columnId; FilterOperator get operator; dynamic get value;
/// Create a copy of ColumnFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ColumnFilterCopyWith<ColumnFilter> get copyWith => _$ColumnFilterCopyWithImpl<ColumnFilter>(this as ColumnFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ColumnFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ColumnFilter&&(identical(other.columnId, _this.columnId) || other.columnId == _this.columnId)&&(identical(other.operator, _this.operator) || other.operator == _this.operator)&&const DeepCollectionEquality().equals(other.value, _this.value));
}


@override
int get hashCode {
  final _this = this as ColumnFilter;
  return Object.hash(runtimeType,_this.columnId,_this.operator,const DeepCollectionEquality().hash(_this.value));
}

@override
String toString() {
  final _this = this as ColumnFilter;
  return 'ColumnFilter(columnId: ${_this.columnId}, operator: ${_this.operator}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $ColumnFilterCopyWith<$Res>  {
  factory $ColumnFilterCopyWith(ColumnFilter value, $Res Function(ColumnFilter) _then) = _$ColumnFilterCopyWithImpl;
@useResult
$Res call({
 int columnId, FilterOperator operator, dynamic value
});




}
/// @nodoc
class _$ColumnFilterCopyWithImpl<$Res>
    implements $ColumnFilterCopyWith<$Res> {
  _$ColumnFilterCopyWithImpl(this._self, this._then);

  final ColumnFilter _self;
  final $Res Function(ColumnFilter) _then;

/// Create a copy of ColumnFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? columnId = null,Object? operator = null,Object? value = freezed,}) {
  return _then(ColumnFilter(
columnId: null == columnId ? _self.columnId : columnId // ignore: cast_nullable_to_non_nullable
as int,operator: null == operator ? _self.operator : operator // ignore: cast_nullable_to_non_nullable
as FilterOperator,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}

}


/// Adds pattern-matching-related methods to [ColumnFilter].
extension ColumnFilterPatterns on ColumnFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ColumnFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ColumnFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ColumnFilter value)  $default,){
final _that = this;
switch (_that) {
case _ColumnFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ColumnFilter value)?  $default,){
final _that = this;
switch (_that) {
case _ColumnFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int columnId,  FilterOperator operator,  dynamic value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ColumnFilter() when $default != null:
return $default(_that.columnId,_that.operator,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int columnId,  FilterOperator operator,  dynamic value)  $default,) {final _that = this;
switch (_that) {
case _ColumnFilter():
return $default(_that.columnId,_that.operator,_that.value);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int columnId,  FilterOperator operator,  dynamic value)?  $default,) {final _that = this;
switch (_that) {
case _ColumnFilter() when $default != null:
return $default(_that.columnId,_that.operator,_that.value);case _:
  return null;

}
}

}

/// @nodoc


class _ColumnFilter implements ColumnFilter {
  const _ColumnFilter({required this.columnId, required this.operator, required this.value});
  

@override final  int columnId;
@override final  FilterOperator operator;
@override final  dynamic value;

/// Create a copy of ColumnFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ColumnFilterCopyWith<_ColumnFilter> get copyWith => __$ColumnFilterCopyWithImpl<_ColumnFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ColumnFilter&&(identical(other.columnId, columnId) || other.columnId == columnId)&&(identical(other.operator, operator) || other.operator == operator)&&const DeepCollectionEquality().equals(other.value, value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,columnId,operator,const DeepCollectionEquality().hash(value));
}

@override
String toString() {
    return 'ColumnFilter(columnId: $columnId, operator: $operator, value: $value)';
}


}

/// @nodoc
abstract mixin class _$ColumnFilterCopyWith<$Res> implements $ColumnFilterCopyWith<$Res> {
  factory _$ColumnFilterCopyWith(_ColumnFilter value, $Res Function(_ColumnFilter) _then) = __$ColumnFilterCopyWithImpl;
@override @useResult
$Res call({
 int columnId, FilterOperator operator, dynamic value
});




}
/// @nodoc
class __$ColumnFilterCopyWithImpl<$Res>
    implements _$ColumnFilterCopyWith<$Res> {
  __$ColumnFilterCopyWithImpl(this._self, this._then);

  final _ColumnFilter _self;
  final $Res Function(_ColumnFilter) _then;

/// Create a copy of ColumnFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? columnId = null,Object? operator = null,Object? value = freezed,}) {
  return _then(_ColumnFilter(
columnId: null == columnId ? _self.columnId : columnId // ignore: cast_nullable_to_non_nullable
as int,operator: null == operator ? _self.operator : operator // ignore: cast_nullable_to_non_nullable
as FilterOperator,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}


}

// dart format on
