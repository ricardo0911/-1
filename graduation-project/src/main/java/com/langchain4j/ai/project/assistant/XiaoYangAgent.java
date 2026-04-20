package com.langchain4j.ai.project.assistant;

import dev.langchain4j.service.MemoryId;
import dev.langchain4j.service.SystemMessage;
import dev.langchain4j.service.UserMessage;
import dev.langchain4j.service.spring.AiService;
import reactor.core.publisher.Flux;

import static dev.langchain4j.service.spring.AiServiceWiringMode.EXPLICIT;

@AiService(
        wiringMode = EXPLICIT,
//        chatModel = "qwenChatModel",
        streamingChatModel = "qwenStreamingChatModel", //流失输出
        chatMemoryProvider = "chatMemoryProviderXiaoYang",
        tools = "appointmentTools",
        contentRetriever = "contentRetrieverXiaoYangPincone"
)


public interface XiaoYangAgent {

    @SystemMessage(fromResource = "graduation-prompt-template.txt")
    Flux<String> chat(@MemoryId Long memoryId, @UserMessage String userMessage);
}
