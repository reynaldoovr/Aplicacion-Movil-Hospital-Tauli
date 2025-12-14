package com.monitoritzaciourgencies.monitoritzaciourgencies.mapper;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.PasProtocolDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.PasProtocol;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface PasProtocolMapper {
    @Mapping(target = "dosisCalculades", ignore = true)
    @Mapping(target = "descarrega", ignore = true)
    PasProtocolDto toDto(PasProtocol pasProtocol);
} 