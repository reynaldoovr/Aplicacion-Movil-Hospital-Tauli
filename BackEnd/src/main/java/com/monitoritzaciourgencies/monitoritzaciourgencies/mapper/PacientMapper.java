package com.monitoritzaciourgencies.monitoritzaciourgencies.mapper;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.PacientDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.Pacient;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface PacientMapper {
    PacientDto toDto(Pacient pacient);
} 