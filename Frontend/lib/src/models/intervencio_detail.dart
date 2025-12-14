import 'package:json_annotation/json_annotation.dart';

import 'tractament.dart';
import 'participant.dart';

part 'intervencio_detail.g.dart';

@JsonSerializable()
class IntervencioDetailDto {
  @JsonKey(name: 'intervencioId')
  final int intervencioId;

  @JsonKey(name: 'pacientNom')
  final String? pacientNom;

  @JsonKey(name: 'pacientCognoms')
  final String? pacientCognoms;

  @JsonKey(name: 'protocolId')
  final int? protocolId;

  @JsonKey(name: 'protocolNom')
  final String? protocolNom;

  final int? edat;

  final int? mesos;

  final double? pes;

  final double? temperatura;

  @JsonKey(name: 'ritmeInicial')
  final String ritmeInicial;

  final String? box;

  @JsonKey(name: 'dataHoraInici')
  final DateTime dataHoraInici;

  @JsonKey(name: 'dataHoraFi')
  final DateTime? dataHoraFi;

  @JsonKey(name: 'ritmeFinal')
  final String? ritmeFinal;

  @JsonKey(name: 'notesFinals')
  final String? notesFinals;

  @JsonKey(name: 'cicleActual')
  final int? cicleActual;

  @JsonKey(name: 'tractaments', defaultValue: [])
  final List<TractamentDto>? tractaments;

  @JsonKey(name: 'totalAdrenalina')
  final int? totalAdrenalina;

  @JsonKey(name: 'totalAmiodarona')
  final int? totalAmiodarona;

  @JsonKey(name: 'totalDescarregues')
  final int? totalDescarregues;

  IntervencioDetailDto({
    required this.intervencioId,
    this.pacientNom,
    this.pacientCognoms,
    this.protocolId,
    this.protocolNom,
    this.edat,
    this.mesos,
    this.pes,
    this.temperatura,
    required this.ritmeInicial,
    this.box,
    required this.dataHoraInici,
    this.dataHoraFi,
    this.ritmeFinal,
    this.notesFinals,
    this.cicleActual,
    this.tractaments,
    this.totalAdrenalina,
    this.totalAmiodarona,
    this.totalDescarregues
  });

  factory IntervencioDetailDto.fromJson(Map<String, dynamic> json) =>
      _$IntervencioDetailDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IntervencioDetailDtoToJson(this);
}
