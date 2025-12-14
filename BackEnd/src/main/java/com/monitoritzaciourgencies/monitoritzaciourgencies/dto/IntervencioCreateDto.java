package com.monitoritzaciourgencies.monitoritzaciourgencies.dto;

import jakarta.validation.constraints.*;

public record IntervencioCreateDto(
    @NotNull Integer pacientId,
    @NotNull Integer protocolId,
    Integer edat,
    Integer mesos,
    @PositiveOrZero Double pes,
    Double temperatura,
    @NotBlank String ritmeInicial,
    String box
) {}
