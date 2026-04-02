// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'option_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OptionItemImpl _$$OptionItemImplFromJson(Map<String, dynamic> json) =>
    _$OptionItemImpl(
      label: json['label'] as String,
      value: json['value'] as String,
      disabled: json['disabled'] as bool? ?? false,
      children: (json['children'] as List<dynamic>?)
              ?.map((e) => OptionItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$OptionItemImplToJson(_$OptionItemImpl instance) =>
    <String, dynamic>{
      'label': instance.label,
      'value': instance.value,
      'disabled': instance.disabled,
      'children': instance.children.map((e) => e.toJson()).toList(),
    };
