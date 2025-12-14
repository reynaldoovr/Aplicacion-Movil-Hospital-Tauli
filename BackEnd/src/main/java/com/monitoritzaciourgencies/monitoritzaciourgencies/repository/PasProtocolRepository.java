package com.monitoritzaciourgencies.monitoritzaciourgencies.repository;

import com.monitoritzaciourgencies.monitoritzaciourgencies.model.PasProtocol;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface PasProtocolRepository extends JpaRepository<PasProtocol, Integer> {
    List<PasProtocol> findByProtocol_ProtocolIdOrderByNumeroCicle(Integer protocolId);
    Optional<PasProtocol> findByProtocol_ProtocolIdAndNumeroCicle(Integer protocolId, Integer numeroCicle);
}
