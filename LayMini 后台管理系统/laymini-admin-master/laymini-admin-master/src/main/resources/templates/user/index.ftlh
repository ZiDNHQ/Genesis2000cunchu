<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>layui</title>
    <#include "../css.ftlh">
</head>
<body>
<div class="layuimini-container">
    <div class="layuimini-main">

        <fieldset class="table-search-fieldset">
            <legend>搜索信息</legend>
            <div style="margin: 10px 10px 10px 10px">
                <form class="layui-form layui-form-pane" action="">
                    <div class="layui-form-item">
                        <div class="layui-inline">
                            <label class="layui-form-label">用户ID</label>
                            <div class="layui-input-inline">
                                <input type="text" name="loginNo" lay-affix="clear" autocomplete="off"
                                       class="layui-input">
                            </div>
                        </div>
                        <div class="layui-inline">
                            <label class="layui-form-label">用户姓名</label>
                            <div class="layui-input-inline">
                                <input type="text" name="name" lay-affix="clear" autocomplete="off" class="layui-input">
                            </div>
                        </div>
                        <div class="layui-inline">
                            <label class="layui-form-label">创建时间</label>
                            <div class="layui-input-block">
                                <div class="layui-inline" id="createTimeList">
                                    <div class="layui-input-inline">
                                        <input type="text" autocomplete="off" name="createTimeStart" class="layui-input"
                                               placeholder="开始日期">
                                    </div>
                                    <div class="layui-form-mid">-</div>
                                    <div class="layui-input-inline">
                                        <input type="text" autocomplete="off" name="createTimeEnd" class="layui-input"
                                               placeholder="结束日期">
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="layui-inline">
                            <button type="submit" class="layui-btn" lay-submit
                                    lay-filter="data-search-btn"><i class="layui-icon"></i> 搜 索
                            </button>
                            <button type="reset" class="layui-btn layui-btn-primary" lay-submit
                            >清 空
                            </button>
                        </div>
                    </div>
                </form>
            </div>
        </fieldset>
        <div>
            <table class="layui-hide" id="dataTable" lay-filter="dataTable"></table>
        </div>
        <script type="text/html" id="toolbar">
            <div class="layui-btn-container">
                <#if hasPerm('user:addForm')>
                    <button class="layui-btn layui-btn-normal layui-btn-sm data-add-btn" lay-event="add"> 新增</button>
                </#if>
                <#if hasPerm('user:delAll')>
                    <button class="layui-btn layui-btn-sm layui-btn-danger data-delete-btn layui-hide layui-anim"
                            lay-event="delete"> 删除
                    </button></#if>
            </div>
        </script>
        <script type="text/html" id="tool">
            {{# if (d.id !== '1') { }}
            <#if hasPerm('user:editForm')>
                <a class="layui-btn layui-btn-normal layui-btn-xs data-count-edit" lay-event="edit">修改</a>
            </#if>
            <#if hasPerm('user:reset')>
                <a class="layui-btn layui-btn-xs data-count-edit" lay-event="reset">重置密码</a>
            </#if>
            <#if hasPerm('user:del')>
                <a class="layui-btn layui-btn-xs layui-btn-danger data-count-delete" lay-event="delete">删除</a>
            </#if>
            {{# } }}
        </script>

    </div>
</div>
<#include "../javascript.ftlh">
<script>
    layui.use(function () {
        var $ = layui.jquery,
            form = layui.form,
            laydate = layui.laydate,
            table = layui.table;
        table.render({
            elem: '#dataTable',
            id: 'dataTable',
            url: 'list',
            height: 'full-' + parseInt(60 + $('fieldset').height()),
            scrollPos: 'fixed',
            method: 'post',
            toolbar: '#toolbar',
            defaultToolbar: ['filter', 'exports', 'print', {
                title: '提示',
                layEvent: 'refresh',
                icon: 'layui-icon-refresh'
            }],
            response: {
                statusCode: 200 //规定成功的状态码，默认：0
            },
            cols: [[
                {type: "checkbox", width: 50},
                {field: 'loginNo', width: 80, title: 'ID'},
                {field: 'name', minWidth: 120, title: '用户名'},
                {
                    width: 120, title: '角色', templet: function (d) {
                        if (d.roleList.length === 0) {
                            return '<span style="color: red">' + "角色信息丢失" + '</span>'
                        } else {
                            return d.roleList.map(i => i.name).toString()
                        }
                    }
                },
                {
                    minWidth: 120, title: '机构', templet: function (d) {
                        if (d.organList.length === 0) {
                            return '<span style="color: red">' + "机构信息丢失" + '</span>'
                        } else {
                            return d.organList.map(i => i.name).toString()
                        }
                    }
                },
                {
                    minWidth: 120, title: '部门', templet: function (d) {
                        if (d.deptList.length === 0) {
                            return '<span style="color: red">' + "部门信息丢失" + '</span>'
                        } else {
                            return d.deptList.map(i => i.name).toString()
                        }
                    }
                },
                {
                    field: 'status', width: 70, title: '状态', templet: function (d) {
                        if (d.status === '0') {
                            return '<span>' + '启用' + '</span>'
                        }
                        if (d.status === '1') {
                            return '<span style="color: red">' + '禁用' + '</span>'
                        }
                    }
                },
                {field: 'remark', minWidth: 120, title: '备注'},
                {field: 'createTime', minWidth: 160, title: '创建时间'},
                {title: '操作', fixed: 'right', width: 200, toolbar: '#tool', align: "center"}
            ]],
            limits: [10, 15, 20, 25, 50, 100],
            limit: 15,
            page: true,

        });
        /*日期区间渲染*/
        laydate.render({
            elem: '#createTimeList',
            range: ['input[name="createTimeStart"]', 'input[name="createTimeEnd"]'],
            type: "datetime",
            rangeLinked: true, // 开启日期范围选择时的区间联动标注模式 ---  2.8+ 新增
            shortcuts: wa.dateShortcuts(),
        });
        // 监听搜索操作
        form.on('submit(data-search-btn)', function (data) {
            //执行搜索重载
            table.reloadData('dataTable', {
                page: {
                    curr: 1
                }
                , where: data.field
            });

            return false;
        });

        /**
         * toolbar监听事件
         */
        table.on('toolbar(dataTable)', function (obj) {
            if (obj.event === 'add') {  // 监听添加操作
                layer.open({
                    title: '新增用户',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: true,
                    area: ['80%', '80%'],
                    content: 'addForm',
                    end: function () {
                        table.reloadData('dataTable', {})
                    }
                });
            }
            if (obj.event === 'delete') {  // 监听删除操作
                var checkStatus = table.checkStatus('dataTable')
                    , data = checkStatus.data;
                if (data.length === 0) {
                    return wa.error('请至少勾选一条数据')
                }
                layer.confirm('确定删除用户?', function () {
                    wa.ajax("/user/delAll", {ids: JSON.stringify(data.map(i => i.id))}, (res) => {
                        wa.alert(res.msg, () => {
                            table.reloadData('dataTable', {})
                        })
                    }, {})

                });
            }

            if (obj.event === 'refresh') {
                $('button[type=submit]').click()
            }
        });

        //监听表格复选框选择
        table.on('checkbox(dataTable)', function (obj) {
            var checkStatus = table.checkStatus('dataTable')
                , data = checkStatus.data;
            let delB = $('button[lay-event=delete]');
            if (delB) {
                if (data.length === 0) {
                    delB.removeClass('layui-anim-fadein');
                    setTimeout(function () {
                        delB.addClass('layui-hide')
                    });
                } else {
                    delB.removeClass('layui-anim-fadeout')
                    setTimeout(function () {
                        delB.addClass('layui-anim-fadein');
                        delB.removeClass('layui-hide')
                    })
                }
            }
        });

        table.on('tool(dataTable)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit') {
                layer.open({
                    title: '修改用户',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: true,
                    area: ['80%', '80%'],
                    content: 'editForm?id=' + data.id,
                    end: function () {
                        table.reloadData('dataTable', {})
                    }
                });
                return false;
            }
            if (obj.event === 'delete') {
                layer.confirm('确定删除用户?', function (index) {
                    wa.ajax("/user/del", {id: data.id}, (res) => {
                        obj.del();
                        layer.close(index);
                    }, {type: 'get'})

                });
            }
            if (obj.event === 'reset') {
                layer.confirm('确定重置密码?重置过后不可恢复!', function (index) {
                    wa.ajax("/user/reset", {id: data.id}, (res) => {
                        layer.close(index);
                        wa.msg(res.msg)
                    }, {type: 'get'})

                });
            }
        });
    });
</script>

</body>
</html>