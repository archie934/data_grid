// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupState {

 List<int> get groupedColumnIds; Map<String, bool> get expandedGroups;
/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupStateCopyWith<GroupState> get copyWith => _$GroupStateCopyWithImpl<GroupState>(this as GroupState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupState&&const DeepCollectionEquality().equals(other.groupedColumnIds, _this.groupedColumnIds)&&const DeepCollectionEquality().equals(other.expandedGroups, _this.expandedGroups));
}


@override
int get hashCode {
  final _this = this as GroupState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.groupedColumnIds),const DeepCollectionEquality().hash(_this.expandedGroups));
}

@override
String toString() {
  final _this = this as GroupState;
  return 'GroupState(groupedColumnIds: ${_this.groupedColumnIds}, expandedGroups: ${_this.expandedGroups})';
}


}

/// @nodoc
abstract mixin class $GroupStateCopyWith<$Res>  {
  factory $GroupStateCopyWith(GroupState value, $Res Function(GroupState) _then) = _$GroupStateCopyWithImpl;
@useResult
$Res call({
 List<int> groupedColumnIds, Map<String, bool> expandedGroups
});




}
/// @nodoc
class _$GroupStateCopyWithImpl<$Res>
    implements $GroupStateCopyWith<$Res> {
  _$GroupStateCopyWithImpl(this._self, this._then);

  final GroupState _self;
  final $Res Function(GroupState) _then;

/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupedColumnIds = null,Object? expandedGroups = null,}) {
  return _then(GroupState(
groupedColumnIds: null == groupedColumnIds ? _self.groupedColumnIds : groupedColumnIds // ignore: cast_nullable_to_non_nullable
as List<int>,expandedGroups: null == expandedGroups ? _self.expandedGroups : expandedGroups // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupState].
extension GroupStatePatterns on GroupState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupState value)  $default,){
final _that = this;
switch (_that) {
case _GroupState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupState value)?  $default,){
final _that = this;
switch (_that) {
case _GroupState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<int> groupedColumnIds,  Map<String, bool> expandedGroups)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupState() when $default != null:
return $default(_that.groupedColumnIds,_that.expandedGroups);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<int> groupedColumnIds,  Map<String, bool> expandedGroups)  $default,) {final _that = this;
switch (_that) {
case _GroupState():
return $default(_that.groupedColumnIds,_that.expandedGroups);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<int> groupedColumnIds,  Map<String, bool> expandedGroups)?  $default,) {final _that = this;
switch (_that) {
case _GroupState() when $default != null:
return $default(_that.groupedColumnIds,_that.expandedGroups);case _:
  return null;

}
}

}

/// @nodoc


class _GroupState extends GroupState {
  const _GroupState({required  List<int> groupedColumnIds, required  Map<String, bool> expandedGroups}): _groupedColumnIds = groupedColumnIds,_expandedGroups = expandedGroups,super._();
  

 final  List<int> _groupedColumnIds;
@override List<int> get groupedColumnIds {
  if (_groupedColumnIds is EqualUnmodifiableListView) return _groupedColumnIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groupedColumnIds);
}

 final  Map<String, bool> _expandedGroups;
@override Map<String, bool> get expandedGroups {
  if (_expandedGroups is EqualUnmodifiableMapView) return _expandedGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_expandedGroups);
}


/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupStateCopyWith<_GroupState> get copyWith => __$GroupStateCopyWithImpl<_GroupState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupState&&const DeepCollectionEquality().equals(other.groupedColumnIds, _groupedColumnIds)&&const DeepCollectionEquality().equals(other.expandedGroups, _expandedGroups));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_groupedColumnIds),const DeepCollectionEquality().hash(_expandedGroups));
}

@override
String toString() {
    return 'GroupState(groupedColumnIds: $groupedColumnIds, expandedGroups: $expandedGroups)';
}


}

/// @nodoc
abstract mixin class _$GroupStateCopyWith<$Res> implements $GroupStateCopyWith<$Res> {
  factory _$GroupStateCopyWith(_GroupState value, $Res Function(_GroupState) _then) = __$GroupStateCopyWithImpl;
@override @useResult
$Res call({
 List<int> groupedColumnIds, Map<String, bool> expandedGroups
});




}
/// @nodoc
class __$GroupStateCopyWithImpl<$Res>
    implements _$GroupStateCopyWith<$Res> {
  __$GroupStateCopyWithImpl(this._self, this._then);

  final _GroupState _self;
  final $Res Function(_GroupState) _then;

/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupedColumnIds = null,Object? expandedGroups = null,}) {
  return _then(_GroupState(
groupedColumnIds: null == groupedColumnIds ? _self._groupedColumnIds : groupedColumnIds // ignore: cast_nullable_to_non_nullable
as List<int>,expandedGroups: null == expandedGroups ? _self._expandedGroups : expandedGroups // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}


}

// dart format on
