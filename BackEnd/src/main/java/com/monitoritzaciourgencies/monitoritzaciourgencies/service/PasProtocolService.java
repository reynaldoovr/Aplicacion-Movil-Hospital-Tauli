package com.monitoritzaciourgencies.monitoritzaciourgencies.service;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.PasProtocolDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.PasProtocolCreateDto;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.PasProtocol;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.Protocol;
import com.monitoritzaciourgencies.monitoritzaciourgencies.repository.PasProtocolRepository;
import com.monitoritzaciourgencies.monitoritzaciourgencies.repository.ProtocolRepository;
import com.monitoritzaciourgencies.monitoritzaciourgencies.repository.TractamentRepository;
import com.monitoritzaciourgencies.monitoritzaciourgencies.mapper.PasProtocolMapper;
import com.monitoritzaciourgencies.monitoritzaciourgencies.exception.NotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class PasProtocolService {
    private final PasProtocolRepository repo;
    private final ProtocolRepository protocolRepo;
    private final TractamentRepository tractamentRepo;
    private final PasProtocolMapper mapper;

    @Transactional(readOnly = true)
    public List<PasProtocolDto> llistaPerProtocol(Integer protocolId) {
        return repo.findByProtocol_ProtocolIdOrderByNumeroCicle(protocolId)
            .stream()
            .map(mapper::toDto)
            .toList();
    }
} 