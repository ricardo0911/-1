package com.langchain4j.ai.project.controller;

import com.langchain4j.ai.project.assistant.XiaoYangAgent;
import com.langchain4j.ai.project.bean.ChatForm;
import com.langchain4j.ai.project.bean.ImageAnalysisForm;
import com.langchain4j.ai.project.bean.ImageUploadResult;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Sinks;
import jakarta.annotation.PostConstruct;

import dev.langchain4j.memory.chat.ChatMemoryProvider;
import dev.langchain4j.model.chat.StreamingChatLanguageModel;
import org.springframework.beans.factory.annotation.Qualifier;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

@Tag(name = "小洋")
@RestController
@RequestMapping("/xiaoyang")
public class XiaoYangController {

    @Autowired
    private XiaoYangAgent xiaoYangAgent;

    @Autowired
    @Qualifier("visionStreamingChatModel")
    private StreamingChatLanguageModel visionStreamingChatModel;

    @Autowired
    private ChatMemoryProvider chatMemoryProviderXiaoYang;

    @Value("${app.upload.dir:uploads}")
    private String uploadDir;

    @PostConstruct
    public void init() {
        // 确保上传目录存在
        Path uploadPath = Paths.get(uploadDir);
        if (!Files.exists(uploadPath)) {
            try {
                Files.createDirectories(uploadPath);
                System.out.println("创建上传目录: " + uploadDir);
            } catch (IOException e) {
                System.err.println("创建上传目录失败: " + e.getMessage());
            }
        }
    }

    @Operation(summary = "对话")
    @PostMapping(value = "/chat", produces = "text/stream;charset=utf-8")
    public Flux<String> chat(@RequestBody ChatForm chatForm) {
        return xiaoYangAgent.chat(chatForm.getMemoryId(), chatForm.getMessage());
    }

    @Operation(summary = "上传图片")
    @PostMapping("/upload-image")
    public ResponseEntity<ImageUploadResult> uploadImage(
            @Parameter(description = "图片文件") @RequestParam("file") MultipartFile file) {

        System.out.println("开始上传图片: " + file.getOriginalFilename());
        System.out.println("文件大小: " + file.getSize() + " bytes");
        System.out.println("上传目录: " + uploadDir);

        try {
            // 确保上传目录存在
            Path uploadPath = Paths.get(uploadDir);
            if (!Files.exists(uploadPath)) {
                Files.createDirectories(uploadPath);
                System.out.println("创建上传目录成功");
            }

            // 生成唯一文件名
            String originalFilename = file.getOriginalFilename();
            String fileExtension = originalFilename.substring(originalFilename.lastIndexOf("."));
            String newFilename = UUID.randomUUID().toString() + fileExtension;

            // 保存文件
            Path filePath = uploadPath.resolve(newFilename);
            Files.copy(file.getInputStream(), filePath);
            System.out.println("文件保存成功: " + filePath);

            // 返回图片URL
            String imageUrl = "/api/xiaoyang/images/" + newFilename;
            System.out.println("图片URL: " + imageUrl);

            ImageUploadResult result = new ImageUploadResult();
            result.setSuccess(true);
            result.setImageUrl(imageUrl);

            return ResponseEntity.ok(result);

        } catch (IOException e) {
            System.err.println("图片上传失败: " + e.getMessage());
            e.printStackTrace();
            ImageUploadResult result = new ImageUploadResult();
            result.setSuccess(false);
            result.setError("图片上传失败：" + e.getMessage());
            return ResponseEntity.badRequest().body(result);
        }
    }

    @Operation(summary = "获取图片")
    @GetMapping("/images/{filename:.+}")
    public ResponseEntity<?> getImage(@PathVariable("filename") String filename) {
        try {
            Path filePath = Paths.get(uploadDir).resolve(filename);
            if (Files.exists(filePath)) {
                byte[] imageBytes = Files.readAllBytes(filePath);

                String contentType = "application/octet-stream";
                if (filename.toLowerCase().endsWith(".png"))
                    contentType = "image/png";
                else if (filename.toLowerCase().endsWith(".jpg") || filename.toLowerCase().endsWith(".jpeg"))
                    contentType = "image/jpeg";
                else if (filename.toLowerCase().endsWith(".gif"))
                    contentType = "image/gif";

                org.springframework.http.MediaType mediaType;
                try {
                    mediaType = org.springframework.http.MediaType.valueOf(contentType);
                } catch (Exception e) {
                    mediaType = org.springframework.http.MediaType.APPLICATION_OCTET_STREAM;
                }

                return ResponseEntity.ok()
                        .contentType(mediaType)
                        .body(imageBytes);
            } else {
                return ResponseEntity.notFound().build();
            }
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body("获取图片时发生内部异常：" + e.getMessage());
        }
    }

