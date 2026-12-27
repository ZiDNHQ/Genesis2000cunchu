package com.wlf.admin.system.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.wlf.admin.system.domain.SysDept;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface SysDeptMapper extends BaseMapper<SysDept> {
    List<SysDept> recursionTree(@Param("id") Long id);
}