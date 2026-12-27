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
        <input type="tel" name="id" value="${role.id}" class="layui-input layui-hide">
        <div class="layui-row layui-col-space5">
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">角色名</label>
                    <div class="layui-input-block">
                        <input type="text" name="name"
                               value="${role.name}"
                               lay-verify="required"
                               autocomplete="off" class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">首页路径</label>
                    <div class="layui-input-block">
                        <input type="text" name="homePath" lay-verify="required"
                               value="${role.homePath}"
                               autocomplete="off" class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">状态</label>
                    <div class="layui-input-block">
                        <#list baseStatusList as item>
                            <input type="radio" name="status"
                                   <#if role.status == item.code>checked=""</#if>
                                   value="${item.code}"
                                   title="${item.desc}">
                        </#list>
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
        //监听提交
        form.on('submit(saveBtn)', function (data) {
            wa.ajax('/role/update', data.field, function (res) {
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