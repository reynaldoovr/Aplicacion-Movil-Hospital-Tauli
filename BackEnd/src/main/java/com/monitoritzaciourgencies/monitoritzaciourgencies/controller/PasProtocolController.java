package com.monitoritzaciourgencies.monitoritzaciourgencies.controller;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.PasProtocolDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.service.PasProtocolService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/pasos-protocol")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class PasProtocolController {
    private final PasProtocolService service;

    @GetMapping("/protocol/{protocolId}")
    public ResponseEntity<List<PasProtocolDto>> llistaPerProtocol(@PathVariable Integer protocolId) {
        try {
            return ResponseEntity.ok(service.llistaPerProtocol(protocolId));
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
} 