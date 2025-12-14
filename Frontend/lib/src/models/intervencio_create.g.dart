// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intervencio_create.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntervencioCreateDto _$IntervencioCreateDtoFromJson(
        Map<String, dynamic> json) =>
    IntervencioCreateDto(
      pacientId: (json['pacientId'] as num).toInt(),
      protocolId: (json['protocolId'] as num).toInt(),
      edat: (json['edat'] as num?)?.toInt(),
      mesos: (json['mesos'] as num?)?.toInt(),
      pes: (json['pes'] as num?)?.toDouble(),
      temperatura: (json['temperatura'] as num?)?.toDouble(),
      ritmeInicial: json['ritmeInicial'] as String,
      box: json['box'] as String?,
    );

Map<String, dynamic> _$IntervencioCreateDtoToJson(
        IntervencioCreateDto instance) =>
    <String, dynamic>{
      'pacientId': instance.pacientId,
      'protocolId': instance.protocolId,
      'edat': instance.edat,
      'mesos': instance.mesos,
      'pes': instance.pes,
      'temperatura': instance.temperatura,
      'ritmeInicial': instance.ritmeInicial,
      'box': instance.box,
    };
