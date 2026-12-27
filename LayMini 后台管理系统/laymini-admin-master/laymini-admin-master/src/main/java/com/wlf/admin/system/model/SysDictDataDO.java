package com.wlf.admin.system.model;

import com.baomidou.mybatisplus.annotation.*;
import com.wlf.admin.system.domain.SysDictData;
import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.io.Serial;
import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 字典数据表
 */
@Getter
@Setter
public class SysDictDataDO extends SysDictData {

    private String dictIds;
    private String dictCode;
}