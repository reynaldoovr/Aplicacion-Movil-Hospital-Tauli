package com.monitoritzaciourgencies.monitoritzaciourgencies.dto;

import java.time.LocalDateTime;
import java.util.List;

public record IntervencioDetailDto(
    Integer intervencioId,
    Integer pacientId,
    String pacientNom,
    String pacientCognoms,
    Integer protocolId,
    String protocolNom,
    Integer edat,
    Integer mesos,
    Double pes,
    Double temperatura,
    String ritmeInicial,
    String box,
    LocalDateTime dataHoraInici,
    LocalDateTime dataHoraFi,
    String ritmeFinal,
    String notesFinals,
    Integer cicleActual,
    List<TractamentDto> tractaments,
    Integer totalAdrenalina,
    Integer totalAmiodarona,
    Integer totalDescarregues
) {}
