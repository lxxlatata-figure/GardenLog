package com.example.aigardenlog.service;

import com.example.aigardenlog.dto.WeatherReminderResponse;
import com.example.aigardenlog.model.Plant;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;

import java.util.List;

@Service
public class WeatherReminderService {
    private final WebClient webClient;

    public WeatherReminderService(WebClient.Builder builder, @Value("${weather.base-url}") String baseUrl) {
        this.webClient = builder.baseUrl(baseUrl).build();
    }

    public WeatherReminderResponse buildReminder(Plant plant, double latitude, double longitude) {
        try {
            OpenMeteoResponse response = webClient.get()
                    .uri(uriBuilder -> uriBuilder
                            .path("/v1/forecast")
                            .queryParam("latitude", latitude)
                            .queryParam("longitude", longitude)
                            .queryParam("daily", "temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max")
                            .queryParam("timezone", "Asia/Shanghai")
                            .queryParam("forecast_days", 1)
                            .build())
                    .retrieve()
                    .bodyToMono(OpenMeteoResponse.class)
                    .block();

            if (response == null || response.daily() == null) {
                return fallbackReminder(plant);
            }

            Double rain = first(response.daily().precipitation_sum());
            Double rainProbability = first(response.daily().precipitation_probability_max());
            Double maxTemp = first(response.daily().temperature_2m_max());
            Double minTemp = first(response.daily().temperature_2m_min());

            String watering = wateringText(plant, rain, rainProbability, maxTemp);
            String fertilizing = fertilizingText(rain, rainProbability, maxTemp);

            return new WeatherReminderResponse(watering, fertilizing, rain, rainProbability, maxTemp, minTemp);
        } catch (RuntimeException ignored) {
            return fallbackReminder(plant);
        }
    }

    private String wateringText(Plant plant, Double rain, Double rainProbability, Double maxTemp) {
        if (rain != null && rain >= 5) {
            return "今天预计降雨较明显，户外植物可减少或暂停浇水，先检查盆土湿度。";
        }
        if (rainProbability != null && rainProbability >= 70) {
            return "今天降雨概率较高，建议等天气稳定后再判断是否浇水。";
        }
        if (maxTemp != null && maxTemp >= 30) {
            return plant.getName() + "今天可能蒸发较快，建议早晨或傍晚检查盆土，干了再浇透。";
        }
        return "今天可按常规节奏浇水，先摸土或观察盆土颜色，避免频繁少量浇水。";
    }

    private String fertilizingText(Double rain, Double rainProbability, Double maxTemp) {
        if (rain != null && rain >= 3) {
            return "有降雨时不建议施肥，肥料容易流失，也可能增加根系压力。";
        }
        if (rainProbability != null && rainProbability >= 60) {
            return "今天降雨概率偏高，如需施肥建议推迟到晴朗稳定天气。";
        }
        if (maxTemp != null && maxTemp >= 32) {
            return "高温天气不建议施浓肥，可等傍晚降温或改天少量薄肥。";
        }
        return "天气条件适中时可以少量薄肥，施肥前保持土壤微湿，避免浓肥烧根。";
    }

    private WeatherReminderResponse fallbackReminder(Plant plant) {
        return new WeatherReminderResponse(
                plant.getName() + "浇水前建议先检查盆土干湿，保持见干见湿。",
                "施肥建议少量薄肥，避免在高温、暴雨或植物状态不佳时施肥。",
                null,
                null,
                null,
                null
        );
    }

    private Double first(List<Double> values) {
        return values == null || values.isEmpty() ? null : values.get(0);
    }

    private record OpenMeteoResponse(Daily daily) {
    }

    private record Daily(
            List<Double> temperature_2m_max,
            List<Double> temperature_2m_min,
            List<Double> precipitation_sum,
            List<Double> precipitation_probability_max
    ) {
    }
}
