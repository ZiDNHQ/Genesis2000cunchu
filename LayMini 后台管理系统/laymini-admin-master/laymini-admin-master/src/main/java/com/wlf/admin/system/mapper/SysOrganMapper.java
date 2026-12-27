package com.wlf.admin.system.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.wlf.admin.system.domain.SysOrgan;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface SysOrganMapper extends BaseMapper<SysOrgan> {
    List<SysOrgan> recursionTree(@Param("id") Long id);
}