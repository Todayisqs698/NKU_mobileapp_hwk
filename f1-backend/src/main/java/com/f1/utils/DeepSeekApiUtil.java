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
 * F1 Agent 客户端 — 调用 Python F1 多智能体系统 API
 * 替代原来的 DeepSeek 直连，支持数据检索、图表生成、RAG、联网搜索
 */
@Component
public class DeepSeekApiUtil {

    private static final Logger log = LoggerFactory.getLogger(DeepSeekApiUtil.class);

    @Value("${f1-agent.url}")
    private String agentUrl;

    @Value("${f1-agent.timeout:120000}")
    private int timeout;

    private final RestTemplate restTemplate;

    public DeepSeekApiUtil() {
        this.restTemplate = new RestTemplate();
        // 配置 UTF-8 消息转换器
        this.restTemplate.getMessageConverters().add(0,
                new org.springframework.http.converter.StringHttpMessageConverter(java.nio.charset.StandardCharsets.UTF_8));
    }

    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 调用 F1 Agent API，返回 AI 回复 + 可选图表
     * @param question 用户提问
     * @return Map 包含 "reply" (文本) 和 "imageBase64" (可选图表)
     * @throws RuntimeException 网络异常 / API 报错时抛出
     */
    public Map<String, String> chat(String question) {
        // 1. 构造请求体
        Map<String, String> body = new LinkedHashMap<>();
        body.put("question", question);

        try {
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            String bodyJson = objectMapper.writeValueAsString(body);
            HttpEntity<String> request = new HttpEntity<>(bodyJson, headers);

            // 2. 发送 POST 请求到 Python F1 Agent 服务
            ResponseEntity<String> response = restTemplate.postForEntity(agentUrl, request, String.class);

            // 3. 解析响应: { "reply": "...", "image_base64": "..." }
            if (response.getBody() != null) {
                Map<String, Object> respMap = objectMapper.readValue(response.getBody(), Map.class);
                Map<String, String> result = new LinkedHashMap<>();
                result.put("reply", respMap.get("reply") != null ? respMap.get("reply").toString() : "");
                if (respMap.get("image_base64") != null) {
                    result.put("imageBase64", respMap.get("image_base64").toString());
                }
                return result;
            }
            throw new RuntimeException("F1 Agent 返回数据为空");
        } catch (org.springframework.web.client.HttpClientErrorException e) {
            log.error("F1 Agent 客户端错误: {} {}", e.getStatusCode(), e.getMessage());
            throw new RuntimeException("AI 请求失败: " + e.getMessage());
        } catch (org.springframework.web.client.ResourceAccessException e) {
            log.error("F1 Agent 服务连接失败: {}", e.getMessage());
            throw new RuntimeException("AI 服务未启动或不可达，请确认 Python F1 Agent 服务已启动 (端口 8000)");
        } catch (Exception e) {
            log.error("F1 Agent 调用失败: {}", e.getMessage());
            throw new RuntimeException("AI 服务暂时不可用: " + e.getMessage());
        }
    }
}
