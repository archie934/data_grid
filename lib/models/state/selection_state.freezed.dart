// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'selection_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SelectionState {

 Set<double> get selectedRowIds; double? get focusedRowId; List<String> get focusedCells; SelectionMode get mode;
/// Create a copy of SelectionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectionStateCopyWith<SelectionState> get copyWith => _$SelectionStateCopyWithImpl<SelectionState>(this as SelectionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SelectionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectionState&&const DeepCollectionEquality().equals(other.selectedRowIds, _this.selectedRowIds)&&(identical(other.focusedRowId, _this.focusedRowId) || other.focusedRowId == _this.focusedRowId)&&const DeepCollectionEquality().equals(other.focusedCells, _this.focusedCells)&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}


@override
int get hashCode {
  final _this = this as SelectionState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.selectedRowIds),_this.focusedRowId,const DeepCollectionEquality().hash(_this.focusedCells),_this.mode);
}

@override
String toString() {
  final _this = this as SelectionState;
  return 'SelectionState(selectedRowIds: ${_this.selectedRowIds}, focusedRowId: ${_this.focusedRowId}, focusedCells: ${_this.focusedCells}, mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $SelectionStateCopyWith<$Res>  {
  factory $SelectionStateCopyWith(SelectionState value, $Res Function(SelectionState) _then) = _$SelectionStateCopyWithImpl;
@useResult
$Res call({
 Set<double> selectedRowIds, double? focusedRowId, List<String> focusedCells, SelectionMode mode
});




}
/// @nodoc
class _$SelectionStateCopyWithImpl<$Res>
    implements $SelectionStateCopyWith<$Res> {
  _$SelectionStateCopyWithImpl(this._self, this._then);

  final SelectionState _self;
  final $Res Function(SelectionState) _then;

/// Create a copy of SelectionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selectedRowIds = null,Object? focusedRowId = freezed,Object? focusedCells = null,Object? mode = null,}) {
  return _then(SelectionState(
selectedRowIds: null == selectedRowIds ? _self.selectedRowIds : selectedRowIds // ignore: cast_nullable_to_non_nullable
as Set<double>,focusedRowId: freezed == focusedRowId ? _self.focusedRowId : focusedRowId // ignore: cast_nullable_to_non_nullable
as double?,focusedCells: null == focusedCells ? _self.focusedCells : focusedCells // ignore: cast_nullable_to_non_nullable
as List<String>,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as SelectionMode,
  ));
}

}


/// Adds pattern-matching-related methods to [SelectionState].
extension SelectionStatePatterns on SelectionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SelectionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SelectionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SelectionState value)  $default,){
final _that = this;
switch (_that) {
case _SelectionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SelectionState value)?  $default,){
final _that = this;
switch (_that) {
case _SelectionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<double> selectedRowIds,  double? focusedRowId,  List<String> focusedCells,  SelectionMode mode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SelectionState() when $default != null:
return $default(_that.selectedRowIds,_that.focusedRowId,_that.focusedCells,_that.mode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<double> selectedRowIds,  double? focusedRowId,  List<String> focusedCells,  SelectionMode mode)  $default,) {final _that = this;
switch (_that) {
case _SelectionState():
return $default(_that.selectedRowIds,_that.focusedRowId,_that.focusedCells,_that.mode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<double> selectedRowIds,  double? focusedRowId,  List<String> focusedCells,  SelectionMode mode)?  $default,) {final _that = this;
switch (_that) {
case _SelectionState() when $default != null:
return $default(_that.selectedRowIds,_that.focusedRowId,_that.focusedCells,_that.mode);case _:
  return null;

}
}

}

/// @nodoc


class _SelectionState extends SelectionState {
  const _SelectionState({required  Set<double> selectedRowIds, this.focusedRowId,  List<String> focusedCells = const [], required this.mode}): _selectedRowIds = selectedRowIds,_focusedCells = focusedCells,super._();
  

 final  Set<double> _selectedRowIds;
@override Set<double> get selectedRowIds {
  if (_selectedRowIds is EqualUnmodifiableSetView) return _selectedRowIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selectedRowIds);
}

@override final  double? focusedRowId;
 final  List<String> _focusedCells;
@override@JsonKey() List<String> get focusedCells {
  if (_focusedCells is EqualUnmodifiableListView) return _focusedCells;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_focusedCells);
}

@override final  SelectionMode mode;

/// Create a copy of SelectionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SelectionStateCopyWith<_SelectionState> get copyWith => __$SelectionStateCopyWithImpl<_SelectionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SelectionState&&const DeepCollectionEquality().equals(other.selectedRowIds, _selectedRowIds)&&(identical(other.focusedRowId, focusedRowId) || other.focusedRowId == focusedRowId)&&const DeepCollectionEquality().equals(other.focusedCells, _focusedCells)&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_selectedRowIds),focusedRowId,const DeepCollectionEquality().hash(_focusedCells),mode);
}

@override
String toString() {
    return 'SelectionState(selectedRowIds: $selectedRowIds, focusedRowId: $focusedRowId, focusedCells: $focusedCells, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$SelectionStateCopyWith<$Res> implements $SelectionStateCopyWith<$Res> {
  factory _$SelectionStateCopyWith(_SelectionState value, $Res Function(_SelectionState) _then) = __$SelectionStateCopyWithImpl;
@override @useResult
$Res call({
 Set<double> selectedRowIds, double? focusedRowId, List<String> focusedCells, SelectionMode mode
});




}
/// @nodoc
class __$SelectionStateCopyWithImpl<$Res>
    implements _$SelectionStateCopyWith<$Res> {
  __$SelectionStateCopyWithImpl(this._self, this._then);

  final _SelectionState _self;
  final $Res Function(_SelectionState) _then;

/// Create a copy of SelectionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selectedRowIds = null,Object? focusedRowId = freezed,Object? focusedCells = null,Object? mode = null,}) {
  return _then(_SelectionState(
selectedRowIds: null == selectedRowIds ? _self._selectedRowIds : selectedRowIds // ignore: cast_nullable_to_non_nullable
as Set<double>,focusedRowId: freezed == focusedRowId ? _self.focusedRowId : focusedRowId // ignore: cast_nullable_to_non_nullable
as double?,focusedCells: null == focusedCells ? _self._focusedCells : focusedCells // ignore: cast_nullable_to_non_nullable
as List<String>,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as SelectionMode,
  ));
}


}

// dart format on
