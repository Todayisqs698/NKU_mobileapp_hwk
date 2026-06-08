package com.f1.utils;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestTemplate;

import java.util.*;

/**
 * DeepSeek API 工具类 — 封装请求构造、接口调用、结果解析
 */
@Component
public class DeepSeekApiUtil {

    private static final Logger log = LoggerFactory.getLogger(DeepSeekApiUtil.class);

    @Value("${deepseek.api-key}")
    private String apiKey;

    @Value("${deepseek.api-url}")
    private String apiUrl;

    @Value("${deepseek.model}")
    private String model;

    private final RestTemplate restTemplate;

    public DeepSeekApiUtil() {
        this.restTemplate = new RestTemplate();
        // 配置 UTF-8 消息转换器
        this.restTemplate.getMessageConverters().add(0,
                new org.springframework.http.converter.StringHttpMessageConverter(java.nio.charset.StandardCharsets.UTF_8));
    }

    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 调用 DeepSeek Chat API，返回 AI 回复文本
     * @param question 用户提问
     * @return AI 回复内容
     * @throws RuntimeException 网络异常 / API 报错时抛出
     */
    public String chat(String question) {
        // 1. 构造请求头
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        headers.setBearerAuth(apiKey);

        // 2. 构造 messages: system prompt + user question
        List<Map<String, String>> messages = new ArrayList<>();
        Map<String, String> systemMsg = new LinkedHashMap<>();
        systemMsg.put("role", "system");
        systemMsg.put("content", "你是一个F1赛事专家助手，精通F1赛事规则、车队、车手、赛道、历史数据等。请用中文简洁回答用户问题，不超过300字。");
        messages.add(systemMsg);

        Map<String, String> userMsg = new LinkedHashMap<>();
        userMsg.put("role", "user");
        userMsg.put("content", question);
        messages.add(userMsg);

        // 3. 构造请求体
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("model", model);
        body.put("messages", messages);
        body.put("max_tokens", 500);
        body.put("temperature", 0.7);

        try {
            String bodyJson = objectMapper.writeValueAsString(body);
            HttpEntity<String> request = new HttpEntity<>(bodyJson, headers);

            // 4. 发送请求，获取 String 避免中文编码问题
            ResponseEntity<String> response = restTemplate.postForEntity(apiUrl, request, String.class);

            // 5. 解析返回: choices[0].message.content
            if (response.getBody() != null) {
                Map<String, Object> respMap = objectMapper.readValue(response.getBody(), Map.class);
                List<Map<String, Object>> choices = (List<Map<String, Object>>) respMap.get("choices");
                if (choices != null && !choices.isEmpty()) {
                    Map<String, Object> message = (Map<String, Object>) choices.get(0).get("message");
                    if (message != null) {
                        return (String) message.get("content");
                    }
                }
            }
            throw new RuntimeException("DeepSeek 返回数据为空");
        } catch (org.springframework.web.client.HttpClientErrorException e) {
            log.error("DeepSeek API 客户端错误: {} {}", e.getStatusCode(), e.getMessage());
            if (e.getStatusCode().value() == 401) {
                throw new RuntimeException("AI API Key 无效或未配置，请联系管理员");
            }
            throw new RuntimeException("AI 请求失败: " + e.getMessage());
        } catch (Exception e) {
            log.error("DeepSeek API 调用失败: {}", e.getMessage());
            throw new RuntimeException("AI 服务暂时不可用，请检查网络或稍后重试");
        }
    }
}
