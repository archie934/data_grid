// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sort_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SortState {

 SortColumn? get sortColumn;
/// Create a copy of SortState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SortStateCopyWith<SortState> get copyWith => _$SortStateCopyWithImpl<SortState>(this as SortState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SortState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SortState&&(identical(other.sortColumn, _this.sortColumn) || other.sortColumn == _this.sortColumn));
}


@override
int get hashCode {
  final _this = this as SortState;
  return Object.hash(runtimeType,_this.sortColumn);
}

@override
String toString() {
  final _this = this as SortState;
  return 'SortState(sortColumn: ${_this.sortColumn})';
}


}

/// @nodoc
abstract mixin class $SortStateCopyWith<$Res>  {
  factory $SortStateCopyWith(SortState value, $Res Function(SortState) _then) = _$SortStateCopyWithImpl;
@useResult
$Res call({
 SortColumn? sortColumn
});


$SortColumnCopyWith<$Res>? get sortColumn;

}
/// @nodoc
class _$SortStateCopyWithImpl<$Res>
    implements $SortStateCopyWith<$Res> {
  _$SortStateCopyWithImpl(this._self, this._then);

  final SortState _self;
  final $Res Function(SortState) _then;

/// Create a copy of SortState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sortColumn = freezed,}) {
  return _then(SortState(
sortColumn: freezed == sortColumn ? _self.sortColumn : sortColumn // ignore: cast_nullable_to_non_nullable
as SortColumn?,
  ));
}
/// Create a copy of SortState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SortColumnCopyWith<$Res>? get sortColumn {
    if (_self.sortColumn == null) {
    return null;
  }

  return $SortColumnCopyWith<$Res>(_self.sortColumn!, (value) {
    return _then(_self.copyWith(sortColumn: value));
  });
}
}


/// Adds pattern-matching-related methods to [SortState].
extension SortStatePatterns on SortState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SortState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SortState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SortState value)  $default,){
final _that = this;
switch (_that) {
case _SortState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SortState value)?  $default,){
final _that = this;
switch (_that) {
case _SortState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SortColumn? sortColumn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SortState() when $default != null:
return $default(_that.sortColumn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SortColumn? sortColumn)  $default,) {final _that = this;
switch (_that) {
case _SortState():
return $default(_that.sortColumn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SortColumn? sortColumn)?  $default,) {final _that = this;
switch (_that) {
case _SortState() when $default != null:
return $default(_that.sortColumn);case _:
  return null;

}
}

}

/// @nodoc


class _SortState extends SortState {
  const _SortState({this.sortColumn}): super._();
  

@override final  SortColumn? sortColumn;

/// Create a copy of SortState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SortStateCopyWith<_SortState> get copyWith => __$SortStateCopyWithImpl<_SortState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SortState&&(identical(other.sortColumn, sortColumn) || other.sortColumn == sortColumn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sortColumn);
}

@override
String toString() {
    return 'SortState(sortColumn: $sortColumn)';
}


}

/// @nodoc
abstract mixin class _$SortStateCopyWith<$Res> implements $SortStateCopyWith<$Res> {
  factory _$SortStateCopyWith(_SortState value, $Res Function(_SortState) _then) = __$SortStateCopyWithImpl;
@override @useResult
$Res call({
 SortColumn? sortColumn
});


@override $SortColumnCopyWith<$Res>? get sortColumn;

}
/// @nodoc
class __$SortStateCopyWithImpl<$Res>
    implements _$SortStateCopyWith<$Res> {
  __$SortStateCopyWithImpl(this._self, this._then);

  final _SortState _self;
  final $Res Function(_SortState) _then;

/// Create a copy of SortState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sortColumn = freezed,}) {
  return _then(_SortState(
sortColumn: freezed == sortColumn ? _self.sortColumn : sortColumn // ignore: cast_nullable_to_non_nullable
as SortColumn?,
  ));
}

/// Create a copy of SortState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SortColumnCopyWith<$Res>? get sortColumn {
    if (_self.sortColumn == null) {
    return null;
  }

  return $SortColumnCopyWith<$Res>(_self.sortColumn!, (value) {
    return _then(_self.copyWith(sortColumn: value));
  });
}
}

