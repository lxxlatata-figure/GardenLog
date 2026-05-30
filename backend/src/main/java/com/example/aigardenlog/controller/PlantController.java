package com.example.aigardenlog.controller;

import com.example.aigardenlog.dto.AISuggestionResponse;
import com.example.aigardenlog.dto.GrowthLogRequest;
import com.example.aigardenlog.dto.GrowthLogResponse;
import com.example.aigardenlog.dto.PlantRequest;
import com.example.aigardenlog.dto.PlantResponse;
import com.example.aigardenlog.dto.WeatherReminderResponse;
import com.example.aigardenlog.model.Plant;
import com.example.aigardenlog.service.AISuggestionService;
import com.example.aigardenlog.service.PlantService;
import com.example.aigardenlog.service.WeatherReminderService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@CrossOrigin
@RestController
@RequestMapping("/api")
public class PlantController {
    private final PlantService plantService;
    private final AISuggestionService aiSuggestionService;
    private final WeatherReminderService weatherReminderService;

    public PlantController(
            PlantService plantService,
            AISuggestionService aiSuggestionService,
            WeatherReminderService weatherReminderService
    ) {
        this.plantService = plantService;
        this.aiSuggestionService = aiSuggestionService;
        this.weatherReminderService = weatherReminderService;
    }

    @GetMapping("/plants")
    public List<PlantResponse> plants() {
        return plantService.findAllPlants()
                .stream()
                .map(PlantResponse::from)
                .toList();
    }

    @PostMapping("/plants")
    public PlantResponse createPlant(@Valid @RequestBody PlantRequest request) {
        return PlantResponse.from(plantService.createPlant(request));
    }

    @GetMapping("/plants/{id}")
    public PlantResponse plant(@PathVariable String id) {
        return PlantResponse.from(plantService.findPlant(id));
    }

    @GetMapping("/plants/{id}/logs")
    public List<GrowthLogResponse> logs(@PathVariable String id) {
        return plantService.findLogs(id)
                .stream()
                .map(GrowthLogResponse::from)
                .toList();
    }

    @PostMapping("/plants/{id}/logs")
    public GrowthLogResponse createLog(@PathVariable String id, @Valid @RequestBody GrowthLogRequest request) {
        return GrowthLogResponse.from(plantService.createLog(id, request));
    }

    @GetMapping("/plants/{id}/ai-suggestion")
    public AISuggestionResponse aiSuggestion(@PathVariable String id) {
        Plant plant = plantService.findPlant(id);
        return new AISuggestionResponse(aiSuggestionService.generateSuggestion(plant));
    }

    @GetMapping("/plants/{id}/weather-reminder")
    public WeatherReminderResponse weatherReminder(
            @PathVariable String id,
            @RequestParam(defaultValue = "31.2304") double latitude,
            @RequestParam(defaultValue = "121.4737") double longitude
    ) {
        Plant plant = plantService.findPlant(id);
        return weatherReminderService.buildReminder(plant, latitude, longitude);
    }

    @org.springframework.web.bind.annotation.ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<String> handleNotFound(IllegalArgumentException exception) {
        return ResponseEntity.notFound().build();
    }
}
