package com.wlf.admin.common.util;


import cn.hutool.core.date.DatePattern;
import cn.hutool.core.date.DateUtil;
import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.core.JsonGenerator;
import com.fasterxml.jackson.core.JsonParser;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.*;
import com.fasterxml.jackson.databind.ser.std.ToStringSerializer;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import com.fasterxml.jackson.datatype.jsr310.ser.LocalDateSerializer;
import com.fasterxml.jackson.datatype.jsr310.ser.LocalDateTimeSerializer;
import com.fasterxml.jackson.datatype.jsr310.ser.LocalTimeSerializer;
import org.springframework.boot.autoconfigure.jackson.Jackson2ObjectMapperBuilderCustomizer;
import org.springframework.http.converter.json.Jackson2ObjectMapperBuilder;

import java.io.IOException;
import java.math.BigInteger;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.Date;
import java.util.List;

/**
 * 不想用fastJSON的无奈之举，统一使用Jackson吧。
 * 只适用于Spring环境中，因为要从上下文环境中获取ObjectMapper,
 * 问：为什么要从上下文取，
 * 答：从上下文中取，能保证用的是一个对象，主要是共享配置，而不需要单独配置，保证行为的一致，
 */
public class JSON {

    private static final ObjectMapper objectMapper = createObjectMapper();

    /**
     * 很熟悉的API
     */

    public static <T> T parseObject(String text, Class<T> tClass) {
        try {
            return objectMapper.readValue(text, tClass);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }

    }

    public static <T> T parseObject(String text, TypeReference<T> valueTypeRef) {
        try {
            return objectMapper.readValue(text, valueTypeRef);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    public static String toJSONStr(Object o) {
        try {
            return objectMapper.writeValueAsString(o);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }

    }

    public static <T> List<T> parseArray(String text, Class<T> tClass) {
        try {
            JavaType javaType = objectMapper.getTypeFactory()
                    .constructParametricType(List.class, tClass);
            return objectMapper.readValue(text, javaType);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    /**
     * 功能描述: Jackson配置
     *
     * @author wlf 2025/3/4 20:07
     */
    public static Jackson2ObjectMapperBuilderCustomizer getJackson2ObjectMapperBuilderCustomizer() {
        return builder -> builder.modulesToInstall(getModel())
                // JSON中有的属性，但实体类中没有这个属性，默认true会报错，关闭false则不报错。
                .failOnUnknownProperties(true)
                // 为null的属性不进行序列化JSON的操作
                .serializationInclusion(JsonInclude.Include.NON_NULL)
                // 防止big-decimal科学计数法
                .featuresToEnable(JsonGenerator.Feature.WRITE_BIGDECIMAL_AS_PLAIN);
    }

    /**
     * 功能描述: 创建ObjectMapper
     *
     * @author wlf 2025/3/4 20:07
     */
    public static ObjectMapper createObjectMapper() {
        Jackson2ObjectMapperBuilder builder = new Jackson2ObjectMapperBuilder();
        getJackson2ObjectMapperBuilderCustomizer().customize(builder);
        return builder.createXmlMapper(false).build();
    }

    /**
     * 功能描述: 自定义序列化
     *
     * @author wlf 2023/9/15 23:06
     */
    private static JavaTimeModule getModel() {
        JavaTimeModule module = new JavaTimeModule();
        //localDateTime格式--yyyy-MM-dd HH:mm:ss
        module.addDeserializer(LocalDateTime.class,
                new JsonDeserializer<LocalDateTime>() {
                    @Override
                    public LocalDateTime deserialize(JsonParser p, DeserializationContext ctxt) throws IOException {
                        return DateUtil.parse(p.getValueAsString()).toLocalDateTime();
                    }
                });
        module.addSerializer(LocalDateTime.class, new LocalDateTimeSerializer(DateTimeFormatter.ofPattern(DatePattern.NORM_DATETIME_PATTERN)));
        // localDate格式化--yyyy-MM-dd
        module.addDeserializer(LocalDate.class,
                new JsonDeserializer<LocalDate>() {
                    @Override
                    public LocalDate deserialize(JsonParser p, DeserializationContext ctxt) throws IOException {
                        return DateUtil.parse(p.getValueAsString()).toLocalDateTime().toLocalDate();
                    }
                });
        module.addSerializer(LocalDate.class, new LocalDateSerializer(DateTimeFormatter.ofPattern(DatePattern.NORM_DATE_PATTERN)));
        // localTime格式化--HH:mm:ss
        module.addDeserializer(LocalTime.class,
                new JsonDeserializer<LocalTime>() {
                    @Override
                    public LocalTime deserialize(JsonParser p, DeserializationContext ctxt) throws IOException {
                        return DateUtil.parse(p.getValueAsString()).toLocalDateTime().toLocalTime();
                    }
                });
        module.addSerializer(LocalTime.class, new LocalTimeSerializer(DateTimeFormatter.ofPattern(DatePattern.NORM_TIME_PATTERN)));
        // 解决Date的格式化
        module.addDeserializer(Date.class,
                new JsonDeserializer<Date>() {
                    @Override
                    public Date deserialize(JsonParser p, DeserializationContext ctxt) throws IOException {
                        return DateUtil.parse(p.getValueAsString());
                    }
                });
        module.addSerializer(Date.class,
                new JsonSerializer<Date>() {
                    @Override
                    public void serialize(Date value, JsonGenerator gen, SerializerProvider serializers) throws IOException {
                        gen.writeString(DateUtil.date(value).toString(DatePattern.NORM_DATETIME_PATTERN));
                    }
                });

        // 解决JSON大数字精度问题
        module.addSerializer(Long.TYPE, ToStringSerializer.instance);
        module.addSerializer(Long.class, ToStringSerializer.instance);
        module.addSerializer(BigInteger.class, ToStringSerializer.instance);
        // 有小数点的数字建议全部使用BigDecimal类型，否则会有精度丢失问题。double,or float超过两位小数都会有精度丢失的问题
        return module;
    }

}
