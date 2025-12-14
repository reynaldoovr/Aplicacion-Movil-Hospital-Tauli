package com.monitoritzaciourgencies.monitoritzaciourgencies.repository;

import com.monitoritzaciourgencies.monitoritzaciourgencies.model.Pacient;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PacientRepository extends JpaRepository<Pacient, Integer> {
}
