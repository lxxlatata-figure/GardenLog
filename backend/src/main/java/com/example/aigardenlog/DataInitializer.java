package com.example.aigardenlog;

import com.example.aigardenlog.model.GrowthLog;
import com.example.aigardenlog.model.Plant;
import com.example.aigardenlog.repository.GrowthLogRepository;
import com.example.aigardenlog.repository.PlantRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.util.List;

@Component
public class DataInitializer implements CommandLineRunner {
    private final PlantRepository plantRepository;
    private final GrowthLogRepository growthLogRepository;

    public DataInitializer(PlantRepository plantRepository, GrowthLogRepository growthLogRepository) {
        this.plantRepository = plantRepository;
        this.growthLogRepository = growthLogRepository;
    }

    @Override
    public void run(String... args) {
        if (plantRepository.count() > 0) {
            return;
        }

        Plant pumpkin = plant("贝贝南瓜", "瓜果类", LocalDate.now().minusDays(18), "移栽后", "阳台南侧", "叶片舒展，缓苗情况不错。");
        Plant tomato = plant("番茄", "茄果类", LocalDate.now().minusDays(26), "幼苗期", "窗边育苗架", "需要注意光照和通风。");
        Plant daffodil = plant("水仙", "观赏花卉", LocalDate.now().minusDays(40), "生长期", "客厅窗台", "水培，根系洁白。");
        Plant rose = plant("玫瑰", "花卉", LocalDate.now().minusDays(70), "孕蕾期", "露台花盆", "新枝较多，留意蚜虫。");

        plantRepository.saveAll(List.of(pumpkin, tomato, daffodil, rose));

        growthLogRepository.saveAll(List.of(
                log(pumpkin.getId(), LocalDate.now().minusDays(1), "浇水", "早晨少量浇水，土壤保持微湿。", "叶片状态正常。"),
                log(pumpkin.getId(), LocalDate.now().minusDays(5), "移栽", "从育苗盆移栽到大花盆。", "移栽后放到散射光位置。"),
                log(tomato.getId(), LocalDate.now().minusDays(2), "观察记录", "幼苗长出新的真叶。", "茎秆略细，增加光照。"),
                log(daffodil.getId(), LocalDate.now().minusDays(3), "观察记录", "叶片继续伸长，水位正常。", "更换清水。"),
                log(rose.getId(), LocalDate.now().minusDays(4), "修剪", "剪掉枯黄叶片和过密小枝。", "修剪后保持通风。")
        ));
    }

    private Plant plant(String name, String type, LocalDate plantedDate, String growthStage, String location, String notes) {
        Plant plant = new Plant();
        plant.setName(name);
        plant.setType(type);
        plant.setPlantedDate(plantedDate);
        plant.setGrowthStage(growthStage);
        plant.setLocation(location);
        plant.setNotes(notes);
        return plant;
    }

    private GrowthLog log(String plantId, LocalDate date, String recordType, String description, String notes) {
        GrowthLog log = new GrowthLog();
        log.setPlantId(plantId);
        log.setDate(date);
        log.setRecordType(recordType);
        log.setDescription(description);
        log.setImagePlaceholder("photo");
        log.setNotes(notes);
        return log;
    }
}
