import 'package:json_annotation/json_annotation.dart';

part 'intervencio_create.g.dart';

@JsonSerializable()
class IntervencioCreateDto {
  final int pacientId;
  final int protocolId;
  final int? edat;
  final int? mesos;
  final double? pes;
  final double? temperatura;
  final String ritmeInicial;
  final String? box;

  IntervencioCreateDto({
    required this.pacientId,
    required this.protocolId,
    this.edat,
    this.mesos,
    this.pes,
    this.temperatura,
    required this.ritmeInicial,
    this.box,
  });

  factory IntervencioCreateDto.fromJson(Map<String, dynamic> json) =>
      _$IntervencioCreateDtoFromJson(json);
  Map<String, dynamic> toJson() => _$IntervencioCreateDtoToJson(this);
}
