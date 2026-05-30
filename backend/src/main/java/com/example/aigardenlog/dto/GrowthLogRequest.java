package com.example.aigardenlog.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDate;

public record GrowthLogRequest(
        @NotNull LocalDate date,
        @NotBlank String recordType,
        @NotBlank String description,
        String imagePlaceholder,
        String notes
) {
}
