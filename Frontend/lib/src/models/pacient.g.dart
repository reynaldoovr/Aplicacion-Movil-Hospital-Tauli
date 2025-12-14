// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pacient.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Pacient _$PacientFromJson(Map<String, dynamic> json) => Pacient(
      id: (json['pacientId'] as num).toInt(),
      nom: json['nom'] as String?,
      cognoms: json['cognoms'] as String?,
      edat: (json['edat'] as num?)?.toInt(),
      pes: (json['pes'] as num?)?.toDouble(),
      temperatura: (json['temperatura'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PacientToJson(Pacient instance) => <String, dynamic>{
      'pacientId': instance.id,
      'nom': instance.nom,
      'cognoms': instance.cognoms,
      'edat': instance.edat,
      'pes': instance.pes,
      'temperatura': instance.temperatura,
    };
