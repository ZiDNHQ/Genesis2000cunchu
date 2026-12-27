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
                    <label class="layui-form-label">上级机构</label>
                    <div class="layui-input-block">
                        <input type="tel" name="pid" value="${parent.id}" class="layui-input layui-hide">
                        <div id="parent-select"></div>
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">机构名称</label>
                    <div class="layui-input-block">
                        <input type="text" name="name" lay-verify="required"
                               autocomplete="off" class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">机构编号</label>
                    <div class="layui-input-block">
                        <input type="text" name="organNo" lay-verify="required"
                               autocomplete="off" class="layui-input">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label required">排序</label>
                    <div class="layui-input-block">
                        <input type="text" name="sort" lay-verify="required|number"
                               autocomplete="off" class="layui-input" value="0">
                    </div>
                </div>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <div class="layui-form-item">
                    <label class="layui-form-label">状态</label>
                    <div class="layui-input-block">
                        <#list baseStatusList as item>
                            <input type="radio" name="status"
                                   <#if defaultStatus == item.code>checked=""</#if>
                                   value="${item.code}"
                                   title="${item.desc}">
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
                              placeholder="请输入内容" class="layui-textarea"></textarea>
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
        var form = layui.form;
        wa.verify(form);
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
            data: ${organTree?no_esc},
            initValue: ['${parent.id}']
        })
        //监听提交
        form.on('submit(saveBtn)', function (data) {
            const parentIdsArr = parentSelect.getValue('value');
            if (parentIdsArr.length === 0) {
                wa.error('上级机构不可为空!')
                return false;
            }
            data.field.pid = parentIdsArr[0];
            wa.ajax('/organ/add', data.field, function (res) {
                wa.alert2(res.msg, function () {
                    if ('${parent.id}' !== '0') {
                        let obj = parent.treeTable.getNodeById('treeTable', '${parent.id}');
                        parent.treeTable.addNodes('treeTable', {
                            parentIndex: obj.dataIndex,
                            data: res.data
                        });
                    }
                    wa.closeCurrView();
                })
            }, {})
            return false;
        });

    });
</script>
</body>
</html>