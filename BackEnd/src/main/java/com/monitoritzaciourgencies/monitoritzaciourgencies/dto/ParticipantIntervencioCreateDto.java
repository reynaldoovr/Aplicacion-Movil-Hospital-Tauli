package com.monitoritzaciourgencies.monitoritzaciourgencies.dto;

import jakarta.validation.constraints.NotNull;

public record ParticipantIntervencioCreateDto(
    @NotNull(message = "L'ID de la intervenció no pot ser null")
    Integer intervencioId,
    
    @NotNull(message = "L'ID de l'usuari no pot ser null")
    Integer usuariId,
    
    @NotNull(message = "El rol no pot ser null")
    String rolDurantIntervencio
) {} 