// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intervencio_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntervencioDetailDto _$IntervencioDetailDtoFromJson(
        Map<String, dynamic> json) =>
    IntervencioDetailDto(
      intervencioId: (json['intervencioId'] as num).toInt(),
      pacientNom: json['pacientNom'] as String?,
      pacientCognoms: json['pacientCognoms'] as String?,
      protocolId: (json['protocolId'] as num?)?.toInt(),
      protocolNom: json['protocolNom'] as String?,
      edat: (json['edat'] as num?)?.toInt(),
      mesos: (json['mesos'] as num?)?.toInt(),
      pes: (json['pes'] as num?)?.toDouble(),
      temperatura: (json['temperatura'] as num?)?.toDouble(),
      ritmeInicial: json['ritmeInicial'] as String,
      box: json['box'] as String?,
      dataHoraInici: DateTime.parse(json['dataHoraInici'] as String),
      dataHoraFi: json['dataHoraFi'] == null
          ? null
          : DateTime.parse(json['dataHoraFi'] as String),
      ritmeFinal: json['ritmeFinal'] as String?,
      notesFinals: json['notesFinals'] as String?,
      cicleActual: (json['cicleActual'] as num?)?.toInt(),
      tractaments: (json['tractaments'] as List<dynamic>?)
              ?.map((e) => TractamentDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalAdrenalina: (json['totalAdrenalina'] as num?)?.toInt(),
      totalAmiodarona: (json['totalAmiodarona'] as num?)?.toInt(),
      totalDescarregues: (json['totalDescarregues'] as num?)?.toInt(),
    );

Map<String, dynamic> _$IntervencioDetailDtoToJson(
        IntervencioDetailDto instance) =>
    <String, dynamic>{
      'intervencioId': instance.intervencioId,
      'pacientNom': instance.pacientNom,
      'pacientCognoms': instance.pacientCognoms,
      'protocolId': instance.protocolId,
      'protocolNom': instance.protocolNom,
      'edat': instance.edat,
      'mesos': instance.mesos,
      'pes': instance.pes,
      'temperatura': instance.temperatura,
      'ritmeInicial': instance.ritmeInicial,
      'box': instance.box,
      'dataHoraInici': instance.dataHoraInici.toIso8601String(),
      'dataHoraFi': instance.dataHoraFi?.toIso8601String(),
      'ritmeFinal': instance.ritmeFinal,
      'notesFinals': instance.notesFinals,
      'cicleActual': instance.cicleActual,
      'tractaments': instance.tractaments,
      'totalAdrenalina': instance.totalAdrenalina,
      'totalAmiodarona': instance.totalAmiodarona,
      'totalDescarregues': instance.totalDescarregues,
    };
