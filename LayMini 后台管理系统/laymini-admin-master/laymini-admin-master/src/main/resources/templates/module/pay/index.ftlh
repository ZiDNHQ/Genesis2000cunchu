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
                            <label class="layui-form-label">机构</label>
                            <div class="layui-input-inline">
                                <div id="organ-select"></div>
                            </div>
                        </div>
                        <div class="layui-inline">
                            <label class="layui-form-label">下拉搜索1</label>
                            <div class="layui-input-inline">
                                <select name="">
                                    <option value="">请选择</option>
                                    <option value="1">选项一</option>
                                    <option value="2">选项二</option>
                                </select>
                            </div>
                        </div>
                        <div class="layui-inline">
                            <label class="layui-form-label">下拉搜索2</label>
                            <div class="layui-input-inline">
                                <select name="userId">
                                    <option value="">请选择</option>
                                    <#list userList as item>
                                        <option value="${item.id}">${item.name}</option>
                                    </#list>

                                </select>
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
                <button class="layui-btn layui-btn-normal layui-btn-sm data-add-btn" lay-event="add"> 新增</button>
                <button class="layui-btn layui-btn-sm layui-btn-danger data-delete-btn" lay-event="delete"> 删除
                </button>
            </div>
        </script>

        <table class="layui-hide" id="dataTable" lay-filter="dataTable"></table>

        <script type="text/html" id="tool">
            <a class="layui-btn layui-btn-normal layui-btn-xs data-count-edit" lay-event="edit">修改</a>
            <a class="layui-btn layui-btn-xs layui-btn-danger data-count-delete" lay-event="delete">删除</a>
            <a class="layui-btn layui-btn-xs" lay-event="more">
                更多
                <i class="layui-icon layui-icon-down"></i>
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

        let organSelect = wa.organSelect('#organ-select', ${organTree?no_esc});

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
            where: {
                organIdsStr: JSON.stringify([])
            },
            cols: [[
                {type: "checkbox", width: 50},
                {field: 'organName', width: 120, title: '机构名称'},
                {field: 'orderNo', minWidth: 120, title: '订单编号'},
                {field: 'amount', width: 120, title: '订单金额'},
                {field: 'createTime', width: 160, title: '入库时间'},
                {title: '操作', minWidth: 200, toolbar: '#tool', align: "center"}
            ]],
            limits: [10, 15, 20, 25, 50, 100],
            limit: 15,
            page: true,
        });

        // 监听重置按钮
        $('button[type=reset]').click(function () {
            organSelect.setValue([])
        })

        // 监听搜索操作
        form.on('submit(data-search-btn)', function (data) {
            organSelect.closed();
            data.field.organIdsStr = JSON.stringify(organSelect.getTreeValue().map(i => i.value))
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