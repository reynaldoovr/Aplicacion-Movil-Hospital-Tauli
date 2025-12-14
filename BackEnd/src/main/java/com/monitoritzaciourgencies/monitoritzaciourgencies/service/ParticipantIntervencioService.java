package com.monitoritzaciourgencies.monitoritzaciourgencies.service;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.ParticipantIntervencioDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.ParticipantIntervencioCreateDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.ParticipantIntervencio;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.ParticipantIntervencioId;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.Intervencio;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.Usuari;
import com.monitoritzaciourgencies.monitoritzaciourgencies.repository.ParticipantIntervencioRepository;
import com.monitoritzaciourgencies.monitoritzaciourgencies.repository.IntervencioRepository;
import com.monitoritzaciourgencies.monitoritzaciourgencies.repository.UsuariRepository;
import com.monitoritzaciourgencies.monitoritzaciourgencies.mapper.ParticipantIntervencioMapper;
import com.monitoritzaciourgencies.monitoritzaciourgencies.exception.NotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.HashMap;

@Service
@RequiredArgsConstructor
public class ParticipantIntervencioService {
    private final ParticipantIntervencioRepository repo;
    private final IntervencioRepository intervencioRepo;
    private final UsuariRepository usuariRepo;
    private final ParticipantIntervencioMapper mapper;

    @Transactional(readOnly = true)
    public List<ParticipantIntervencioDto> llistaPerIntervencio(Integer intervencioId) {
        return repo.findByIntervencioIntervencioId(intervencioId)
            .stream()
            .map(mapper::toDto)
            .toList();
    }

    @Transactional(readOnly = true)
    public List<ParticipantIntervencioDto> llistaPerUsuari(Integer usuariId) {
        return repo.findByUsuariUsuariId(usuariId)
            .stream()
            .map(mapper::toDto)
            .toList();
    }

    @Transactional(readOnly = true)
    public List<Map<String, Object>> llistaDetallPerIntervencio(Integer intervencioId) {
        return repo.findByIntervencioIntervencioId(intervencioId)
            .stream()
            .map(participant -> {
                Map<String, Object> detall = new HashMap<>();
                detall.put("nom", participant.getUsuari().getNom());
                detall.put("cognoms", participant.getUsuari().getCognoms());
                detall.put("rol", participant.getRolDurantIntervencio());
                return detall;
            })
            .toList();
    }

    @Transactional
    public ParticipantIntervencioDto crear(ParticipantIntervencioCreateDto dto) {
        Intervencio intervencio = intervencioRepo.findById(dto.intervencioId())
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada amb ID: " + dto.intervencioId()));
        
        Usuari usuari = usuariRepo.findById(dto.usuariId())
            .orElseThrow(() -> new NotFoundException("Usuari no trobat amb ID: " + dto.usuariId()));

        ParticipantIntervencio participant = new ParticipantIntervencio();
        participant.setIntervencio(intervencio);
        participant.setUsuari(usuari);
        participant.setRolDurantIntervencio(dto.rolDurantIntervencio());

        ParticipantIntervencio guardat = repo.save(participant);
        return mapper.toDto(guardat);
    }

    @Transactional
    public void eliminar(Integer intervencioId, Integer usuariId) {
        Intervencio intervencio = intervencioRepo.findById(intervencioId)
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada amb ID: " + intervencioId));
        
        Usuari usuari = usuariRepo.findById(usuariId)
            .orElseThrow(() -> new NotFoundException("Usuari no trobat amb ID: " + usuariId));

        ParticipantIntervencioId id = new ParticipantIntervencioId(intervencio, usuari);
        repo.deleteById(id);
    }
} 