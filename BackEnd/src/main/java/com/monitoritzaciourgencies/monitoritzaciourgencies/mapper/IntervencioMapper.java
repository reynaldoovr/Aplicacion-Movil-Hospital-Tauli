package com.monitoritzaciourgencies.monitoritzaciourgencies.mapper;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.*;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.Intervencio;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface IntervencioMapper {
  @Mapping(target = "intervencioId", ignore = true)
  @Mapping(target = "dataHoraInici", ignore = true)
  @Mapping(target = "dataHoraFi", ignore = true)
  @Mapping(target = "notesFinals", ignore = true)
  @Mapping(target = "ritmeFinal", ignore = true)
  @Mapping(target = "estat", ignore = true)
  @Mapping(target = "pacient", ignore = true)
  @Mapping(target = "protocol", ignore = true)
  @Mapping(target = "participantIntervencions", ignore = true)
  @Mapping(source = "ritmeInicial", target = "ritmeInicial")
  @Mapping(source = "box", target = "box")
  Intervencio toEntity(IntervencioCreateDto dto);

  @Mapping(target = "pacientId", source = "pacient.pacientId")
  @Mapping(target = "pacientNom", source = "pacient.nom")
  @Mapping(target = "pacientCognoms", source = "pacient.cognoms")
  @Mapping(target = "protocolId", source = "protocol.protocolId")
  @Mapping(target = "protocolNom", source = "protocol.nom")
  @Mapping(target = "edat", source = "pacient.edat")
  @Mapping(target = "mesos", source = "pacient.mesos")
  @Mapping(target = "pes", source = "pacient.pes")
  @Mapping(target = "temperatura", source = "pacient.temperatura")
  @Mapping(target = "cicleActual", constant = "1")
  @Mapping(target = "tractaments", ignore = true)
  IntervencioDetailDto toDetailDto(Intervencio intervencio);

  @Mapping(target = "intervencioId", source = "intervencioId")
  @Mapping(target = "pacientId", source = "pacient.pacientId")
  @Mapping(target = "pacientNom", source = "pacient.nom")
  @Mapping(target = "pacientCognoms", source = "pacient.cognoms")
  @Mapping(target = "box", source = "box")
  @Mapping(target = "dataHoraInici", source = "dataHoraInici")
  @Mapping(target = "dataHoraFi", source = "dataHoraFi")
  IntervencioResumDto toResumDto(Intervencio intervencio);
}
