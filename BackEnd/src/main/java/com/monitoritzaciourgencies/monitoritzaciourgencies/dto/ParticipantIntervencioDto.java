package com.monitoritzaciourgencies.monitoritzaciourgencies.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record ParticipantIntervencioDto(
    @NotNull Integer intervencioId,
    @NotNull Integer usuariId,
    @Size(max = 50) String rolDurantIntervencio
) {} 