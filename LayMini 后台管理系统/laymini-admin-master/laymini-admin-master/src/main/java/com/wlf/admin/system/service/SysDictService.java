package com.wlf.admin.system.service;

import cn.hutool.core.collection.CollUtil;
import cn.hutool.core.lang.Assert;
import cn.hutool.core.util.ObjUtil;
import cn.hutool.core.util.StrUtil;
import cn.hutool.extra.spring.SpringUtil;
import cn.hutool.http.HtmlUtil;
import cn.hutool.json.JSONUtil;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.wlf.admin.common.model.dto.ParamPage;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.system.domain.SysDict;
import com.wlf.admin.system.domain.SysDictData;
import com.wlf.admin.system.model.SysDictDataDO;
import com.wlf.admin.system.repository.SysDictDataRepository;
import com.wlf.admin.system.repository.SysDictRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class SysDictService {
    private final SysDictRepository sysDictRepository;
    private final SysDictDataRepository sysDictDataRepository;

    public Page<SysDict> getList(SysDict sysDict, ParamPage paramPage) {
        return sysDictRepository.lambdaQuery()
                .like(StrUtil.isNotBlank(sysDict.getDictName()), SysDict::getDictName, sysDict.getDictName())
                .like(StrUtil.isNotBlank(sysDict.getDictCode()), SysDict::getDictCode, sysDict.getDictCode())
                .page(paramPage.init());
    }

    public SysDict getById(Long id) {
        return sysDictRepository.getById(id);
    }

    public void save(SysDict sysDict) {
        sysDictRepository.save(sysDict);
    }

    public void update(SysDict sysDict) {
        Assert.notNull(sysDict.getId(), "主键不可为空");
        sysDictRepository.updateById(sysDict);
    }

    public void deleteById(Long id) {
        Assert.notNull(id, "<UNK>");
        sysDictRepository.removeById(id);
    }

    public AjaxBean getDataList(SysDictDataDO sysDict, ParamPage paramPage) {
        List<Long> dictIds = List.of();
        if (JSONUtil.isTypeJSON(sysDict.getDictIds())) {
            List<Long> longs = JSON.parseArray(HtmlUtil.unescape(sysDict.getDictIds()), Long.class);
            if (!longs.isEmpty()) {
                dictIds = longs;
            }
        }
        Page<SysDictData> page = sysDictDataRepository.lambdaQuery()
                .in(CollUtil.isNotEmpty(dictIds), SysDictData::getDictId, dictIds)
                .eq(ObjUtil.isNotNull(sysDict.getDictId()), SysDictData::getDictId, sysDict.getDictId())
                .like(StrUtil.isNotBlank(sysDict.getDataLabel()), SysDictData::getDataLabel, sysDict.getDataLabel())
                .like(StrUtil.isNotBlank(sysDict.getDataValue()), SysDictData::getDataValue, sysDict.getDataValue())
                .page(paramPage.init());

        return AjaxBean.okPage(page, SysDictDataDO.class, sysDictDataDO -> {
            SysDict dict = SpringUtil.getBean(this.getClass()).getById(sysDictDataDO.getDictId());
            if (dict != null) {
                sysDictDataDO.setDictCode(dict.getDictCode());
            }
        });
    }

    public SysDictData getDataById(Long id) {
        return sysDictDataRepository.getById(id);
    }

    public void saveData(SysDictData sysDict) {
        sysDictDataRepository.save(sysDict);
    }

    public void updateData(SysDictData sysDict) {
        Assert.notNull(sysDict.getId(), "主键不可为空");
        sysDictDataRepository.updateById(sysDict);
    }

    public void deleteDataById(Long id) {
        Assert.notNull(id, "<UNK>");
        sysDictDataRepository.removeById(id);
    }
}
