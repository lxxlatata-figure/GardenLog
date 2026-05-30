# AI Garden Log

这是一个 iOS + Spring Boot 全栈练习项目。

## 目录

- `AI Garden Log/`：SwiftUI iOS 端源码
- `backend/`：Spring Boot 后端源码

## 后端功能

- 使用 Spring Boot 3 + Spring Data JPA
- 使用 MySQL 保存植物和生长记录
- 使用 DeepSeek API 生成真实 AI 种植建议
- 使用 Open-Meteo 天气 API 生成浇水和施肥提醒

## MySQL 配置

当前配置位于 `backend/src/main/resources/application.yml`：

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/root?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&createDatabaseIfNotExist=true
    username: root
    password: root
```

## DeepSeek API Key


PowerShell：

```powershell
$env:DEEPSEEK_API_KEY="你的新 DeepSeek API Key"
```

## 启动后端

进入后端目录：

```powershell
cd backend
mvn spring-boot:run
```

后端默认运行在：

```text
http://localhost:8080
```

主要接口：

- `GET /api/plants`
- `POST /api/plants`
- `GET /api/plants/{id}/logs`
- `POST /api/plants/{id}/logs`
- `GET /api/plants/{id}/ai-suggestion`
- `GET /api/plants/{id}/weather-reminder?latitude=31.2304&longitude=121.4737`

## iOS 端配置

iOS 端 API 地址在 `AI Garden Log/APIClient.swift`：

```swift
var baseURL = URL(string: "http://localhost:8080/api/")!
```

如果使用 iOS Simulator，`localhost` 通常可以访问电脑本机后端。

如果使用真机，请改成电脑局域网 IP，例如：

```swift
var baseURL = URL(string: "http://192.168.1.8:8080/api/")!
```

## 说明

iOS 端仍保留本地示例数据作为兜底：如果后端未启动，首页会显示示例植物；如果保存失败，会临时保存到内存中，便于学习和调试。
