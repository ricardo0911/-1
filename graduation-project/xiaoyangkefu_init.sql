-- ----------------------------
-- Database initialization script for xiaoyangkefu
-- ----------------------------

-- 创建数据库 (如果不存在则创建)
CREATE DATABASE IF NOT EXISTS `xiaoyangkefu` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE `xiaoyangkefu`;

-- ----------------------------
-- Table structure for appointment
-- ----------------------------
DROP TABLE IF EXISTS `appointment`;

CREATE TABLE `appointment` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `username` varchar(100) NOT NULL COMMENT '患者姓名',
  `id_card` varchar(18) NOT NULL COMMENT '患者身份证号',
  `gender` varchar(10) DEFAULT NULL COMMENT '性别',
  `age` int(11) DEFAULT NULL COMMENT '年龄',
  `department` varchar(100) NOT NULL COMMENT '预约科室',
  `date` varchar(50) DEFAULT NULL COMMENT '预约日期',
  `time` varchar(50) NOT NULL COMMENT '预约具体时间',
  `doctor_name` varchar(100) DEFAULT NULL COMMENT '被分配的主治医生姓名',
  PRIMARY KEY (`id`),
  KEY `idx_id_card` (`id_card`) COMMENT '为身份证号增加索引以加速登录查询'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='挂号预约信息表';