/// @nodoc
mixin _$SortColumn {

 int get columnId; SortDirection get direction;
/// Create a copy of SortColumn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SortColumnCopyWith<SortColumn> get copyWith => _$SortColumnCopyWithImpl<SortColumn>(this as SortColumn, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SortColumn;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SortColumn&&(identical(other.columnId, _this.columnId) || other.columnId == _this.columnId)&&(identical(other.direction, _this.direction) || other.direction == _this.direction));
}


@override
int get hashCode {
  final _this = this as SortColumn;
  return Object.hash(runtimeType,_this.columnId,_this.direction);
}

@override
String toString() {
  final _this = this as SortColumn;
  return 'SortColumn(columnId: ${_this.columnId}, direction: ${_this.direction})';
}


}

/// @nodoc
abstract mixin class $SortColumnCopyWith<$Res>  {
  factory $SortColumnCopyWith(SortColumn value, $Res Function(SortColumn) _then) = _$SortColumnCopyWithImpl;
@useResult
$Res call({
 int columnId, SortDirection direction
});




}
/// @nodoc
class _$SortColumnCopyWithImpl<$Res>
    implements $SortColumnCopyWith<$Res> {
  _$SortColumnCopyWithImpl(this._self, this._then);

  final SortColumn _self;
  final $Res Function(SortColumn) _then;

/// Create a copy of SortColumn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? columnId = null,Object? direction = null,}) {
  return _then(SortColumn(
columnId: null == columnId ? _self.columnId : columnId // ignore: cast_nullable_to_non_nullable
as int,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as SortDirection,
  ));
}

}


/// Adds pattern-matching-related methods to [SortColumn].
extension SortColumnPatterns on SortColumn {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SortColumn value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SortColumn() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SortColumn value)  $default,){
final _that = this;
switch (_that) {
case _SortColumn():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SortColumn value)?  $default,){
final _that = this;
switch (_that) {
case _SortColumn() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int columnId,  SortDirection direction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SortColumn() when $default != null:
return $default(_that.columnId,_that.direction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int columnId,  SortDirection direction)  $default,) {final _that = this;
switch (_that) {
case _SortColumn():
return $default(_that.columnId,_that.direction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int columnId,  SortDirection direction)?  $default,) {final _that = this;
switch (_that) {
case _SortColumn() when $default != null:
return $default(_that.columnId,_that.direction);case _:
  return null;

}
}

}

/// @nodoc


class _SortColumn implements SortColumn {
  const _SortColumn({required this.columnId, required this.direction});
  

@override final  int columnId;
@override final  SortDirection direction;

/// Create a copy of SortColumn
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SortColumnCopyWith<_SortColumn> get copyWith => __$SortColumnCopyWithImpl<_SortColumn>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SortColumn&&(identical(other.columnId, columnId) || other.columnId == columnId)&&(identical(other.direction, direction) || other.direction == direction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,columnId,direction);
}

@override
String toString() {
    return 'SortColumn(columnId: $columnId, direction: $direction)';
}


}

/// @nodoc
abstract mixin class _$SortColumnCopyWith<$Res> implements $SortColumnCopyWith<$Res> {
  factory _$SortColumnCopyWith(_SortColumn value, $Res Function(_SortColumn) _then) = __$SortColumnCopyWithImpl;
@override @useResult
$Res call({
 int columnId, SortDirection direction
});




}
/// @nodoc
class __$SortColumnCopyWithImpl<$Res>
    implements _$SortColumnCopyWith<$Res> {
  __$SortColumnCopyWithImpl(this._self, this._then);

  final _SortColumn _self;
  final $Res Function(_SortColumn) _then;

/// Create a copy of SortColumn
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? columnId = null,Object? direction = null,}) {
  return _then(_SortColumn(
columnId: null == columnId ? _self.columnId : columnId // ignore: cast_nullable_to_non_nullable
as int,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as SortDirection,
  ));
}


}

// dart format on
