package com.example.aigardenlog.repository;

import com.example.aigardenlog.model.GrowthLog;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface GrowthLogRepository extends JpaRepository<GrowthLog, String> {
    List<GrowthLog> findByPlantIdOrderByDateDesc(String plantId);
}
