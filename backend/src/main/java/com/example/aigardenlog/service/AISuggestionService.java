package com.example.aigardenlog.service;

import com.example.aigardenlog.model.Plant;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpHeaders;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;

import java.util.List;

@Service
public class AISuggestionService {
    private final WebClient webClient;
    private final String apiKey;
    private final String model;

    public AISuggestionService(
            WebClient.Builder builder,
            @Value("${deepseek.base-url}") String baseUrl,
            @Value("${deepseek.api-key}") String apiKey,
            @Value("${deepseek.model}") String model
    ) {
        this.webClient = builder.baseUrl(baseUrl).build();
        this.apiKey = apiKey;
        this.model = model;
    }

    public String generateSuggestion(Plant plant) {
        if (apiKey == null || apiKey.isBlank()) {
            return fallbackSuggestion(plant);
        }

        DeepSeekRequest request = new DeepSeekRequest(
                model,
                List.of(
                        new Message("system", "你是一个专业但表达简洁的家庭种植助手。请使用中文回答，给出可执行建议，不要超过120字。"),
                        new Message("user", """
                                请根据以下植物信息生成种植建议：
                                植物名称：%s
                                植物类型：%s
                                生长阶段：%s
                                种植地点：%s
                                备注：%s
                                """.formatted(
                                plant.getName(),
                                plant.getType(),
                                plant.getGrowthStage(),
                                plant.getLocation(),
                                plant.getNotes()
                        ))
                ),
                0.7
        );

        try {
            DeepSeekResponse response = webClient.post()
                    .uri("/chat/completions")
                    .header(HttpHeaders.AUTHORIZATION, "Bearer " + apiKey)
                    .bodyValue(request)
                    .retrieve()
                    .bodyToMono(DeepSeekResponse.class)
                    .block();

            if (response != null && response.choices() != null && !response.choices().isEmpty()) {
                return response.choices().get(0).message().content();
            }
        } catch (RuntimeException ignored) {
            return fallbackSuggestion(plant);
        }

        return fallbackSuggestion(plant);
    }

    private String fallbackSuggestion(Plant plant) {
        if (plant.getName().contains("贝贝南瓜") && plant.getGrowthStage().contains("移栽")) {
            return "贝贝南瓜移栽后应保持土壤微湿，前几天避免强光直晒，不建议马上施浓肥，等缓苗恢复后再少量追肥。";
        }
        if (plant.getName().contains("番茄") && plant.getGrowthStage().contains("幼苗")) {
            return "番茄幼苗需要充足光照，但要避免突然暴晒。保持土壤湿润但不要积水，防止徒长和烂根。";
        }
        return plant.getName() + "当前处于" + plant.getGrowthStage() + "，建议保持环境稳定，持续观察土壤干湿、叶片状态和光照变化。";
    }

    private record DeepSeekRequest(String model, List<Message> messages, Double temperature) {
    }

    private record Message(String role, String content) {
    }

    private record DeepSeekResponse(List<Choice> choices) {
    }

    private record Choice(Message message) {
    }
}
