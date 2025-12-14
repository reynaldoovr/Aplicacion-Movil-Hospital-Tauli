package com.monitoritzaciourgencies.monitoritzaciourgencies.dto;

import jakarta.validation.constraints.Size;

public record PacientCreateDto(
    @Size(max = 50) String nom,
    @Size(max = 50) String cognoms
) {} 