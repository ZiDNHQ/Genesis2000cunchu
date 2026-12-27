<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>修改密码</title>
    <#include "../css.ftlh">
    <style>
        .layui-form-item .layui-input-company {
            width: auto;
            padding-right: 10px;
            line-height: 38px;
        }
    </style>
</head>
<body>
<div class="layuimini-container">
    <div class="layuimini-main">

        <div class="layui-form layuimini-form">
            <div class="layui-form-item">
                <label class="layui-form-label required">原密码</label>
                <div class="layui-input-block">
                    <input type="password" name="pass1" lay-verify="required|length" length="12"
                           lay-reqtext="原密码不能为空"
                           placeholder="请输入原密码" value="" class="layui-input">
                    <tip>填写自己原密码</tip>
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label required">新密码</label>
                <div class="layui-input-block">
                    <input type="password" name="pass2" lay-verify="required|length" length="12"
                           lay-reqtext="新密码不能为空"
                           placeholder="请输入新密码" value="" class="layui-input">
                    <tip>填写自己新密码</tip>
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label required">再输一次</label>
                <div class="layui-input-block">
                    <input type="password" name="pass3" lay-verify="required|length" length="12" lay-reqtext="不能为空"
                           placeholder="请输入新密码" value="" class="layui-input">
                    <tip>在输一次新密码</tip>
                </div>
            </div>

            <div class="layui-form-item">
                <div class="layui-input-block">
                    <button class="layui-btn layui-btn-normal" lay-submit lay-filter="saveBtn">确认</button>
                </div>
            </div>
        </div>
    </div>
</div>
<#include "../javascript.ftlh">
<script>
    layui.use(['miniTab'], function () {
        var form = layui.form,
            layer = layui.layer,
            miniTab = layui.miniTab;
        wa.verify(form)
        //监听提交
        form.on('submit(saveBtn)', function (data) {
            wa.confirm('确认修改密码', function (index) {
                wa.ajax('/userPass', data.field, (res) => {
                    layer.close(index);
                    wa.alert2(res.msg, function () {
                        top.location.href = "${request.contextPath}/login"
                    })
                }, {})
            })
            return false;
        });

    });
</script>
</body>
</html>