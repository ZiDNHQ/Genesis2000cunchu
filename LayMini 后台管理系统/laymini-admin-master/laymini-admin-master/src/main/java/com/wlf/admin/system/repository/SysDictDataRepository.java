package com.wlf.admin.system.repository;

import com.baomidou.mybatisplus.extension.repository.CrudRepository;
import com.wlf.admin.system.domain.SysDict;
import com.wlf.admin.system.domain.SysDictData;
import com.wlf.admin.system.mapper.SysDictDataMapper;
import com.wlf.admin.system.mapper.SysDictMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;


/**
 * 应该保证Repository中不引入其他资源，纯粹的一个数据库交互层，不应涉及到业务逻辑
 *
 * @author wlf 2025/6/14 09:29
 */

@Slf4j
@Service
public class SysDictDataRepository extends CrudRepository<SysDictDataMapper, SysDictData> {
}
