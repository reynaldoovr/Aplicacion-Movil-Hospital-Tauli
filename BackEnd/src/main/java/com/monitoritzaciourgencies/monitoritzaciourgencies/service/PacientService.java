package com.monitoritzaciourgencies.monitoritzaciourgencies.service;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.PacientDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.PacientCreateDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.Pacient;
import com.monitoritzaciourgencies.monitoritzaciourgencies.repository.PacientRepository;
import com.monitoritzaciourgencies.monitoritzaciourgencies.repository.IntervencioRepository;
import com.monitoritzaciourgencies.monitoritzaciourgencies.mapper.PacientMapper;
import com.monitoritzaciourgencies.monitoritzaciourgencies.exception.NotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class PacientService {
    private final PacientRepository repo;
    private final IntervencioRepository intervencioRepo;
    private final PacientMapper mapper;

    @Transactional(readOnly = true)
    public List<PacientDto> llista() {
        return repo.findAll().stream()
            .map(mapper::toDto)
            .toList();
    }

    @Transactional(readOnly = true)
    public PacientDto obtenirPerId(Integer id) {
        return repo.findById(id)
            .map(mapper::toDto)
            .orElseThrow(() -> new NotFoundException("Pacient no trobat amb ID: " + id));
    }

    
    @Transactional
    public PacientDto crearPerUrgencia() {
        Pacient pacient = new Pacient();
        pacient.setNom(null);
        pacient.setCognoms(null);

        Pacient guardat = repo.save(pacient);
        return mapper.toDto(guardat);
    }

    @Transactional
    public PacientDto actualitzarDades(Integer id, PacientCreateDto dto) {
        Pacient pacient = repo.findById(id)
            .orElseThrow(() -> new NotFoundException("Pacient no trobat amb ID: " + id));
            
        pacient.setNom(dto.nom());
        pacient.setCognoms(dto.cognoms());

        Pacient actualitzat = repo.save(pacient);
        return mapper.toDto(actualitzat);
    }
} 