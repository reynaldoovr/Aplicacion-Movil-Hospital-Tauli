package com.monitoritzaciourgencies.monitoritzaciourgencies.controller;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.*;
import com.monitoritzaciourgencies.monitoritzaciourgencies.service.IntervencioService;
import com.monitoritzaciourgencies.monitoritzaciourgencies.exception.NotFoundException;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/intervencions")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class IntervencioController {
    private final IntervencioService service;

    @PostMapping
    public ResponseEntity<IntervencioDetailDto> crear(@Valid @RequestBody IntervencioCreateDto dto) {
        try {
            return ResponseEntity.status(201).body(service.crear(dto));
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @GetMapping("/{id}")
    public ResponseEntity<IntervencioDetailDto> obtenir(@PathVariable Integer id) {
        try {
            return ResponseEntity.ok(service.obtenir(id));
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @PostMapping("/{id}/events")
    public ResponseEntity<Void> registrarEvent(@PathVariable Integer id, @Valid @RequestBody EventCreateDto dto) {
        try {
            service.registrarEvent(id, dto);
            return ResponseEntity.status(201).build();
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @PostMapping("/{id}/tancar")
    public ResponseEntity<RegistreIntervencioDto> tancarIntervencio(
        @PathVariable Integer id,
        @Valid @RequestBody TancarIntervencioDto dto
    ) {
        try {
            return ResponseEntity.ok(service.tancarIntervencio(id, dto));
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (IllegalStateException e) {
            return ResponseEntity.status(409).build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @GetMapping("/{id}/registre")
    public ResponseEntity<RegistreIntervencioDto> obtenirRegistre(@PathVariable Integer id) {
        try {
            return ResponseEntity.ok(service.obtenirRegistreComplet(id));
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @GetMapping("/{id}/pas-actual")
    public ResponseEntity<PasProtocolDto> obtenirPasActual(@PathVariable Integer id) {
        try {
            PasProtocolDto pas = service.obtenirPasActual(id);
            if (pas == null) {
                return ResponseEntity.notFound().build();
            }
            return ResponseEntity.ok(pas);
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @GetMapping("/{id}/seguen-pas")
    public ResponseEntity<PasProtocolDto> obtenirSeguenPas(@PathVariable Integer id) {
        try {
            PasProtocolDto pas = service.obtenirSeguenPas(id);
            if (pas == null) {
                return ResponseEntity.notFound().build();
            }
            return ResponseEntity.ok(pas);
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @PutMapping("/{id}/canviar-protocol/{nouProtocolId}")
    public ResponseEntity<IntervencioDetailDto> canviarProtocol(
        @PathVariable Integer id, 
        @PathVariable Integer nouProtocolId
    ) {
        try {
            return ResponseEntity.ok(service.canviarProtocol(id, nouProtocolId));
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (IllegalStateException e) {
            return ResponseEntity.status(409).build(); 
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @PutMapping("/{id}/dades-adicionals")
    public ResponseEntity<Void> actualitzarDadesAdicionals(
        @PathVariable Integer id,
        @Valid @RequestBody TancarIntervencioDto dto
    ) {
        try {
            service.actualitzarDadesAdicionals(id, dto);
            return ResponseEntity.ok().build();
        } catch (NotFoundException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @GetMapping
    public ResponseEntity<List<IntervencioResumDto>> llista() {
        return ResponseEntity.ok(service.llista());
    }
}
