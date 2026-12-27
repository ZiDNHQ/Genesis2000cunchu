package com.wlf.admin;

import cn.hutool.core.date.*;

import java.util.Date;

public class Main {
    public static void main(String[] args) {
        long between = DateUtil.between(DateUtil.offsetMinute(DateUtil.date(),190), DateUtil.date(), DateUnit.MINUTE);
        System.out.println(between /  60F);

    }
}