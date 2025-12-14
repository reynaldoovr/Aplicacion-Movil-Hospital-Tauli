// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pas_protocol.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasProtocolDto _$PasProtocolDtoFromJson(Map<String, dynamic> json) =>
    PasProtocolDto(
      pasProtocolId: (json['pasProtocolId'] as num).toInt(),
      numeroCicle: (json['numeroCicle'] as num).toInt(),
      descarregues: json['descarregues'] as String?,
      dosis: json['dosis'] as String?,
      farmacs: json['farmacs'] as String?,
      dosisCalculades: (json['dosisCalculades'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      descarrega: (json['descarrega'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PasProtocolDtoToJson(PasProtocolDto instance) =>
    <String, dynamic>{
      'pasProtocolId': instance.pasProtocolId,
      'numeroCicle': instance.numeroCicle,
      'descarregues': instance.descarregues,
      'dosis': instance.dosis,
      'farmacs': instance.farmacs,
      'dosisCalculades': instance.dosisCalculades,
      'descarrega': instance.descarrega,
    };
