package com.monitoritzaciourgencies.monitoritzaciourgencies.mapper;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.ParticipantIntervencioDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.ParticipantIntervencio;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface ParticipantIntervencioMapper {
    @Mapping(target = "intervencioId", source = "intervencio.intervencioId")
    @Mapping(target = "usuariId", source = "usuari.usuariId")
    ParticipantIntervencioDto toDto(ParticipantIntervencio participantIntervencio);
} 