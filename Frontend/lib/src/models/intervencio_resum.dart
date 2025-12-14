import 'package:json_annotation/json_annotation.dart';

part 'intervencio_resum.g.dart';

@JsonSerializable()
class IntervencioResumDto {
  @JsonKey(name: 'intervencio_id')
  final int intervencioId;
  
  @JsonKey(name: 'pacient_id')
  final int pacientId;
  
  @JsonKey(name: 'pacient_nom')
  final String? pacientNom;

  @JsonKey(name: 'pacient_cognoms')
  final String? pacientCognoms;

  final String? box;

  @JsonKey(name: 'data_hora_inici')
  final DateTime dataHoraInici;

  @JsonKey(name: 'data_hora_fi')
  final DateTime? dataHoraFi;

  IntervencioResumDto({
    required this.intervencioId,
    required this.pacientId,
    this.pacientNom,
    this.pacientCognoms,
    this.box,
    required this.dataHoraInici,
    this.dataHoraFi,
  });

  factory IntervencioResumDto.fromJson(Map<String, dynamic> json) =>
      _$IntervencioResumDtoFromJson(json);
  Map<String, dynamic> toJson() => _$IntervencioResumDtoToJson(this);
}
