package com.example.aigardenlog.dto;

public record WeatherReminderResponse(
        String wateringReminder,
        String fertilizingReminder,
        Double precipitationSum,
        Double precipitationProbability,
        Double maxTemperature,
        Double minTemperature
) {
}
