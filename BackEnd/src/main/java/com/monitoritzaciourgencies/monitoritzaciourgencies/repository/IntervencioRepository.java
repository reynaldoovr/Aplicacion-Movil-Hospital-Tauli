package com.monitoritzaciourgencies.monitoritzaciourgencies.repository;

import com.monitoritzaciourgencies.monitoritzaciourgencies.model.Intervencio;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface IntervencioRepository extends JpaRepository<Intervencio, Integer> {
    List<Intervencio> findByEstat(String estat);
}
