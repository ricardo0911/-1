package com.langchain4j.ai.project.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.langchain4j.ai.project.entity.Appointment;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface AppointmentMapper extends BaseMapper<Appointment> {
}