package com.langchain4j.ai.project;

import com.langchain4j.ai.project.assistant.MemoryChatAssistant;
import com.langchain4j.ai.project.assistant.SeparateChatAssistant;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest
public class PromptTest {

    @Autowired
    private SeparateChatAssistant separateChatAssistant;

    @Test
    public void testSystemMessage() {
        String answer = separateChatAssistant.chat(6,"今天几号");
        System.out.println(answer);
    }

    @Autowired
    private MemoryChatAssistant memoryChatAssistant;

    @Test
    public void testUserMessage() {
        String answer1 = memoryChatAssistant.chat("我是晓洋");
        System.out.println(answer1);
        String answer2 = memoryChatAssistant.chat("我是山东人");
        System.out.println(answer2);
        String answer3 = memoryChatAssistant.chat("我叫什么名字");
        System.out.println(answer3);
    }

    @Test
    public void testV() {
        String answer1 = separateChatAssistant.chat2(1, "我是晓洋");
        System.out.println(answer1);
        String answer2 = separateChatAssistant.chat2(1, "我是谁");
        System.out.println(answer2);
    }

    @Test
    public void testUserInfo() {
        String answer = separateChatAssistant.chat3(10, "我是谁，我多大了", "翠花", 18);
        System.out.println(answer);
    }
}