<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>layui</title>
    <#include "../css.ftlh">
    <style>
        body {
            background-color: #ffffff;
        }
    </style>
</head>
<body>
<div>
    <form class="layui-form layuimini-form layui-form-pane">
        <input class="layui-hide" name="id" value="${job.id}">
        <div class="layui-row layui-col-space5">
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">任务名称</label>
                    <div class="layui-input-block">
                        <input type="text" name="name" value="${job.name}"
                               placeholder="请输入任务名称"
                               lay-verify="required" autocomplete="off"
                               class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">Bean名称</label>
                    <div class="layui-input-block">
                        <select name="beanName" lay-verify="required" placeholder="请选择Bean名称">
                            <option value=""></option>
                            <#list beanNameList as item>
                                <option value="${item}"
                                        <#if item == job.beanName>
                                            selected=""
                                        </#if>
                                >${item}</option>
                            </#list>

                        </select>
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">运行参数</label>
                    <div class="layui-input-block">
                        <input type="text" name="params" value="${job.params!}"
                               placeholder="请输入运行参数" autocomplete="off"
                               class="layui-input">
                    </div>
                </div>
            </div>

            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">任务类型</label>
                    <div class="layui-input-block">
                        <#list jobTypeList as item>
                            <input type="radio" name="jobType"
                                   value="${item.value}"
                                   title="${item.desc}"
                                    <#if item.value == job.jobType> checked=""</#if>
                            >
                        </#list>
                    </div>
                </div>
            </div>

            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">时间单位</label>
                    <div class="layui-input-block">
                        <select name="intervalUnit" lay-verify="required" placeholder="请选择间隔时间单位">
                            <option value=""></option>
                            <#list intervalUnitList as item>
                                <option value="${item.value}" <#if item.value == job.intervalUnit>selected</#if>>${item.desc}</option>
                            </#list>

                        </select>
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">间隔时间</label>
                    <div class="layui-input-block">
                        <input type="text" name="interval" value="${job.interval!}"
                               placeholder="请输入间隔时间"
                               autocomplete="off"
                               class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label ">Cron表达式</label>
                    <div class="layui-input-block">
                        <input type="text" name="cronExpression" value="${job.cronExpression!}"
                               placeholder="请输入Cron表达式"
                               autocomplete="off"
                               class="layui-input">
                        <tips>不知道怎么写，点这里<i id="cron" class="layui-icon layui-icon-question"></i></tips>
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">状态</label>
                    <div class="layui-input-block">
                        <input type="radio" name="status"
                               value="0"
                               title="运行"
                                <#if job.status == 0>
                                    checked=""
                                </#if>
                        >
                        <input type="radio" name="status"
                               value="1"
                               title="停止"
                                <#if job.status == 1>
                                    checked=""
                                </#if>
                        >
                    </div>
                </div>
            </div>
            <div class="layui-col-xs12 layui-col-sm12 layui-col-md12 layui-col-lg12">
                <div class="layui-form-item layui-form-text">
                    <label class="layui-form-label">备注</label>
                    <div class="layui-input-block">
                    <textarea name="remark"
                              lay-verify="length"
                              length="120"
                              placeholder="请输入内容" class="layui-textarea">${job.remark!}</textarea>
                    </div>
                </div>
            </div>
        </div>
        <div style="text-align: center">
            <button class="layui-btn" lay-submit="" lay-filter="saveBtn">立即提交</button>
            <button type="reset" class="layui-btn layui-btn-primary">重置</button>
        </div>
    </form>
</div>

<#include "../javascript.ftlh">
<script>
    layui.use(function () {
        var form = layui.form,
            $ = layui.$;
        wa.verify(form)
        $('#cron').click(function () {
            parent.miniTab.openNewTabByIframe({
                href: "schedule/cronForm",
                title: "cron表达式",
            });
        })
        //监听提交
        form.on('submit(saveBtn)', function (data) {
            if (data.field.jobType === 0) {
                if (data.field.cronExpression) {
                    return   wa.error2('任务类型为cron模式时，cron表达式不可为空')
                }
            }
            if (data.field.jobType === 1) {
                if (data.field.interval) {
                    return wa.error2('任务类型为间隔模式时，间隔时间不可为空')
                }
            }
            wa.ajax('/schedule/update', data.field, function (res) {
                wa.alert2(res.msg, function () {
                    wa.closeCurrView();
                })
            }, {})
            return false;
        });

    });
</script>
</body>
</html>