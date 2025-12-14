package com.monitoritzaciourgencies.monitoritzaciourgencies.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import java.time.LocalDateTime;

public record IntervencioResumDto(
    @JsonProperty("intervencio_id") Integer intervencioId,
    @JsonProperty("pacient_id") Integer pacientId,
    @JsonProperty("pacient_nom") String pacientNom,
    @JsonProperty("pacient_cognoms") String pacientCognoms,
    String box,
    @JsonProperty("data_hora_inici") LocalDateTime dataHoraInici,
    @JsonProperty("data_hora_fi") LocalDateTime dataHoraFi
) {}
