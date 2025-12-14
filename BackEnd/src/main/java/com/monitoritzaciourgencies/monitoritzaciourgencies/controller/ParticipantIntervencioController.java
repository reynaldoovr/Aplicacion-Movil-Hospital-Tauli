package com.monitoritzaciourgencies.monitoritzaciourgencies.controller;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.ParticipantIntervencioDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.ParticipantIntervencioCreateDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.service.ParticipantIntervencioService;
import com.monitoritzaciourgencies.monitoritzaciourgencies.exception.NotFoundException;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/participants-intervencio")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class ParticipantIntervencioController {
    private final ParticipantIntervencioService service;

    @GetMapping("/intervencio/{id}")
    public ResponseEntity<List<ParticipantIntervencioDto>> llistaPerIntervencio(@PathVariable Integer id) {
        try {
            return ResponseEntity.ok(service.llistaPerIntervencio(id));
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @GetMapping("/usuari/{id}")
    public ResponseEntity<List<ParticipantIntervencioDto>> llistaPerUsuari(@PathVariable Integer id) {
        try {
            return ResponseEntity.ok(service.llistaPerUsuari(id));
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @GetMapping("/intervencio/{id}/detall")
    public ResponseEntity<List<Map<String, Object>>> llistaDetallPerIntervencio(@PathVariable Integer id) {
        try {
            return ResponseEntity.ok(service.llistaDetallPerIntervencio(id));
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @PostMapping
    public ResponseEntity<ParticipantIntervencioDto> crear(@Valid @RequestBody ParticipantIntervencioCreateDto dto) {
        try {
            return ResponseEntity.status(201).body(service.crear(dto));
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @DeleteMapping("/{intervencioId}/{usuariId}")
    public ResponseEntity<Void> eliminar(
        @PathVariable Integer intervencioId,
        @PathVariable Integer usuariId
    ) {
        try {
            service.eliminar(intervencioId, usuariId);
            return ResponseEntity.ok().build();
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
} 