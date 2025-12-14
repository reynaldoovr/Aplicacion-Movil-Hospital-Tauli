package com.monitoritzaciourgencies.monitoritzaciourgencies.dto;

public record ProtocolDto(
    Integer protocolId,
    String nom,
    String descripcio,
    Integer intervalMinuts
) {} 