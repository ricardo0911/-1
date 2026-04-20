package com.langchain4j.ai.project.controller;

import com.alipay.api.AlipayClient;
import com.alipay.api.request.AlipayTradePagePayRequest;
import com.alipay.api.response.AlipayTradePagePayResponse;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.langchain4j.ai.project.entity.Appointment;
import com.langchain4j.ai.project.service.AppointmentService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.*;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@Tag(name = "支付宝沙盒交易")
@RestController
@RequestMapping("/alipay")
public class AlipayController {

    @Autowired
    private AlipayClient alipayClient;

    @Autowired
    private AppointmentService appointmentService;

    @Value("${alipay.returnUrl}")
    private String returnUrl;

    @Value("${alipay.notifyUrl}")
    private String notifyUrl;

    // 预定义的模拟医生列表 (与原逻辑保持一致)
    private final String[] mockDoctors = {"王大锤主任", "李时珍教授", "张仲景专家", "华佗医师", "扁鹊主任"};

    @Operation(summary = "发起挂号支付")
    @PostMapping("/pay")
    public Map<String, Object> pay(@RequestBody Appointment appointment) {
        Map<String, Object> result = new HashMap<>();
        try {
            // 尝试从知识库读取该科室的真实医生
            String assignedDoctor = "待分配医生";
            try {
                String dept = appointment.getDepartment();
                if (dept != null) {
                    dept = dept.trim();
                    String mdPath = "E:/knowledge/" + dept + ".md";
                    java.io.File file = new java.io.File(mdPath);
                    System.out.println("正在开启知识库匹配，路径: " + mdPath + ", 是否存在: " + file.exists());
                    
                    if (file.exists()) {
                        // 尝试用 UTF-8 和 GBK 两种编码读取，防止中文乱码导致匹配失败
                        String[] charsets = {"UTF-8", "GBK"};
                        java.util.List<String> lines = null;
                        
                        for (String charsetName : charsets) {
                            try {
                                lines = java.nio.file.Files.readAllLines(file.toPath(), java.nio.charset.Charset.forName(charsetName));
                                java.util.List<String> doctors = new java.util.ArrayList<>();
                                boolean inExpertSection = false;
                                
                                for (String line : lines) {
                                    String trimmedLine = line.trim();
                                    if (trimmedLine.contains("专家团队")) { // 使用 contains 增加容错
                                        inExpertSection = true;
                                    } else if (inExpertSection && trimmedLine.startsWith("## ") && !trimmedLine.contains("专家团队")) {
                                        break;
                                    } else if (inExpertSection && trimmedLine.startsWith("### ")) {
                                        String name = trimmedLine.replace("### ", "").split("\\s+")[0].trim();
                                        if (!name.isEmpty()) {
                                            doctors.add(name);
                                        }
                                    }
                                }
                                
                                if (!doctors.isEmpty()) {
                                    assignedDoctor = doctors.get((int) (Math.random() * doctors.size()));
                                    System.out.println("匹配成功！使用编码: " + charsetName + ", 提取到医生: " + assignedDoctor);
                                    break; // 成功匹配到医生，跳出编码尝试
                                }
                            } catch (Exception e) {
                                System.out.println("使用 " + charsetName + " 读取失败，尝试下一编码...");
                            }
                        }
                    }
                }
            } catch (Exception e) {
                System.out.println("从知识库提取医生主逻辑异常：" + e.getMessage());
                e.printStackTrace();
            }

            // 如果最终还是没领到医生，回退到模拟数据
            if ("待分配医生".equals(assignedDoctor)) {
                System.out.println("未从知识库提取到医生，回退到模拟医生列表");
                int randomIndex = (int) (Math.random() * mockDoctors.length);
                assignedDoctor = mockDoctors[randomIndex];
            }
            appointment.setDoctorName(assignedDoctor);

            // 设置订单业务数据
            String outTradeNo = UUID.randomUUID().toString().replace("-", "");
            appointment.setOutTradeNo(outTradeNo);
            appointment.setTradeStatus("UNPAID");
            appointment.setTotalAmount(new BigDecimal("50.00")); // 写死 50元

            // 落表保存 (未支付)
            appointmentService.save(appointment);

            // 发起支付宝页面支付请求
            AlipayTradePagePayRequest request = new AlipayTradePagePayRequest();
            request.setReturnUrl(returnUrl);
            request.setNotifyUrl(notifyUrl);

            // 业务参数拼装
            String bizContent = "{\"out_trade_no\":\"" + outTradeNo + "\","
                    + "\"total_amount\":\"50.00\","
                    + "\"subject\":\"门诊挂号费 - " + appointment.getDepartment() + "\","
                    + "\"product_code\":\"FAST_INSTANT_TRADE_PAY\"}";
            request.setBizContent(bizContent);

            // 获取支付宝的 HTML Form
            AlipayTradePagePayResponse response = alipayClient.pageExecute(request);
            if (response.isSuccess()) {
                result.put("success", true);
                result.put("formHtml", response.getBody());
            } else {
                result.put("success", false);
                result.put("message", "调用支付宝网关失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "系统内部异常：" + e.getMessage());
        }
        return result;
    }

    @Operation(summary = "支付宝异步通知")
    @PostMapping("/notify")
    public String notifyCallback(HttpServletRequest request) {
        // 这里应当使用 AlipaySignature.rsaCheckV1 验签
        // 由于测试阶段可能配置不全，直接无条件模拟更新状态。真正生产环境严禁这样写。
        String outTradeNo = request.getParameter("out_trade_no");
        String tradeStatus = request.getParameter("trade_status");

        if ("TRADE_SUCCESS".equals(tradeStatus) || "TRADE_FINISHED".equals(tradeStatus)) {
            // 更新本地数据表
            LambdaUpdateWrapper<Appointment> updateWrapper = new LambdaUpdateWrapper<>();
            updateWrapper.eq(Appointment::getOutTradeNo, outTradeNo);
            updateWrapper.set(Appointment::getTradeStatus, "PAID");
            appointmentService.update(updateWrapper);
        }

        // 告诉支付宝不要再发通知了
        return "success";
    }
}
