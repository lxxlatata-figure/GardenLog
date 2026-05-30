package com.example.aigardenlog.dto;

import com.example.aigardenlog.model.GrowthLog;

import java.time.LocalDate;

public record GrowthLogResponse(
        String id,
        String plantId,
        LocalDate date,
        String recordType,
        String description,
        String imagePlaceholder,
        String notes
) {
    public static GrowthLogResponse from(GrowthLog log) {
        return new GrowthLogResponse(
                log.getId(),
                log.getPlantId(),
                log.getDate(),
                log.getRecordType(),
                log.getDescription(),
                log.getImagePlaceholder(),
                log.getNotes()
        );
    }
}
