package com.wlf.admin.common.config;

import org.springframework.boot.autoconfigure.jackson.Jackson2ObjectMapperBuilderCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import static com.wlf.admin.common.util.JSON.getJackson2ObjectMapperBuilderCustomizer;

/**
 * Jackson,配置类
 */
@Configuration
public class JacksonConfig {
    /**
     * JSON，出入日期的全局处理，如果实体类上有格式注解以注解为准。
     */
    @Bean
    public Jackson2ObjectMapperBuilderCustomizer jackson2ObjectMapperBuilderCustomizer() {
        return getJackson2ObjectMapperBuilderCustomizer();
    }
}
