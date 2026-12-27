package com.wlf.admin.system.controller;

import cn.hutool.core.date.DateTime;
import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.StrUtil;
import cn.hutool.extra.spring.SpringUtil;
import cn.hutool.http.HtmlUtil;
import com.baomidou.mybatisplus.core.toolkit.IdWorker;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.toolkit.Db;
import com.wlf.admin.common.model.dto.Const;
import com.wlf.admin.common.model.dto.ParamPage;
import com.wlf.admin.common.model.em.DelType;
import com.wlf.admin.common.model.em.IntervalUnit;
import com.wlf.admin.common.model.em.JobType;
import com.wlf.admin.common.quartz.QuartzService;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.system.domain.ScheduleJob;
import com.wlf.admin.system.domain.ScheduleLog;
import org.quartz.Scheduler;
import org.quartz.impl.triggers.CronTriggerImpl;
import org.quartz.spi.OperableTrigger;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.ModelAndView;

import jakarta.annotation.Resource;
import java.text.ParseException;
import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.Date;
import java.util.LinkedList;
import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/schedule")
public class ScheduleController {
    @Resource
    private Scheduler scheduler;

    @GetMapping("/main")
    ModelAndView indexHtml() {
        ModelAndView view = new ModelAndView("schedule/index");
        view.addObject("taskName", Const.TaskBeanKey);
        view.addObject("jobTypeList", List.of(JobType.values()));
        view.addObject("intervalUnitList", List.of(IntervalUnit.values()));
        return view;
    }


    @GetMapping("/addForm")
    ModelAndView addFormHtml() {
        ModelAndView view = new ModelAndView("schedule/add");
        view.addObject("beanNameList", getBeanNameList());
        view.addObject("jobTypeList", List.of(JobType.values()));
        view.addObject("intervalUnitList", List.of(IntervalUnit.values()));
        return view;
    }

    @GetMapping("/editForm")
    ModelAndView editFormHtml(Long id) {
        ModelAndView view = new ModelAndView("schedule/edit");
        view.addObject("beanNameList", getBeanNameList());
        view.addObject("job", Db.getById(id, ScheduleJob.class));
        view.addObject("jobTypeList", List.of(JobType.values()));
        view.addObject("intervalUnitList", List.of(IntervalUnit.values()));
        return view;
    }

    /**
     * 开启或停止定时任务
     *
     * @return 操作结果
     */
    @GetMapping("/updateStatus")
    AjaxBean updateStatus(Long id) {
        ScheduleJob job = Db.getById(id, ScheduleJob.class);
        if (job.getStatus() == 0) {
            job.setStatus(1);
            QuartzService.pauseJob(scheduler, id);
        } else {
            job.setStatus(0);
            QuartzService.resumeJob(scheduler, id);
        }
        return AjaxBean.getByBool(Db.updateById(job), "操作成功", "操作失败");
    }

    /**
     * 获取任务列表
     *
     * @param job       查询参数
     * @param paramPage 分页
     * @return 任务列表
     */
    @PostMapping("/list")
    AjaxBean list(ScheduleJob job, ParamPage paramPage) {
        Page<ScheduleJob> page = Db.lambdaQuery(ScheduleJob.class)
                .like(StrUtil.isNotBlank(job.getName()), ScheduleJob::getName, job.getName())
                .page(paramPage.init());
        return AjaxBean.okPage(page);
    }

    @PostMapping("/add")
    AjaxBean add(ScheduleJob job) {
        job.setId(IdWorker.getId());
        job.setCronExpression(job.getCronExpression().trim());
        QuartzService.createJob(scheduler, job);
        return AjaxBean.getByBool(Db.save(job));
    }


    @PostMapping("/update")
    AjaxBean update(ScheduleJob job) {
        job.setCronExpression(job.getCronExpression().trim());
        QuartzService.updateJob(scheduler, job);
        return AjaxBean.getByBool(Db.updateById(job));
    }


    /**
     * 根据任务ID运行一个任务
     *
     * @param id 任务ID
     * @return 运行状态
     */
    @GetMapping("/run")
    AjaxBean run(Long id) {
        ScheduleJob job = Db.getById(id, ScheduleJob.class);
        QuartzService.run(scheduler, job);
        return AjaxBean.okMsg();
    }

    /**
     * 删除一个任务
     *
     * @param id 任务ID
     * @return 删除结果
     */
    @PostMapping("/del")
    AjaxBean del(Long id) {
        QuartzService.deleteJob(scheduler, id);
        Db.removeById(id, ScheduleJob.class);
        Db.lambdaUpdate(ScheduleLog.class).eq(ScheduleLog::getJobId, id).remove();
        return AjaxBean.okMsg();
    }

    @PostMapping("/delAll")
    AjaxBean delAll(String ids) {
        List<Long> longs = JSON.parseArray(HtmlUtil.unescape(ids), Long.class);
        for (Long aLong : longs) {
            QuartzService.deleteJob(scheduler, aLong);
            Db.removeById(aLong, ScheduleJob.class);
            Db.lambdaUpdate(ScheduleLog.class).eq(ScheduleLog::getJobId, aLong).remove();
        }
        return AjaxBean.okMsg();
    }


    @GetMapping("/logForm")
    ModelAndView logForm(Long id) {
        ModelAndView view = new ModelAndView("schedule/log");
        view.addObject("id", id);
        return view;
    }

    /**
     * 功能描述: 三方Cron表达式写法地址
     *
     * @author wlf 2023/12/1 17:42
     */
    @GetMapping("/cronForm")
    ModelAndView cronForm() {
        return new ModelAndView("schedule/cron");
    }

