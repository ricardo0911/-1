package com.langchain4j.ai.project.assistant;


import dev.langchain4j.service.spring.AiService;
import dev.langchain4j.service.spring.AiServiceWiringMode;

import static dev.langchain4j.service.spring.AiServiceWiringMode.EXPLICIT;

@AiService(wiringMode = EXPLICIT , chatModel = "qwenChatModel")
public interface Assistant {
    String chat(String userMessage);
}
