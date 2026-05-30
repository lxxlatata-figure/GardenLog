package com.example.aigardenlog.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDate;

public record PlantRequest(
        @NotBlank String name,
        @NotBlank String type,
        @NotNull LocalDate plantedDate,
        @NotBlank String growthStage,
        String location,
        String notes
) {
}
