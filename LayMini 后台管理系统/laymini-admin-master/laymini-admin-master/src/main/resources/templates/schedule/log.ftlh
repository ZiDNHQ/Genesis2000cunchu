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
        <script type="text/html" id="toolbar">
            <div class="layui-btn-container">
                <#if hasPerm('schedule:logDelAll')>
                    <button class="layui-btn layui-btn-sm layui-btn-danger data-delete-btn" lay-event="delete">删除
                    </button></#if>
                <#if hasPerm('schedule:logDel')>
                    <button class="layui-btn layui-btn-sm layui-btn-danger data-delete-btn" lay-event="delete-all">删除全部
                    </button>
                    <button class="layui-btn layui-btn-sm layui-btn-danger data-delete-btn" lay-event="delete-yi">
                        删除一个月前
                    </button>
                    <button class="layui-btn layui-btn-sm layui-btn-danger data-delete-btn" lay-event="delete-san">
                        删除三个月前
                    </button>
                    <button class="layui-btn layui-btn-sm layui-btn-danger data-delete-btn" lay-event="delete-liu">
                        删除六个月前
                    </button>
                    <button class="layui-btn layui-btn-sm layui-btn-danger data-delete-btn" lay-event="delete-year">
                        删除一年前
                    </button>
                </#if>
            </div>
        </script>
        <table class="layui-hide" id="dataTable" lay-filter="dataTableFilter"></table>

    </div>
</div>
<#include "../javascript.ftlh">
<script>
    layui.use(function () {
        var $ = layui.jquery,
            form = layui.form,
            table = layui.table;
        let id = '${id}';
        table.render({
            elem: '#dataTable',
            url: 'logList',
            method: 'post',
            toolbar: '#toolbar',
            scrollPos: 'fixed',
            defaultToolbar: ['filter', 'exports', 'print', {
                title: '提示',
                layEvent: 'refresh',
                icon: 'layui-icon-refresh'
            }],
            height: 'full-40',
            //  lineStyle: 'height: 151px;', // 定义表格的多行样式
            response: {
                statusCode: 200 //规定成功的状态码，默认：0
            },
            cols: [[
                {type: "checkbox", width: 50},
                {field: 'jobName', width: 120, title: '任务名称'},
                {field: 'beanName', width: 120, title: 'Bean名称'},
                {field: 'params', width: 120, title: '运行参数'},
                {
                    field: 'status', width: 110, title: '执行结果', templet: function (d) {
                        if (d.status === 0) {
                            return '<span>成功</span>'
                        }
                        if (d.status === 1) {
                            return '<span style="color: red" title="' + d.error + '">失败<i class=" layui-icon layui-icon-help"></i></span>'
                        }
                    }, align: "center"
                },
                {field: 'times', width: 90, title: '耗时/ms'},
                {field: 'createTime', minWidth: 120, title: '执行时间'},
            ]],
            limits: [10, 15, 20, 25, 50, 100],
            limit: 15,
            page: true,
            where: {
                id: id
            }
        });
        /**
         * toolbar监听事件
         */
        table.on('toolbar(dataTableFilter)', function (obj) {
            if (obj.event === 'delete') {  // 监听删除操作
                var checkStatus = table.checkStatus('dataTable')
                    , data = checkStatus.data;
                if (data.length === 0) {
                    return wa.error('请至少勾选一条数据')
                }
                layer.confirm('确定删除日志?', function () {
                    wa.ajax("/schedule/logDelAll", {ids: JSON.stringify(data.map(i => i.id))}, (res) => {
                        wa.alert(res.msg, () => {
                            table.reloadData('dataTable', {})
                        })
                    }, {})
                });
            }
            if (obj.event === 'refresh') {
                table.reloadData('dataTable', {})
            }

            if (obj.event === 'delete-all') {
                delType(id, 'ALL')
            }
            if (obj.event === 'delete-yi') {
                delType(id, 'YI')
            }
            if (obj.event === 'delete-san') {
                delType(id, 'SAN')
            }
            if (obj.event === 'delete-liu') {
                delType(id, 'LIU')
            }
            if (obj.event === 'delete-year') {
                delType(id, 'YEAR')
            }
        });

        function delType(id, type) {
            wa.confirm('确认删除?', (index) => {
                wa.ajax("/schedule/logDel", {type: type, id: id}, (res) => {
                    wa.msg(res.msg)
                    table.reloadData('dataTable', {})
                }, {})
            })
        }
    });
</script>

</body>
</html>