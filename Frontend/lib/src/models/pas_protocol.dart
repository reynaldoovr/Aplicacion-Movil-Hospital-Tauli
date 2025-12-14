import 'package:json_annotation/json_annotation.dart';

part 'pas_protocol.g.dart';

@JsonSerializable()
class PasProtocolDto {
  @JsonKey(name: 'pasProtocolId')
  final int pasProtocolId;
  
  @JsonKey(name: 'numeroCicle')
  final int numeroCicle;
  
  final String? descarregues;
  final String? dosis;
  final String? farmacs;
  
  @JsonKey(name: 'dosisCalculades')
  final Map<String, double>? dosisCalculades;
  
  @JsonKey(name: 'descarrega')
  final double? descarrega;

  PasProtocolDto({
    required this.pasProtocolId,
    required this.numeroCicle,
    this.descarregues,
    this.dosis,
    this.farmacs,
    this.dosisCalculades,
    this.descarrega,
  });

  factory PasProtocolDto.fromJson(Map<String, dynamic> json) => _$PasProtocolDtoFromJson(json);
  Map<String, dynamic> toJson() => _$PasProtocolDtoToJson(this);
} 