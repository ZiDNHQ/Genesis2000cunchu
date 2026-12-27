package com.wlf.admin;

import cn.hutool.core.collection.ListUtil;
import cn.hutool.core.date.DateUtil;
import cn.hutool.core.io.FileUtil;
import cn.hutool.core.io.resource.ResourceUtil;
import cn.hutool.core.lang.Dict;
import cn.hutool.core.text.AntPathMatcher;
import cn.hutool.core.util.IdUtil;
import cn.hutool.core.util.NumberUtil;
import cn.hutool.db.Db;
import cn.hutool.db.Entity;
import cn.hutool.extra.spring.SpringUtil;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.module.pay.task.CommonTask;
import com.wlf.admin.system.service.SysOrganService;
import com.zaxxer.hikari.HikariDataSource;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

import jakarta.annotation.Resource;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;

@SpringBootTest
class AdminApplicationTests {
    @Resource
    private SysOrganService organService;
    @Test
    void contextLoads() {
        Dict dict = Dict.create();
        dict.set("date", DateUtil.date());
        dict.set("LocalDateTime", DateUtil.date().toLocalDateTime());
        dict.set("LocalDate", DateUtil.date().toLocalDateTime().toLocalDate());
        dict.set("LocalTime", DateUtil.date().toLocalDateTime().toLocalTime());
        dict.set("BigDecimal", new BigDecimal("123434324333235151323423.343123"));
        dict.set("Double", Double.valueOf("123434451323423.343"));

        Double  a = 123434451323423.34346;
        System.out.println(NumberUtil.decimalFormat("#.00000", a));
        System.out.println(a);//201111.05
        BigDecimal decimal = new BigDecimal(a);
        System.out.println(decimal);//201111.0499999999883584678173065185546875
        System.out.println(decimal.setScale(5, RoundingMode.HALF_UP));//201111.0

        double d = 201111.054;
        System.out.println(d);//201111.05
        BigDecimal decimal2 = new BigDecimal(d);
        System.out.println(decimal2);//201111.0499999999883584678173065185546875
        System.out.println(decimal2.setScale(1, RoundingMode.HALF_UP));//201111.0


        System.out.println(JSON.toJSONStr(dict));
    }



    public static void main(String[] args) {
        /*
         * 可以做URLs匹配，规则如下
         * ？匹配一个字符
         * *匹配0个或多个字符
         * **匹配0个或多个目录
         */

        //  /trip/api/*x    匹配 /trip/api/x，/trip/api/ax，/trip/api/abx ；但不匹配 /trip/abc/x；
        //  /trip/a/a?x    匹配 /trip/a/abx；但不匹配 /trip/a/ax，/trip/a/abcx
        //  /**/api/alie   匹配 /trip/api/alie，/trip/dax/api/alie；但不匹配 /trip/a/api
        //  /**/*.htmlm   匹配所有以.htmlm结尾的路径
        AntPathMatcher pathMatcher = new AntPathMatcher();

        List<String> ignoreList = ListUtil.of("/static/**", "/api/**");

        boolean match = pathMatcher.match("/api/**", "/api/233/2333");

        String requestPath = "/api/2333";

        for (String s : ignoreList) {
            System.out.println("requestPath==" + requestPath);
            System.out.println("ignorePath==" + s);
            if (pathMatcher.match(s, requestPath)) {
                System.out.println("是需要忽略的路径");
            } else {
                System.out.println("需要往下走的路径");
            }
        }

        // System.out.println(match);
    }
}
