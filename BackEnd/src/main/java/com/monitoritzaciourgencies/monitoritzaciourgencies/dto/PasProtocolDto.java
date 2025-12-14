package com.monitoritzaciourgencies.monitoritzaciourgencies.dto;

import java.util.Map;

public record PasProtocolDto(
    Integer pasProtocolId,
    Integer numeroCicle,
    String descarregues,
    String dosis,
    String farmacs,
    Map<String, Double> dosisCalculades,
    Double descarrega
) {} 