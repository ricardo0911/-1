package com.langchain4j.ai.project.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.langchain4j.ai.project.entity.Appointment;
import com.langchain4j.ai.project.service.AppointmentService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Tag(name = "挂号管理")
@RestController
@RequestMapping("/appointment")
public class AppointmentController {

    @Autowired
    private AppointmentService appointmentService;

    // 预定义的模拟医生列表
    private final String[] mockDoctors = {"王大锤主任", "李时珍教授", "张仲景专家", "华佗医师", "扁鹊主任"};

    @Operation(summary = "提交预约挂号")
    @PostMapping("/book")
    public ResponseEntity<Map<String, Object>> bookAppointment(@RequestBody Appointment appointment) {
        Map<String, Object> response = new HashMap<>();
        try {
            // 尝试从知识库读取该科室的真实医生
            String assignedDoctor = "待分配医生";
            try {
                String mdPath = "E:/knowledge/" + appointment.getDepartment() + ".md";
                java.io.File file = new java.io.File(mdPath);
                if (file.exists()) {
                    java.util.List<String> lines = java.nio.file.Files.readAllLines(file.toPath(), java.nio.charset.StandardCharsets.UTF_8);
                    java.util.List<String> doctors = new java.util.ArrayList<>();
                    boolean inExpertSection = false;
                    for (String line : lines) {
                        if (line.startsWith("## 专家团队")) {
                            inExpertSection = true;
                        } else if (inExpertSection && line.startsWith("## ")) {
                            break;
                        } else if (inExpertSection && line.startsWith("### ")) {
                            doctors.add(line.replace("### ", "").trim());
                        }
                    }
                    if (!doctors.isEmpty()) {
                        assignedDoctor = doctors.get((int) (Math.random() * doctors.size()));
                    }
                }
            } catch (Exception e) {
                System.out.println("从知识库提取医生失败：" + e.getMessage());
            }

            // 如果知识库中没有配置医生或读取失败，则回退到模拟数据
            if ("待分配医生".equals(assignedDoctor)) {
                int randomIndex = (int) (Math.random() * mockDoctors.length);
                assignedDoctor = mockDoctors[randomIndex];
            }
            appointment.setDoctorName(assignedDoctor);

            // 保存到数据库
            boolean success = appointmentService.save(appointment);
            
            response.put("success", success);
            if (success) {
                response.put("message", "挂号成功");
                response.put("data", appointment);
            } else {
                response.put("message", "挂号失败，请稍后重试");
            }
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            e.printStackTrace();
            response.put("success", false);
            response.put("message", "服务器内部错误：" + e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }

    @Operation(summary = "用户看诊登录 (弱鉴权)")
    @PostMapping("/login")
    public ResponseEntity<Map<String, Object>> login(@RequestBody Map<String, String> loginData) {
        String idCard = loginData.get("idCard");
        String password = loginData.get("password");
        
        Map<String, Object> response = new HashMap<>();

        if (idCard == null || idCard.length() < 6 || password == null) {
            response.put("success", false);
            response.put("message", "参数不合法");
            return ResponseEntity.badRequest().body(response);
        }

        // 用简单的后六位验证
        String expectedPassword = idCard.substring(idCard.length() - 6);
        if (password.equals(expectedPassword)) {
            response.put("success", true);
            response.put("message", "登录成功");
            // 模拟 token
            response.put("token", "TOKEN_" + idCard); 
            response.put("idCard", idCard);
            return ResponseEntity.ok(response);
        } else {
            response.put("success", false);
            response.put("message", "密码错误，密码应为身份证号后六位");
            return ResponseEntity.ok(response);
        }
    }

    @Operation(summary = "获取用户的挂号列表")
    @GetMapping("/list")
    public ResponseEntity<Map<String, Object>> getList(@RequestParam("idCard") String idCard) {
        Map<String, Object> response = new HashMap<>();
        try {
            LambdaQueryWrapper<Appointment> queryWrapper = new LambdaQueryWrapper<>();
            queryWrapper.eq(Appointment::getIdCard, idCard);
            queryWrapper.orderByDesc(Appointment::getId); // 倒序
            List<Appointment> list = appointmentService.list(queryWrapper);

            response.put("success", true);
            response.put("data", list);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            e.printStackTrace();
            response.put("success", false);
            response.put("message", "获取列表失败：" + e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }
}
