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
        <div class="layui-row layui-col-space5">
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">上级菜单</label>
                    <div class="layui-input-block">
                        <input type="tel" name="id" value="${menu.id}" class="layui-input layui-hide">
                        <input type="tel" name="pid" value="${parent.id}" class="layui-input layui-hide">
                        <div id="parent-select"></div>
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">菜单名称</label>
                    <div class="layui-input-block">
                        <input type="text" name="name" value="${menu.name}" lay-verify="required"
                               autocomplete="off" class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">菜单URL</label>
                    <div class="layui-input-block">
                        <input type="text" name="url" value="${menu.url!}"
                               autocomplete="off" class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">权限标识</label>
                    <div class="layui-input-block">
                        <input type="text" name="auth" value="${menu.auth!}"
                               autocomplete="off"
                               class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">类型</label>
                    <div class="layui-input-block">
                        <#list menuTypeList as item >
                            <input type="radio" name="type"
                                   value="${item.name()}"
                                   title="${item.desc}"
                                    <#if menu.type == item.name() >
                                        checked=""
                                    </#if>
                            >
                        </#list>
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">排序</label>
                    <div class="layui-input-block">
                        <input type="text" name="sort" value="${menu.sort}" lay-verify="required|number"
                               autocomplete="off" class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs12 layui-col-sm12 layui-col-md12 layui-col-lg12">
                <div class="layui-form-item">
                    <label class="layui-form-label">图标</label>

                    <div class="layui-input-inline">
                        <input type="text" name="menuIcon"
                               value="${menu.menuIcon!}"
                               autocomplete="off" class="layui-input">
                    </div>
                    <div class="layui-input-inline" style="width: 400px">
                        <input type="text" id="iconPicker" value="${menu.menuIcon!}" class="hide">
                    </div>
                </div>
            </div>

            <div class="layui-col-xs12 layui-col-sm12 layui-col-md12 layui-col-lg12">
                <div class="layui-form-item">
                    <label class="layui-form-label">备注</label>
                    <div class="layui-input-block">
                    <textarea name="remark"
                              lay-verify="length"
                              length="120"
                              placeholder="请输入内容" class="layui-textarea">${menu.remark!}</textarea>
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
<script src="${request.contextPath}/static/lib/xm-select/xm-select.js?v=2.0.0" charset="utf-8"></script>
<script>
    layui.use(['iconPickerFa'], function () {
        var form = layui.form,
            layer = layui.layer,
            iconPickerFa = layui.iconPickerFa,
            $ = layui.$;
        wa.verify(form);

        //父级选择
        const parentSelect = xmSelect.render({
            el: '#parent-select',
            model: {label: {type: 'text'}},
            radio: true,
            filterable: true,
            clickClose: true,
            tree: {
                show: true,
                strict: false,
                expandedKeys: true,
            },
            height: '400px',
            data: ${menuTree?no_esc},
            initValue: ['${parent.id}']
        })

        iconPickerFa.render({
            // 选择器，推荐使用input
            elem: '#iconPicker',
            // fa 图标接口
            url: "${request.contextPath}/static/lib/font-awesome-4.7.0/less/variables.less",
            // 是否开启搜索：true/false
            search: true,
            // 是否开启分页
            page: true,
            // 每页显示数量，默认12
            limit: 20,
            // 点击回调
            click: function (data) {
                $('input[name=menuIcon]').val('fa ' + data.icon)
            },
            // 渲染成功后的回调
            success: function (d) {
            }
        });
        const urlJq = $('input[name=url]');
        const repl = function () {
            let url = urlJq.val()
            if (url.indexOf('http') === -1) {
                let authJq = $('input[name=auth]');
                // 如果权限标识中输入框中有值，则不根据url规则生成
                authJq.val(url.replaceAll('/', ':'))
            }
        }
        urlJq.blur(() => {
            repl()
        })
        urlJq.change(function () {
            repl()
        })
        //监听提交
        form.on('submit(saveBtn)', function (data) {
            const parentIdsArr = parentSelect.getValue('value');
            if (parentIdsArr.length === 0) {
                wa.error('上级菜单不可为空!')
                return false;
            }
            data.field.pid = parentIdsArr[0];
            wa.ajax('/menu/update', data.field, function (res) {
                wa.alert2(res.msg, function () {
                    parent.treeTable.reloadData('treeTable');
                    wa.closeCurrView();
                })
            }, {})
            return false;
        });

    });
</script>
</body>
</html>