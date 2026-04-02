// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'option_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

OptionItem _$OptionItemFromJson(Map<String, dynamic> json) {
  return _OptionItem.fromJson(json);
}

/// @nodoc
mixin _$OptionItem {
  /// 显示文本
  String get label => throw _privateConstructorUsedError;

  /// 选项值
  String get value => throw _privateConstructorUsedError;

  /// 是否禁用
  bool get disabled => throw _privateConstructorUsedError;

  /// 子选项（树形结构）
  List<OptionItem> get children => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $OptionItemCopyWith<OptionItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OptionItemCopyWith<$Res> {
  factory $OptionItemCopyWith(
          OptionItem value, $Res Function(OptionItem) then) =
      _$OptionItemCopyWithImpl<$Res, OptionItem>;
  @useResult
  $Res call(
      {String label, String value, bool disabled, List<OptionItem> children});
}

/// @nodoc
class _$OptionItemCopyWithImpl<$Res, $Val extends OptionItem>
    implements $OptionItemCopyWith<$Res> {
  _$OptionItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? label = null,
    Object? value = null,
    Object? disabled = null,
    Object? children = null,
  }) {
    return _then(_value.copyWith(
      label: null == label
          ? _value.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
      disabled: null == disabled
          ? _value.disabled
          : disabled // ignore: cast_nullable_to_non_nullable
              as bool,
      children: null == children
          ? _value.children
          : children // ignore: cast_nullable_to_non_nullable
              as List<OptionItem>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OptionItemImplCopyWith<$Res>
    implements $OptionItemCopyWith<$Res> {
  factory _$$OptionItemImplCopyWith(
          _$OptionItemImpl value, $Res Function(_$OptionItemImpl) then) =
      __$$OptionItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String label, String value, bool disabled, List<OptionItem> children});
}

/// @nodoc
class __$$OptionItemImplCopyWithImpl<$Res>
    extends _$OptionItemCopyWithImpl<$Res, _$OptionItemImpl>
    implements _$$OptionItemImplCopyWith<$Res> {
  __$$OptionItemImplCopyWithImpl(
      _$OptionItemImpl _value, $Res Function(_$OptionItemImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? label = null,
    Object? value = null,
    Object? disabled = null,
    Object? children = null,
  }) {
    return _then(_$OptionItemImpl(
      label: null == label
          ? _value.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
      disabled: null == disabled
          ? _value.disabled
          : disabled // ignore: cast_nullable_to_non_nullable
              as bool,
      children: null == children
          ? _value._children
          : children // ignore: cast_nullable_to_non_nullable
              as List<OptionItem>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$OptionItemImpl implements _OptionItem {
  const _$OptionItemImpl(
      {required this.label,
      required this.value,
      this.disabled = false,
      final List<OptionItem> children = const []})
      : _children = children;

  factory _$OptionItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$OptionItemImplFromJson(json);

  /// 显示文本
  @override
  final String label;

  /// 选项值
  @override
  final String value;

  /// 是否禁用
  @override
  @JsonKey()
  final bool disabled;

  /// 子选项（树形结构）
  final List<OptionItem> _children;

  /// 子选项（树形结构）
  @override
  @JsonKey()
  List<OptionItem> get children {
    if (_children is EqualUnmodifiableListView) return _children;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_children);
  }

  @override
  String toString() {
    return 'OptionItem(label: $label, value: $value, disabled: $disabled, children: $children)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OptionItemImpl &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.disabled, disabled) ||
                other.disabled == disabled) &&
            const DeepCollectionEquality().equals(other._children, _children));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, label, value, disabled,
      const DeepCollectionEquality().hash(_children));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$OptionItemImplCopyWith<_$OptionItemImpl> get copyWith =>
      __$$OptionItemImplCopyWithImpl<_$OptionItemImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OptionItemImplToJson(
      this,
    );
  }
}

abstract class _OptionItem implements OptionItem {
  const factory _OptionItem(
      {required final String label,
      required final String value,
      final bool disabled,
      final List<OptionItem> children}) = _$OptionItemImpl;

  factory _OptionItem.fromJson(Map<String, dynamic> json) =
      _$OptionItemImpl.fromJson;

  @override

  /// 显示文本
  String get label;
  @override

  /// 选项值
  String get value;
  @override

  /// 是否禁用
  bool get disabled;
  @override

  /// 子选项（树形结构）
  List<OptionItem> get children;
  @override
  @JsonKey(ignore: true)
  _$$OptionItemImplCopyWith<_$OptionItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
