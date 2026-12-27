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
                            <label class="layui-form-label">任务名称</label>
                            <div class="layui-input-inline">
                                <input type="text" name="name" autocomplete="off" class="layui-input">
                            </div>
                        </div>
                        <div class="layui-inline">
                            <button type="submit" class="layui-btn " lay-submit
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

        <script type="text/html" id="toolbar">
            <div class="layui-btn-container">
                <#if hasPerm('schedule:addForm')>
                    <button class="layui-btn layui-btn-normal layui-btn-sm data-add-btn" lay-event="add"> 新增
                    </button>
                </#if>
                <#if hasPerm('schedule:delAll')>
                    <button class="layui-btn layui-hide layui-btn-sm layui-btn-danger data-delete-btn layui-anim"
                            lay-event="delete"> 删除
                    </button>
                </#if>
            </div>
        </script>
        <table class="layui-hide" id="dataTable" lay-filter="dataTable"></table>

        <script type="text/html" id="tool">
            <#if hasPerm('schedule:editForm')>
                <a class="layui-btn layui-btn-normal layui-btn-xs data-count-edit" lay-event="edit">修改</a></#if>
            <#if hasPerm('schedule:run')>
                <a class="layui-btn layui-btn-xs data-count-edit" lay-event="run">运行一次</a>
            </#if>
            <#if hasPerm('schedule:logForm')>
                <a class="layui-btn layui-btn-xs layui-btn-primary" lay-event="log">日志</a></#if>
            <#if hasPerm('schedule:del')>
                <a class="layui-btn layui-btn-xs layui-btn-danger data-count-delete" lay-event="delete">删除</a></#if>
        </script>

    </div>
</div>
<#include "../javascript.ftlh">
<script>
    var miniTab
    layui.use(['miniTab'], function () {
        var $ = layui.jquery,
            form = layui.form,
            table = layui.table;
        miniTab = layui.miniTab;

        table.render({
            elem: '#dataTable',
            url: 'list',
            method: 'post',
            height: 'full-' + parseInt(60 + $('fieldset').height()),
            scrollPos: 'fixed',
            toolbar: '#toolbar',
            defaultToolbar: ['filter', 'exports', 'print', {
                title: '提示',
                layEvent: 'refresh',
                icon: 'layui-icon-refresh'
            }],
            //  lineStyle: 'height: auto;', // 定义表格的多行样式
            /*css: [ // 直接给当前表格主容器重置 css 样式
                '.layui-table-page{text-align: center;}' // 让分页栏居中
            ].join(''),*/
            response: {
                statusCode: 200 //规定成功的状态码，默认：0
            },
            cols: [[
                {type: "checkbox", width: 50},
                {field: 'name', width: 120, title: '任务名称'},
                {
                    field: 'beanName', minWidth: 120, title: 'Bean名称', templet: function (d) {
                        return d.beanName.replace('${taskName}', '') // 过滤前缀
                    }
                },
                {field: 'params', width: 120, title: '运行参数'},
                {
                    field: 'jobType', width: 120, title: '任务类型', templet: function (d) {
                        <#list jobTypeList as item>
                        if (d.jobType === ${item.value}) {
                            return '${item.desc}'
                        }
                        </#list>

                    }
                },
                {
                    field: 'interval', width: 120, title: '间隔时长', templet: function (d) {
                        let unit = '';
                        <#list intervalUnitList as item>
                        if (d.intervalUnit === ${item.value}) {
                            unit = '${item.desc}'
                        }
                        </#list>
                        return (d.interval||'0') + unit
                    }
                },
                {field: 'cronExpression', width: 110, title: 'cron表达式'},
                {field: 'remark', minWidth: 120, title: '备注'},

                {
                    field: 'status', width: 100, title: '状态', fixed: 'right', templet: function (d) {
                        return '<input type="checkbox" lay-skin="switch" value="' + d.id + '" lay-filter="taskStatus" ' +
                            'lay-text="运行|停止"' + (d.status === 0 ? 'checked=""' : '') + ' >'
                    }, align: "center"
                },
                {title: '操作', fixed: 'right', width: 240, toolbar: '#tool', align: "center"}
            ]],
            limits: [10, 15, 20, 25, 50, 100],
            limit: 15,
            page: true,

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
        // 更新任务状态
        form.on('switch(taskStatus)', function (obj) {
            wa.ajax('/schedule/updateStatus', {id: obj.value}, (res) => {
                wa.msg(res.msg)
                table.reloadData('dataTable', {})
            }, {type: 'get'})
        })
        /**
         * toolbar监听事件
         */
        table.on('toolbar(dataTable)', function (obj) {
            if (obj.event === 'add') {  // 监听添加操作
                layer.open({
                    title: '新增任务',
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
                layer.confirm('确定删除任务?', function () {
                    wa.ajax("/schedule/delAll", {ids: JSON.stringify(data.map(i => i.id))}, (res) => {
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
                    title: '修改任务',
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
            if (obj.event === 'log') {

                layer.open({
                    title: '查看日志',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: true,
                    area: ['80%', '80%'],
                    content: 'logForm?id=' + data.id,
                    end: function () {
                    }
                });
                return false;
            }

            if (obj.event === 'delete') {
                layer.confirm('确定删除任务?', function (index) {
                    wa.ajax("/schedule/del", {id: data.id}, (res) => {
                        obj.del();
                        layer.close(index);
                    }, {})

                });
            }
            if (obj.event === 'run') {
                wa.ajax('/schedule/run', {id: data.id}, (res) => {
                    wa.msg(res.msg)
                }, {type: 'get'})
            }

        });
    });
</script>
</body>
</html>