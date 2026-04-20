package com.langchain4j.ai.project.config;

import dev.langchain4j.model.chat.StreamingChatLanguageModel;
import dev.langchain4j.community.model.dashscope.QwenStreamingChatModel;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class VisionModelConfig {

    @Value("${langchain4j.custom.dashscope.vision-model.api-key}")
    private String visionApiKey;

    @Value("${langchain4j.custom.dashscope.vision-model.model-name:qwen-vl-max}")
    private String visionModelName;

    @Bean("visionStreamingChatModel")
    public StreamingChatLanguageModel visionStreamingChatModel() {
        QwenStreamingChatModel model = QwenStreamingChatModel.builder()
                .apiKey(visionApiKey)
                .modelName(visionModelName)
                .build();
        return model;
    }
}
