package com.wlf.admin.common.model.em;

import com.wlf.admin.common.model.dto.Const;
import lombok.Getter;

/**
 * 自定义序列
 */
@Getter
public enum SerialType {
    // 登陆序号
    LOGIN_NO(4, RestType.NONE),

    ;

    // 序列长度，长度不够补零
    private final Integer length;
    // 重置类别
    private final RestType restType;

    SerialType(Integer length, RestType restType) {
        this.length = length;
        this.restType = restType;
    }

    public RestType getType() {
        return restType;
    }

    @Getter
    public enum RestType {
        //  每天重置。。。。最后一个为不重置；
        // 每天重置或者每月，每年重置等，作为主键时前面需要带上相应的日期，不然，就没有不然了。
        // 就是如果是每年重置主键应该是Year+Serial
        // 就是如果是每月重置主键应该是Year+Month+Serial
        // 就是如果是每天重置主键应该是Year+Month+Day+Serial
        // 设置不重置时，序列长度最好设置长点。不然可能会不够用。
        DAY("yyyy-MM-dd"), MONTH("yyyy-MM"), YEAR("yyyy"), NONE("");

        private final String format;

        RestType(String format) {
            this.format = format;
        }

    }
}
