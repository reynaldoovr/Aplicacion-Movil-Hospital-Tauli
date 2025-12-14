// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intervencio_resum.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntervencioResumDto _$IntervencioResumDtoFromJson(Map<String, dynamic> json) =>
    IntervencioResumDto(
      intervencioId: (json['intervencio_id'] as num).toInt(),
      pacientId: (json['pacient_id'] as num).toInt(),
      pacientNom: json['pacient_nom'] as String?,
      pacientCognoms: json['pacient_cognoms'] as String?,
      box: json['box'] as String?,
      dataHoraInici: DateTime.parse(json['data_hora_inici'] as String),
      dataHoraFi: json['data_hora_fi'] == null
          ? null
          : DateTime.parse(json['data_hora_fi'] as String),
    );

Map<String, dynamic> _$IntervencioResumDtoToJson(
        IntervencioResumDto instance) =>
    <String, dynamic>{
      'intervencio_id': instance.intervencioId,
      'pacient_id': instance.pacientId,
      'pacient_nom': instance.pacientNom,
      'pacient_cognoms': instance.pacientCognoms,
      'box': instance.box,
      'data_hora_inici': instance.dataHoraInici.toIso8601String(),
      'data_hora_fi': instance.dataHoraFi?.toIso8601String(),
    };
