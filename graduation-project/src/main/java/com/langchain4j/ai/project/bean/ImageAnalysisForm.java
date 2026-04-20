package com.langchain4j.ai.project.bean;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

@Data
@Schema(description = "图片分析表单")
public class ImageAnalysisForm {
    @Schema(description = "会话ID")
    private Long memoryId;

    @Schema(description = "图片URL")
    private String imageUrl;

    @Schema(description = "用户消息")
    private String message;
}