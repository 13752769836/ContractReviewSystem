-- =====================================================================
-- 合同审查系统 建表脚本 (MySQL)
-- 数据库: contract_review
-- 生成依据: ContractReview/src/main/java/com/example/contractreview/model/entity/*.java
-- 字符集: utf8mb4 | 引擎: InnoDB
-- =====================================================================

CREATE DATABASE IF NOT EXISTS `contract_review`
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE `contract_review`;

-- ---------------------------------------------------------------------
-- 1. 用户表 (User)
-- role: 枚举 UserRole -> 'admin' / 'user'
-- status: 枚举 UserStatus -> 0-禁用 1-启用
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user` (
                            `id`         BIGINT       NOT NULL AUTO_INCREMENT COMMENT '用户ID',
                            `username`   VARCHAR(64)  NOT NULL COMMENT '用户名',
                            `password`   VARCHAR(255) NOT NULL COMMENT '密码(BCrypt加密)',
                            `nick_name`  VARCHAR(64)  DEFAULT NULL COMMENT '真实姓名',
                            `email`      VARCHAR(128) DEFAULT NULL COMMENT '邮箱',
                            `phone`      VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
                            `avatar`     VARCHAR(500) DEFAULT NULL COMMENT '头像URL',
                            `role`       VARCHAR(20)  NOT NULL DEFAULT 'user' COMMENT '角色: admin-管理员, user-普通用户',
                            `status`     TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0-禁用, 1-启用',
                            `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                            `updated_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                            PRIMARY KEY (`id`),
                            UNIQUE KEY `uk_username` (`username`),
                            UNIQUE KEY `uk_email` (`email`),
                            UNIQUE KEY `uk_phone` (`phone`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户表';

-- ---------------------------------------------------------------------
-- 2. 合同表 (Contract)
-- review_status: pending/processing/completed/failed 等
-- risk_level: high/medium/low/none
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `contract`;
CREATE TABLE `contract` (
                            `id`            INT          NOT NULL AUTO_INCREMENT COMMENT '合同ID',
                            `file_name`     VARCHAR(255) NOT NULL COMMENT '文件名',
                            `file_path`     VARCHAR(500) DEFAULT NULL COMMENT '文件存储路径',
                            `file_size`     BIGINT       DEFAULT NULL COMMENT '文件大小(字节)',
                            `file_type`     VARCHAR(50)  DEFAULT NULL COMMENT '文件类型',
                            `user_id`       BIGINT       DEFAULT NULL COMMENT '上传用户ID',
                            `review_status` VARCHAR(20)  DEFAULT NULL COMMENT '审查状态',
                            `risk_level`    VARCHAR(20)  DEFAULT NULL COMMENT '风险等级: high/medium/low/none',
                            `review_score`  INT          DEFAULT NULL COMMENT '审查得分(0-100)',
                            `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                            PRIMARY KEY (`id`),
                            KEY `idx_user_id` (`user_id`),
                            KEY `idx_created_at` (`created_at`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '合同表';

-- ---------------------------------------------------------------------
-- 3. 审查任务表 (ReviewTask)
-- status: pending/processing/completed/failed/cancelled
-- stage: parsing/retrieving/analyzing/generating
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `review_task`;
CREATE TABLE `review_task` (
                               `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '审查ID',
                               `review_no`     VARCHAR(64)  NOT NULL COMMENT '审查编号',
                               `contract_id`   BIGINT       NOT NULL COMMENT '合同ID',
                               `user_id`       BIGINT       DEFAULT NULL COMMENT '用户ID',
                               `status`        VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态: pending/processing/completed/failed/cancelled',
                               `stage`         VARCHAR(20)  DEFAULT NULL COMMENT '当前阶段: parsing/retrieving/analyzing/generating',
                               `progress`      INT          NOT NULL DEFAULT 0 COMMENT '进度(0-100)',
                               `overall_score` INT          DEFAULT NULL COMMENT '总体评分',
                               `conclusion`    TEXT         DEFAULT NULL COMMENT '审查结论',
                               `started_at`    DATETIME     DEFAULT NULL COMMENT '开始时间',
                               `completed_at`  DATETIME     DEFAULT NULL COMMENT '完成时间',
                               `error_msg`     TEXT         DEFAULT NULL COMMENT '错误信息',
                               `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                               `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                               PRIMARY KEY (`id`),
                               UNIQUE KEY `uk_review_no` (`review_no`),
                               KEY `idx_user_id` (`user_id`),
                               KEY `idx_contract_id` (`contract_id`),
                               KEY `idx_status` (`status`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '审查任务表';

-- ---------------------------------------------------------------------
-- 4. 风险项表 (RiskItem)
-- risk_type: legal_risk 等
-- risk_level: high/medium/low/none
-- related_laws: JSON数组
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `risk_item`;
CREATE TABLE `risk_item` (
                             `id`               BIGINT       NOT NULL AUTO_INCREMENT COMMENT '风险ID',
                             `review_id`        BIGINT       NOT NULL COMMENT '审查ID',
                             `contract_id`      BIGINT       DEFAULT NULL COMMENT '合同ID',
                             `risk_type`        VARCHAR(50)  DEFAULT NULL COMMENT '风险类型',
                             `risk_level`       VARCHAR(20)  DEFAULT NULL COMMENT '风险等级: high/medium/low/none',
                             `clause_title`     VARCHAR(255) DEFAULT NULL COMMENT '条款标题',
                             `clause_content`   TEXT         DEFAULT NULL COMMENT '条款原文',
                             `risk_description` TEXT         DEFAULT NULL COMMENT '风险描述',
                             `suggestion`       TEXT         DEFAULT NULL COMMENT '修改建议',
                             `related_laws`     JSON         DEFAULT NULL COMMENT '关联法条(JSON数组)',
                             `paragraph_index`  INT          DEFAULT NULL COMMENT '段落索引',
                             `created_at`       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                             PRIMARY KEY (`id`),
                             KEY `idx_review_id` (`review_id`),
                             KEY `idx_contract_id` (`contract_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '风险项表';

-- ---------------------------------------------------------------------
-- 5. 法律法规表 (LawRegulation)
-- category: contract/labor/intellectual_property/company/civil/criminal
-- status: effective/repealed/amended
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `law_regulation`;
CREATE TABLE `law_regulation` (
                                  `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '法规ID',
                                  `name`           VARCHAR(255) NOT NULL COMMENT '法规名称',
                                  `category`       VARCHAR(50)  DEFAULT NULL COMMENT '分类: contract/labor/intellectual_property/company/civil/criminal',
                                  `issuer`         VARCHAR(255) DEFAULT NULL COMMENT '发布机关',
                                  `publish_date`   DATE         DEFAULT NULL COMMENT '发布日期',
                                  `effective_date` DATE         DEFAULT NULL COMMENT '施行日期',
                                  `status`         VARCHAR(20)  DEFAULT NULL COMMENT '状态: effective/repealed/amended',
                                  `description`    TEXT         DEFAULT NULL COMMENT '法规简介',
                                  `is_new`         TINYINT(1)   DEFAULT NULL COMMENT '是否最新: 0-否, 1-是',
                                  `created_at`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                  PRIMARY KEY (`id`),
                                  KEY `idx_name` (`name`),
                                  KEY `idx_category` (`category`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '法律法规表';

-- ---------------------------------------------------------------------
-- 6. 法条表 (LawArticle)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `law_article`;
CREATE TABLE `law_article` (
                               `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '条款ID',
                               `law_id`          BIGINT       NOT NULL COMMENT '法规ID',
                               `article_no`      VARCHAR(64)  DEFAULT NULL COMMENT '条款编号',
                               `title`           VARCHAR(255) DEFAULT NULL COMMENT '条款标题',
                               `content`         TEXT         DEFAULT NULL COMMENT '条款内容',
                               `interpretation`  TEXT         DEFAULT NULL COMMENT '司法解释',
                               `created_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                               PRIMARY KEY (`id`),
                               KEY `idx_law_id` (`law_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '法条表';

-- ---------------------------------------------------------------------
-- 7. 法律文档表 (LawDocument)
-- type: law/interpretation/template/other
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `law_document`;
CREATE TABLE `law_document` (
                                `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '文档ID',
                                `name`            VARCHAR(255) NOT NULL COMMENT '文档名称',
                                `type`            VARCHAR(50)  DEFAULT NULL COMMENT '文档类型: law/interpretation/template/other',
                                `file_path`       VARCHAR(500) DEFAULT NULL COMMENT '文件路径',
                                `file_size`       BIGINT       DEFAULT NULL COMMENT '文件大小(字节)',
                                `file_type`       VARCHAR(20)  DEFAULT NULL COMMENT '文件类型(pdf/doc/docx)',
                                `effective_date`  DATE         DEFAULT NULL COMMENT '生效日期',
                                `description`     TEXT         DEFAULT NULL COMMENT '文档说明',
                                `upload_user_id`  INT          DEFAULT NULL COMMENT '上传用户ID',
                                `create_at`       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                PRIMARY KEY (`id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '法律文档表';

-- ---------------------------------------------------------------------
-- 8. 系统公告表 (Notice) -> sys_notice
-- type: system/feature/maintenance/other
-- publish_type: immediate/scheduled
-- status: pending/published
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `sys_notice`;
CREATE TABLE `sys_notice` (
                              `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '公告ID',
                              `title`        VARCHAR(255) NOT NULL COMMENT '公告标题',
                              `type`         VARCHAR(20)  DEFAULT NULL COMMENT '公告类型: system/feature/maintenance/other',
                              `content`      TEXT         DEFAULT NULL COMMENT '公告内容',
                              `publish_type` VARCHAR(20)  DEFAULT NULL COMMENT '发布方式: immediate/scheduled',
                              `publish_time` DATETIME     DEFAULT NULL COMMENT '发布时间',
                              `status`       VARCHAR(20)  DEFAULT 'pending' COMMENT '公告状态: pending/published',
                              `is_top`       TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '是否置顶: 0-否, 1-是',
                              `author_id`    BIGINT       DEFAULT NULL COMMENT '发布人ID',
                              `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                              `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                              PRIMARY KEY (`id`),
                              KEY `idx_status` (`status`),
                              KEY `idx_publish_time` (`publish_time`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统公告表';

-- ---------------------------------------------------------------------
-- 9. 智能客服对话表 (ChatbotConversation)
-- status: 1-正常 0-已删除
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `chatbot_conversation`;
CREATE TABLE `chatbot_conversation` (
                                        `id`         BIGINT       NOT NULL AUTO_INCREMENT COMMENT '对话ID',
                                        `user_id`    BIGINT       DEFAULT NULL COMMENT '所属用户ID',
                                        `name`       VARCHAR(255) DEFAULT NULL COMMENT '对话名称',
                                        `status`     TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 1-正常, 0-已删除',
                                        `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                        `updated_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                        PRIMARY KEY (`id`),
                                        KEY `idx_user_id` (`user_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '智能客服对话表';

-- ---------------------------------------------------------------------
-- 10. 智能客服消息表 (ChatbotMessage)
-- role: user/assistant/system
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `chatbot_message`;
CREATE TABLE `chatbot_message` (
                                   `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '消息ID',
                                   `conversation_id` BIGINT       NOT NULL COMMENT '所属对话ID',
                                   `role`            VARCHAR(20)  NOT NULL COMMENT '角色: user/assistant/system',
                                   `content`         TEXT         NOT NULL COMMENT '消息内容',
                                   `created_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                   PRIMARY KEY (`id`),
                                   KEY `idx_conversation_id` (`conversation_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '智能客服消息表';

-- ---------------------------------------------------------------------
-- 11. 合同模板表 (ContractTemplate)
-- category: 枚举 ContractCategory 存储 name 值 (PURCHASE/SERVICE/LABOR/LEASE/CONFIDENTIALITY/COOPERATION)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `contract_template`;
CREATE TABLE `contract_template` (
                                     `id`             BIGINT        NOT NULL AUTO_INCREMENT COMMENT '模板ID',
                                     `name`           VARCHAR(255)  NOT NULL COMMENT '模板名称',
                                     `category`       VARCHAR(50)   DEFAULT NULL COMMENT '分类',
                                     `description`    TEXT          DEFAULT NULL COMMENT '模板描述',
                                     `file_path`      VARCHAR(500)  DEFAULT NULL COMMENT '文件路径',
                                     `file_size`      BIGINT        DEFAULT NULL COMMENT '文件大小',
                                     `content`        LONGTEXT      DEFAULT NULL COMMENT '模板内容',
                                     `download_count` INT           NOT NULL DEFAULT 0 COMMENT '下载次数',
                                     `is_active`      TINYINT(1)    NOT NULL DEFAULT 1 COMMENT '是否启用: 0-否, 1-是',
                                     `created_by`     BIGINT        DEFAULT NULL COMMENT '创建人ID',
                                     `created_at`     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                     `updated_at`     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                     PRIMARY KEY (`id`),
                                     KEY `idx_category` (`category`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '合同模板表';

-- ---------------------------------------------------------------------
-- 12. 系统文档表 (SystemDocument)
-- category: MANUAL/GUIDE/FAQ/SYSTEM/OTHER
-- tags: JSON数组字符串
-- status: 1-有效(ACTIVE), 0-已删除(DELETED)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `system_document`;
CREATE TABLE `system_document` (
                                   `id`          INT          NOT NULL AUTO_INCREMENT COMMENT '文档ID',
                                   `name`        VARCHAR(255) NOT NULL COMMENT '文档名称',
                                   `category`    VARCHAR(50)  DEFAULT NULL COMMENT '文档分类: MANUAL/GUIDE/FAQ/SYSTEM/OTHER',
                                   `tags`        JSON         DEFAULT NULL COMMENT '标签(JSON数组)',
                                   `description` TEXT         DEFAULT NULL COMMENT '文档说明',
                                   `file_path`   VARCHAR(500) DEFAULT NULL COMMENT '文件存储路径',
                                   `file_size`   BIGINT       DEFAULT NULL COMMENT '文件大小',
                                   `status`      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 1-有效, 0-已删除',
                                   `create_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                   PRIMARY KEY (`id`),
                                   KEY `idx_category` (`category`),
                                   KEY `idx_status` (`status`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统文档表';

-- ---------------------------------------------------------------------
-- 13. 用户通知设置表 (UserNotificationSetting)
-- 对应实体 UserNotificationSetting / NotificationSetting
-- 布尔字段: 0-关闭, 1-开启
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `user_notification_setting`;
CREATE TABLE `user_notification_setting` (
                                             `id`                BIGINT     NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                                             `user_id`           BIGINT     NOT NULL COMMENT '用户ID',
                                             `review_complete`   TINYINT(1) NOT NULL DEFAULT 1 COMMENT '审查完成通知: 0-关闭, 1-开启',
                                             `risk_alert`        TINYINT(1) NOT NULL DEFAULT 1 COMMENT '高风险预警: 0-关闭, 1-开启',
                                             `system_notice`     TINYINT(1) NOT NULL DEFAULT 1 COMMENT '系统公告: 0-关闭, 1-开启',
                                             `email_notification` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '邮件通知: 0-关闭, 1-开启',
                                             `created_at`        DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                             `updated_at`        DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                             PRIMARY KEY (`id`),
                                             UNIQUE KEY `uk_user_id` (`user_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户通知设置表';

-- ---------------------------------------------------------------------
-- 14. 通知表 (Notification)
-- type: review_complete/high_risk_warning/system_announcement/email_notification
-- 注: 表名及 create_time/update_time 按实体字段推导(map-underscore-to-camel-case)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `notification`;
CREATE TABLE `notification` (
                                `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '通知ID',
                                `user_id`     BIGINT       DEFAULT NULL COMMENT '用户ID',
                                `type`        VARCHAR(50)  DEFAULT NULL COMMENT '通知类型',
                                `title`       VARCHAR(255) DEFAULT NULL COMMENT '通知标题',
                                `content`     TEXT         DEFAULT NULL COMMENT '通知内容',
                                `data`        TEXT         DEFAULT NULL COMMENT '关联数据(JSON格式)',
                                `is_read`     TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '是否已读: 0-未读, 1-已读',
                                `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                PRIMARY KEY (`id`),
                                KEY `idx_user_id` (`user_id`),
                                KEY `idx_is_read` (`is_read`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '通知表';

-- ---------------------------------------------------------------------
-- 15. 通知设置表 (NotificationSetting)
-- 布尔字段: 0-关闭, 1-开启
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `notification_setting`;
CREATE TABLE `notification_setting` (
                                        `id`                 BIGINT     NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                                        `user_id`            BIGINT     NOT NULL COMMENT '用户ID',
                                        `review_complete`    TINYINT(1) NOT NULL DEFAULT 1 COMMENT '审查完成通知: 0-关闭, 1-开启',
                                        `risk_alert`         TINYINT(1) NOT NULL DEFAULT 1 COMMENT '高风险预警: 0-关闭, 1-开启',
                                        `system_notice`      TINYINT(1) NOT NULL DEFAULT 1 COMMENT '系统公告: 0-关闭, 1-开启',
                                        `email_notification` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '邮件通知: 0-关闭, 1-开启',
                                        `create_time`        DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                        `update_time`        DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                        PRIMARY KEY (`id`),
                                        UNIQUE KEY `uk_user_id` (`user_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '通知设置表';

-- ---------------------------------------------------------------------
-- 16. 报告表 (Report)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `report`;
CREATE TABLE `report` (
                          `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '报告ID',
                          `report_no`      VARCHAR(64)  DEFAULT NULL COMMENT '报告编号',
                          `review_id`      BIGINT       DEFAULT NULL COMMENT '审查ID',
                          `contract_id`    BIGINT       DEFAULT NULL COMMENT '合同ID',
                          `user_id`        BIGINT       DEFAULT NULL COMMENT '用户ID',
                          `report_title`   VARCHAR(255) DEFAULT NULL COMMENT '报告标题',
                          `content`        LONGTEXT     DEFAULT NULL COMMENT '报告内容(JSON)',
                          `word_path`      VARCHAR(500) DEFAULT NULL COMMENT 'Word文件路径',
                          `pdf_path`       VARCHAR(500) DEFAULT NULL COMMENT 'PDF文件路径',
                          `download_count` INT          NOT NULL DEFAULT 0 COMMENT '下载次数',
                          `created_at`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                          `updated_at`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                          PRIMARY KEY (`id`),
                          UNIQUE KEY `uk_report_no` (`report_no`),
                          KEY `idx_review_id` (`review_id`),
                          KEY `idx_user_id` (`user_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '报告表';

-- ---------------------------------------------------------------------
-- 17. 系统配置表 (SysConfig)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `sys_config`;
CREATE TABLE `sys_config` (
                              `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '配置ID',
                              `config_key`   VARCHAR(128) NOT NULL COMMENT '配置键',
                              `config_value` TEXT         DEFAULT NULL COMMENT '配置值',
                              `description`  VARCHAR(255) DEFAULT NULL COMMENT '配置说明',
                              `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                              `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                              PRIMARY KEY (`id`),
                              UNIQUE KEY `uk_config_key` (`config_key`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统配置表';

-- ---------------------------------------------------------------------
-- 18. 操作日志表 (SysOperationLog)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `sys_operation_log`;
CREATE TABLE `sys_operation_log` (
                                     `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '日志ID',
                                     `user_id`        BIGINT       DEFAULT NULL COMMENT '用户ID',
                                     `operation`      VARCHAR(50)  DEFAULT NULL COMMENT '操作类型',
                                     `module`         VARCHAR(50)  DEFAULT NULL COMMENT '操作模块',
                                     `description`    VARCHAR(255) DEFAULT NULL COMMENT '操作描述',
                                     `request_method` VARCHAR(10)  DEFAULT NULL COMMENT '请求方法',
                                     `request_url`    VARCHAR(500) DEFAULT NULL COMMENT '请求URL',
                                     `request_params` TEXT         DEFAULT NULL COMMENT '请求参数',
                                     `response_data`  TEXT         DEFAULT NULL COMMENT '响应数据',
                                     `ip_address`     VARCHAR(50)  DEFAULT NULL COMMENT 'IP地址',
                                     `user_agent`     VARCHAR(500) DEFAULT NULL COMMENT '浏览器UA',
                                     `execution_time` INT          DEFAULT NULL COMMENT '执行时长(ms)',
                                     `status`         INT          DEFAULT NULL COMMENT '状态: 0-失败, 1-成功',
                                     `error_msg`      TEXT         DEFAULT NULL COMMENT '错误信息',
                                     `created_at`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                     PRIMARY KEY (`id`),
                                     KEY `idx_user_id` (`user_id`),
                                     KEY `idx_created_at` (`created_at`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '操作日志表';

-- ---------------------------------------------------------------------
-- 19. 用户存储设置表 (user_storage_settings)
-- 非实体类，由 SystemConfigMapper 使用（上传路径/审查报告路径）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS `user_storage_settings`;
CREATE TABLE `user_storage_settings` (
                                         `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                                         `user_id`      BIGINT       NOT NULL COMMENT '用户ID',
                                         `upload_path`  VARCHAR(500) DEFAULT NULL COMMENT '合同上传目录',
                                         `review_path`  VARCHAR(500) DEFAULT NULL COMMENT '审查报告目录',
                                         `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                         `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                         PRIMARY KEY (`id`),
                                         UNIQUE KEY `uk_user_id` (`user_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户存储设置表';
