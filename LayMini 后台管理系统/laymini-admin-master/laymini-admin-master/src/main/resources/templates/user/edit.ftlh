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
        <input class="layui-hide" name="id" value="${user.id}">
        <div class="layui-row layui-col-space5">
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">角色</label>
                    <div class="layui-input-block">
                        <div id="role-select"></div>
                    </div>
                </div>
            </div>


            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">用户名</label>
                    <div class="layui-input-block">
                        <input type="text" name="name" value="${user.name}"
                               placeholder="请输入用户名"
                               lay-verify="required|length" length="8" autocomplete="off"
                               class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">机构</label>
                    <div class="layui-input-block">
                        <div id="organ-select"></div>
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">部门</label>
                    <div class="layui-input-block">
                        <div id="dept-select"></div>
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">用户状态</label>
                    <div class="layui-input-block">
                        <#list userStatusList as item >
                            <input type="radio" name="status"
                                   value="${item.code}"
                                   title="${item.desc}"
                                    <#if item.code == user.status>
                                        checked=""
                                    </#if>
                            >
                        </#list>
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
                              placeholder="请输入内容" class="layui-textarea">${user.remark!}</textarea>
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
    layui.use(function () {
        var form = layui.form,
            $ = layui.$;
        wa.verify(form)
        const formData = ${formData?no_esc};
        const roleSelect = xmSelect.render({
            el: '#role-select',
            toolbar: {
                show: true,
                showIcon: false,
                list: ['ALL', 'CLEAR', 'REVERSE']
            },
            height: '400px',
            filterable: true,
            autoRow: true,
            data: formData.roleList,
            initValue: ${user.roleIdsStr?no_esc},
        })

        const organSelect = xmSelect.render({
            el: '#organ-select',
            tree: {
                show: true,
                strict: false,
                expandedKeys: true,
            },
            height: '400px',
            autoRow: true,
            filterable: true,
            clickClose: false,
            data: formData.organList,
            initValue: ${user.organIdsStr?no_esc},
        })

        const deptSelect = xmSelect.render({
            el: '#dept-select',
            tree: {
                show: true,
                strict: false,
                expandedKeys: true,
            },
            height: '400px',
            autoRow: true,
            filterable: true,
            clickClose: false,
            data: formData.deptList,
            initValue: ${user.deptIdsStr?no_esc},
        })
        //监听提交
        form.on('submit(saveBtn)', function (data) {
            const roleIdsArr = roleSelect.getValue('value');

            if (roleIdsArr.length === 0) {
                wa.error('请至少勾选一个角色!')
                return false;
            }
            data.field.roleIdsStr = JSON.stringify(roleIdsArr)

            const organIdsArr = organSelect.getValue('value');
            if (organIdsArr.length === 0) {
                wa.error('请至少勾选一个机构!')
                return false;
            }
            data.field.organIdsStr = JSON.stringify(organIdsArr)

            const deptIdsArr = deptSelect.getValue('value');
            if (deptIdsArr.length === 0) {
                wa.error('请至少勾选一个部门!')
                return false;
            }
            data.field.deptIdsStr = JSON.stringify(deptIdsArr)

            wa.ajax('/user/update', data.field, function (res) {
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