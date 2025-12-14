package com.monitoritzaciourgencies.monitoritzaciourgencies.controller;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.PacientDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.PacientCreateDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.service.PacientService;
import com.monitoritzaciourgencies.monitoritzaciourgencies.exception.NotFoundException;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/pacient")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class PacientController {
    private final PacientService service;

    @GetMapping
    public List<PacientDto> llista() {
        return service.llista();
    }

   
    @PostMapping("/urgencia")
    public ResponseEntity<PacientDto> crearPerUrgencia() {
        return ResponseEntity.status(201).body(service.crearPerUrgencia());
    }

    
    @PutMapping("/{id}/dades")
    public ResponseEntity<PacientDto> actualitzarDades(@PathVariable Integer id, @Valid @RequestBody PacientCreateDto dto) {
        try {
            return ResponseEntity.ok(service.actualitzarDades(id, dto));
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
} 