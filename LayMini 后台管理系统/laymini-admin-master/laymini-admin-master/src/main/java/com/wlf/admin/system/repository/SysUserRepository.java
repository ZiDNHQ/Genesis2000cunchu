package com.wlf.admin.system.repository;

import com.baomidou.mybatisplus.extension.repository.CrudRepository;
import com.wlf.admin.system.domain.SysUser;
import com.wlf.admin.system.mapper.SysUserMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Slf4j
@Service
public class SysUserRepository extends CrudRepository<SysUserMapper, SysUser> {


}
