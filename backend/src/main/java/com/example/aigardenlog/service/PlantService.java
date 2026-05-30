package com.example.aigardenlog.service;

import com.example.aigardenlog.dto.GrowthLogRequest;
import com.example.aigardenlog.dto.PlantRequest;
import com.example.aigardenlog.model.GrowthLog;
import com.example.aigardenlog.model.Plant;
import com.example.aigardenlog.repository.GrowthLogRepository;
import com.example.aigardenlog.repository.PlantRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class PlantService {
    private final PlantRepository plantRepository;
    private final GrowthLogRepository growthLogRepository;

    public PlantService(PlantRepository plantRepository, GrowthLogRepository growthLogRepository) {
        this.plantRepository = plantRepository;
        this.growthLogRepository = growthLogRepository;
    }

    public List<Plant> findAllPlants() {
        return plantRepository.findAll();
    }

    public Plant findPlant(String id) {
        return plantRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Plant not found: " + id));
    }

    public Plant createPlant(PlantRequest request) {
        Plant plant = new Plant();
        plant.setName(request.name());
        plant.setType(request.type());
        plant.setPlantedDate(request.plantedDate());
        plant.setGrowthStage(request.growthStage());
        plant.setLocation(request.location());
        plant.setNotes(request.notes());
        return plantRepository.save(plant);
    }

    public List<GrowthLog> findLogs(String plantId) {
        findPlant(plantId);
        return growthLogRepository.findByPlantIdOrderByDateDesc(plantId);
    }

    public GrowthLog createLog(String plantId, GrowthLogRequest request) {
        findPlant(plantId);

        GrowthLog log = new GrowthLog();
        log.setPlantId(plantId);
        log.setDate(request.date());
        log.setRecordType(request.recordType());
        log.setDescription(request.description());
        log.setImagePlaceholder(request.imagePlaceholder() == null ? "photo" : request.imagePlaceholder());
        log.setNotes(request.notes());
        return growthLogRepository.save(log);
    }
}