    @Operation(summary = "分析图片")
    @PostMapping(value = "/analyze-image", produces = "text/stream;charset=utf-8")
    public Flux<String> analyzeImage(@RequestBody ImageAnalysisForm form) {
        System.out.println("分析图片请求，memoryId: " + form.getMemoryId());
        
        return Flux.create(sink -> {
            try {
                // 1. 获取图片本地路径
                String imageUrl = form.getImageUrl();
                if (imageUrl == null || !imageUrl.startsWith("/api/xiaoyang/images/")) {
                    sink.next("图片地址不正确或为空，无法进行分析。");
                    sink.complete();
                    return;
                }

                String filename = imageUrl.substring(imageUrl.lastIndexOf("/") + 1);
                Path filePath = Paths.get(uploadDir).resolve(filename);

                if (!Files.exists(filePath)) {
                    sink.next("抱歉，在服务器上找不到该图片文件。");
                    sink.complete();
                    return;
                }

                // 2. 读取图片流并转为 Base64
                byte[] imageBytes = Files.readAllBytes(filePath);
                String base64Image = java.util.Base64.getEncoder().encodeToString(imageBytes);
                String mimeType = Files.probeContentType(filePath);
                if (mimeType == null) {
                    mimeType = "image/jpeg"; // 默认 MIME 类型
                }

                // 3. 构建多模态的 UserMessage
                String promptText = String.format(
                        "请仔细分析这张图片。如果图片内容与医疗相关（如：药物、医疗器械、医疗场景、病历、检查报告、手术相关等），请根据用户的问题进行回答。\n" +
                                "如果图片内容与医疗无关，请回复：\"抱歉，我只能回答与医疗相关的问题。\"\n\n" +
                                "用户的问题：%s",
                        form.getMessage());

                dev.langchain4j.data.message.UserMessage multiModalMessage = dev.langchain4j.data.message.UserMessage.from(
                        dev.langchain4j.data.message.TextContent.from(promptText),
                        dev.langchain4j.data.message.ImageContent.from(base64Image, mimeType));

                // 4. 获取长时记忆并添加当前请求
                dev.langchain4j.memory.ChatMemory chatMemory = chatMemoryProviderXiaoYang.get(form.getMemoryId());
                chatMemory.add(multiModalMessage);

                System.out.println("成功构建多模态消息进行分析，准备请求流式大模型 API...");

                // 5. 调用视觉多模态大模型进行流式分析
                visionStreamingChatModel.chat(chatMemory.messages(),
                        new dev.langchain4j.model.chat.response.StreamingChatResponseHandler() {
                            @Override
                            public void onPartialResponse(String token) {
                                System.out.println("接收到 token: " + token);
                                sink.next(token);
                            }

                            @Override
                            public void onCompleteResponse(dev.langchain4j.model.chat.response.ChatResponse response) {
                                chatMemory.add(response.aiMessage());
                                System.out.println("图片分析流式输出完成");
                                sink.complete();
                            }

                            @Override
                            public void onError(Throwable error) {
                                System.err.println("图片分析发生错误: " + error.getMessage());
                                sink.next("\n分析时发生错误：" + error.getMessage());
                                sink.complete();
                            }
                        });

            } catch (Exception e) {
                System.err.println("处理图片分析异常: " + e.getMessage());
                sink.next("\n系统处理图片时发生错误：" + e.getMessage());
                sink.complete();
            }
        });
    }

    @Operation(summary = "测试上传目录")
    @GetMapping("/test-upload-dir")
    public ResponseEntity<String> testUploadDir() {
        try {
            Path uploadPath = Paths.get(uploadDir);
            boolean exists = Files.exists(uploadPath);
            boolean writable = Files.isWritable(uploadPath);

            String message = String.format("上传目录: %s, 存在: %s, 可写: %s",
                    uploadDir, exists, writable);

            if (exists) {
                String[] files = uploadPath.toFile().list();
                message += ", 文件数量: " + (files != null ? files.length : 0);
            }

            System.out.println(message);
            return ResponseEntity.ok(message);
        } catch (Exception e) {
            String error = "测试目录失败: " + e.getMessage();
            System.err.println(error);
            return ResponseEntity.internalServerError().body(error);
        }
    }
}
