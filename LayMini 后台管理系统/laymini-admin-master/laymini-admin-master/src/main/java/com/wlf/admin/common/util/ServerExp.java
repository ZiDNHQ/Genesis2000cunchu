package com.wlf.admin.common.util;

import lombok.Getter;
import lombok.Setter;

/**
 * 自定义服务异常
 *
 * @author wlf 2025/6/14 10:03
 */
@Getter
@Setter
public class ServerExp extends RuntimeException {
    /**
     * 默认异常码=500
     */
    private Integer code = 500;

    public ServerExp(String message) {
        super(message);
    }

    public ServerExp(String message, Throwable cause) {
        super(message, cause);
    }

    public ServerExp(Integer code, String message) {
        super(message);
        this.code = code;
    }
}
