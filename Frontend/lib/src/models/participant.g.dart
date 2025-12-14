// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participant.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipantDto _$ParticipantDtoFromJson(Map<String, dynamic> json) =>
    ParticipantDto(
      usuariId: (json['usuariId'] as num).toInt(),
      rolDurantIntervencio: json['rolDurantIntervencio'] as String,
    );

Map<String, dynamic> _$ParticipantDtoToJson(ParticipantDto instance) =>
    <String, dynamic>{
      'usuariId': instance.usuariId,
      'rolDurantIntervencio': instance.rolDurantIntervencio,
    };
