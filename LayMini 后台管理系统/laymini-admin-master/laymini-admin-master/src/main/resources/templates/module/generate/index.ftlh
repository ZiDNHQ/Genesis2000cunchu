<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>layui</title>
    <#include "../../css.ftlh">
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
                            <label class="layui-form-label">表名称</label>
                            <div class="layui-input-inline">
                                <input autocomplete="off" class="layui-input" name="tableName" placeholder=""
                                       type="text">
                            </div>
                        </div>
                        <div class="layui-inline mt5">
                            <label class="layui-form-label">创建时间</label>
                            <div class="layui-input-inline input-sm">
                                <input class="layui-input" id="startTime" name="params[beginTime]"
                                       placeholder="开始时间"
                                       type="text"/>
                            </div>
                            <span class="layui-form-mid">-</span>
                            <div class="layui-input-inline input-sm">
                                <input class="layui-input" id="endTime" name="params[endTime]" placeholder="结束时间"
                                       type="text"/>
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
            <button class="layui-btn layui-btn-sm layui-btn-normal" lay-event="batch-gencode"><i class="layui-icon">&#xe654;</i>生成
            </button>
            <button class="layui-btn layui-btn-sm" lay-event="import"><i class="layui-icon">&#xe654;</i>导入
            </button>
            <button class="layui-btn layui-btn-sm layui-btn-danger" lay-event="batch-remove"><i class="layui-icon">&#xe640;</i>删除
            </button>
        </script>

        <table class="layui-hide" id="dataTable" lay-filter="dataTable"></table>

        <script type="text/html" id="tool">
            <a href="javascript:;" lay-event="preview" class="layui-btn layui-btn-xs">
                预览
            </a>
            <a href="javascript:;" lay-event="edit" class="layui-btn layui-btn-xs layui-bg-blue">
                编辑
            </a>
            <a href="javascript:;" lay-event="del" class="layui-btn layui-btn-xs layui-btn-danger">
                删除
            </a>
            <a href="javascript:;" lay-event="gencode" class="layui-btn layui-btn-xs layui-bg-orange">
                导出
            </a>
        </script>

    </div>
</div>
<#include "../../javascript.ftlh">
<script src="${request.contextPath}/static/lib/xm-select/xm-select.js?v=2.0.0" charset="utf-8"></script>
<script>
    layui.use(function () {
        var $ = layui.jquery,
            form = layui.form,
            dropdown = layui.dropdown,
            table = layui.table;

        table.render({
            elem: '#dataTable',
            url: 'list',
            method: 'post',
            scrollPos: 'fixed',
            height: 'full-' + parseInt(60 + $('fieldset').height()),
            toolbar: '#toolbar',
            defaultToolbar: ['filter', 'exports', 'print', {
                title: '提示',
                layEvent: 'refresh',
                icon: 'layui-icon-refresh'
            }],
            response: {
                statusCode: 200 //规定成功的状态码，默认：0
            },
            where: {},
            cols: [[
                {type: 'checkbox', width: 60},
                {field: 'tableName', title: '表名称'},
                {field: 'tableComment', title: '表描述'},
                {field: 'className', title: '实体类名称'},
                {field: 'createTime', title: '创建时间', width: 160, sort: true},
                {field: 'updateTime', title: '更新时间', width: 160},
                {title: '操作', minWidth: 200, toolbar: '#tool', align: "center"}
            ]],
            limits: [10, 15, 20, 25, 50, 100],
            limit: 15,
            page: true,
        });

        // 监听重置按钮
        $('button[type=reset]').click(function () {

        })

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
            if (obj.event === 'more') {
                // 更多 - 下拉菜单
                dropdown.render({
                    elem: this, // 触发事件的 DOM 对象
                    show: true, // 外部事件触发即显示
                    data: [
                        {
                            title: '查看',
                            id: 'detail'
                        },
                        {
                            title: '删除',
                            id: 'del'
                        },
                    ],
                    click: function (menudata) {
                        if (menudata.id === 'detail') {
                            layer.msg('查看操作，当前行 ID:' + data.id);
                        } else if (menudata.id === 'del') {
                            layer.confirm('确认删除行 [id: ' + data.id + '] 么', function (index) {
                                obj.del(); // 删除对应行（tr）的DOM结构
                                layer.close(index);
                                // 向服务端发送删除指令
                            });
                        }
                    },
                    align: 'right', // 右对齐弹出
                    style: 'box-shadow: 1px 1px 10px rgb(0 0 0 / 12%);' // 设置额外样式
                })
            }
        });
    });
</script>

</body>
</html>