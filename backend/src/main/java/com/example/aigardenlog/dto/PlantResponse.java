package com.example.aigardenlog.dto;

import com.example.aigardenlog.model.Plant;

import java.time.LocalDate;

public record PlantResponse(
        String id,
        String name,
        String type,
        LocalDate plantedDate,
        String growthStage,
        String location,
        String notes
) {
    public static PlantResponse from(Plant plant) {
        return new PlantResponse(
                plant.getId(),
                plant.getName(),
                plant.getType(),
                plant.getPlantedDate(),
                plant.getGrowthStage(),
                plant.getLocation(),
                plant.getNotes()
        );
    }
}
