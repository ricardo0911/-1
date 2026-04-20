package com.langchain4j.ai.project.bean;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

@Data
@Schema(description = "图片上传结果")
public class ImageUploadResult {
    @Schema(description = "是否成功")
    private boolean success;

    @Schema(description = "图片URL")
    private String imageUrl;

    @Schema(description = "错误信息")
    private String error;
}