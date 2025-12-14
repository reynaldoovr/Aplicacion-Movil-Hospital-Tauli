package com.monitoritzaciourgencies.monitoritzaciourgencies.repository;

import com.monitoritzaciourgencies.monitoritzaciourgencies.model.ParticipantIntervencio;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.ParticipantIntervencioId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface ParticipantIntervencioRepository extends JpaRepository<ParticipantIntervencio, ParticipantIntervencioId> {
    void deleteByIntervencioIntervencioId(Integer intervencioId);
    List<ParticipantIntervencio> findByIntervencioIntervencioId(Integer intervencioId);
    List<ParticipantIntervencio> findByUsuariUsuariId(Integer usuariId);
} 