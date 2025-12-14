import 'package:json_annotation/json_annotation.dart';

part 'pacient.g.dart';

@JsonSerializable()
class Pacient {
  @JsonKey(name: 'pacientId')
  final int id;

  @JsonKey(name: 'nom')
  final String? nom;

  @JsonKey(name: 'cognoms')
  final String? cognoms;

  @JsonKey(name: 'edat')
  final int? edat;

  @JsonKey(name: 'pes')
  final double? pes;

  @JsonKey(name: 'temperatura')
  final double? temperatura;

  Pacient({
    required this.id,
    this.nom,
    this.cognoms,
    this.edat,
    this.pes,
    this.temperatura,
  });

  factory Pacient.fromJson(Map<String, dynamic> json) =>
      _$PacientFromJson(json);

  Map<String, dynamic> toJson() => _$PacientToJson(this);
}