    /**
     * 描述: 在线表达式
     *
     * @author wlf 2024/12/25 15:02
     */
    @GetMapping("/cronExpr")
    ModelAndView cronExpr() {
        return new ModelAndView("schedule/cronExpr");
    }

    /**
     * 描述: 解析Cron表达式
     * <p>
     * {
     * "dateList": [
     * "2024-12-25 15:03:00",
     * "2024-12-25 15:03:01",
     * "2024-12-25 15:04:00",
     * "2024-12-25 15:04:01",
     * "2024-12-25 15:05:00",
     * "2024-12-25 15:05:01",
     * "2024-12-25 15:06:00",
     * "2024-12-25 15:06:01",
     * "2024-12-25 15:07:00",
     * "2024-12-25 15:07:01"
     * ]
     * }
     * <p>
     * <p>
     * {
     * "dateList": [
     * "<span style='color:red'>表达式格式不正确：'?' can only be specified for Day-of-Month or Day-of-Week.</span>"
     * ]
     * }
     *
     * @author wlf 2024/12/25 15:04
     */
    @PostMapping("/cronExpr")
    AjaxBean cronExpr(String crontab) {
        AjaxBean okMsg = AjaxBean.okMsg();
        if (StrUtil.hasEmpty(crontab)) {
            okMsg.put("dateList", List.of("<span style='color:red'>表达式不可为空</span>"));
            return okMsg;
        }
        try {
            List<String> strings = cronExpressionToExecuteDates(crontab);
            okMsg.put("dateList", strings);
        } catch (Exception e) {
            okMsg.put("dateList", List.of("<span style='color:red'>表达式格式错误,解析失败!" + e.getMessage() + "</span>"));
        }
        return okMsg;
    }


    /**
     * 描述: 根据cron表达式推算最近20次执行的时间
     *
     * @author wlf 2024/12/20 16:00
     */
    private List<String> cronExpressionToExecuteDates(String cronExpression) throws ParseException {
        CronTriggerImpl cronTriggerImpl = new CronTriggerImpl();
        cronTriggerImpl.setCronExpression(cronExpression);//这里写要准备猜测的cron表达式

        LinkedList<Date> lst = new LinkedList<>();

        OperableTrigger t = (OperableTrigger) cronTriggerImpl.clone();

        DateTime form = DateUtil.date();
        DateTime to = DateUtil.offsetYear(form, 2);
        if (t.getNextFireTime() == null) {
            t.setStartTime(form);
            t.setEndTime(to);
            t.computeFirstFireTime(null);
        }

        while (true) {
            Date d = t.getNextFireTime();
            if (d != null && lst.size() < 10) {
                if (d.before(form)) {
                    t.triggered(null);
                    continue;
                }
                if (d.after(to)) {
                    break;
                }
                lst.add(d);
                t.triggered(null);
            } else {
                break;
            }
        }
        return lst.stream().map(i -> DateUtil.format(i, "yyyy-MM-dd HH:mm:ss")).collect(Collectors.toList());
    }

    /**
     * 获取任务日子列表
     *
     * @param paramPage 分页
     * @return 日志列表
     */
    @PostMapping("/logList")
    AjaxBean logList(Long id, ParamPage paramPage) {
        Page<ScheduleLog> page = Db.lambdaQuery(ScheduleLog.class)
                .eq(id != null, ScheduleLog::getJobId, id)
                .orderByDesc(ScheduleLog::getId)
                .page(paramPage.init());
        for (ScheduleLog record : page.getRecords()) {
            record.setJobName(Db.getById(record.getJobId(), ScheduleJob.class).getName());
        }
        return AjaxBean.okPage(page);
    }

    /**
     * 删除任务执行日志
     */
    @PostMapping("/logDel")
    AjaxBean logDel(DelType type, Long id) {
        switch (type) {
            case YEAR:
                Db.lambdaUpdate(ScheduleLog.class).le(ScheduleLog::getCreateTime, LocalDateTime.now().minusYears(1)).eq(ScheduleLog::getJobId, id).remove();
                break;
            case YI:
                Db.lambdaUpdate(ScheduleLog.class).le(ScheduleLog::getCreateTime, LocalDateTime.now().minusMonths(1)).eq(ScheduleLog::getJobId, id).remove();
                break;
            case SAN:
                Db.lambdaUpdate(ScheduleLog.class).le(ScheduleLog::getCreateTime, LocalDateTime.now().minusMonths(3)).eq(ScheduleLog::getJobId, id).remove();
                break;
            case LIU:
                Db.lambdaUpdate(ScheduleLog.class).le(ScheduleLog::getCreateTime, LocalDateTime.now().minusMonths(6)).eq(ScheduleLog::getJobId, id).remove();
                break;
            case ALL:
                Db.lambdaUpdate(ScheduleLog.class).eq(ScheduleLog::getJobId, id).remove();
                break;
        }
        return AjaxBean.okMsg();
    }

    @PostMapping("/logDelAll")
    AjaxBean logDelAll(String ids) {
        return AjaxBean.getByBool(Db.removeByIds(JSON.parseArray(HtmlUtil.unescape(ids), Long.class), ScheduleLog.class));
    }

    /**
     * 获取spring容器里的beanName
     *
     * @return beanName集合
     */
    private List<String> getBeanNameList() {
        List<String> list = Arrays.asList(SpringUtil.getApplicationContext().getBeanDefinitionNames());
        return list.stream().filter(i -> i.contains(Const.TaskBeanKey)).collect(Collectors.toList());
    }

}
