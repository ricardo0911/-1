package com.langchain4j.ai.project.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.langchain4j.ai.project.entity.Appointment;

public interface AppointmentService extends IService<Appointment> {
    Appointment getOne(Appointment appointment);
}