<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <title>layui</title>
    <#include "../css.ftlh">
    <style>
        .layui-btn:not(.layui-btn-lg ):not(.layui-btn-sm):not(.layui-btn-xs) {
            height: 34px;
            line-height: 34px;
            padding: 0 8px;
        }
    </style>
</head>
<body>
<div class="layuimini-container">
    <div class="layuimini-main">
        <div class="layui-row">
            <div class=" layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <fieldset class="table-search-fieldset">
                    <legend>搜索信息</legend>
                    <div style="margin: 10px 10px 10px 10px">
                        <form class="layui-form layui-form-pane" action="">
                            <div class="layui-form-item">
                                <div class="layui-inline">
                                    <label class="layui-form-label">字典名称</label>
                                    <div class="layui-input-inline">
                                        <input type="text" name="dictName" autocomplete="off" class="layui-input">
                                    </div>
                                </div>
                                <div class="layui-inline">
                                    <label class="layui-form-label">字典编码</label>
                                    <div class="layui-input-inline">
                                        <input type="text" name="dictCode" autocomplete="off" class="layui-input">
                                    </div>
                                </div>
                                <div class="layui-inline">
                                    <button type="submit" class="layui-btn " lay-submit
                                            lay-filter="data-search-btn"><i class="layui-icon"></i> 搜 索
                                    </button>
                                    <button type="reset" class="layui-btn layui-btn-primary" lay-on="reset"
                                    >清 空
                                    </button>
                                </div>
                            </div>
                        </form>
                    </div>
                </fieldset>

                <script type="text/html" id="toolbar">
                    <div class="layui-btn-container">
                        <#if hasPerm('dict:addForm')>
                            <button class="layui-btn layui-btn-normal layui-btn-sm data-add-btn" lay-event="add">新增
                            </button></#if>
                    </div>
                </script>

                <table class="layui-hide" id="dataTable" lay-filter="dataTable"></table>

                <script type="text/html" id="tool">
                    <#if hasPerm('dict:editForm')>
                        <a class="layui-btn layui-btn-normal layui-btn-xs data-count-edit"
                           lay-event="edit">修改</a>
                    </#if>
                    <#if hasPerm('dict:del')>
                        <a class="layui-btn layui-btn-xs layui-btn-danger data-count-delete"
                           lay-event="delete">删除</a>
                    </#if>
                </script>
            </div>
            <div class="layui-col-xs6 layui-col-sm6 layui-col-md6 layui-col-lg6">
                <fieldset class="table-search-fieldset">
                    <legend>搜索信息</legend>
                    <div style="margin: 10px 10px 10px 10px">
                        <form class="layui-form layui-form-pane" action="">
                            <div class="layui-form-item">
                                <div class="layui-inline">
                                    <label class="layui-form-label">字典值</label>
                                    <div class="layui-input-inline">
                                        <input type="text" name="dataValue" autocomplete="off" class="layui-input">
                                    </div>
                                </div>
                                <div class="layui-inline">
                                    <label class="layui-form-label">字典名</label>
                                    <div class="layui-input-inline">
                                        <input type="text" name="dataLabel" autocomplete="off" class="layui-input">
                                    </div>
                                </div>
                                <div class="layui-inline">
                                    <button type="submit" class="layui-btn" lay-submit
                                            lay-filter="data-search-btn2"><i class="layui-icon"></i> 搜 索
                                    </button>
                                    <button type="reset" class="layui-btn layui-btn-primary" lay-on="reset2">清 空
                                    </button>
                                </div>
                            </div>
                        </form>
                    </div>
                </fieldset>

                <script type="text/html" id="toolbar">
                    <div class="layui-btn-container">
                        <#if hasPerm('dict:addForm')>
                            <button class="layui-btn layui-btn-normal layui-btn-sm data-add-btn" lay-event="add-info">
                                新增
                            </button>
                        </#if>
                    </div>
                </script>

                <table class="layui-hide" id="dataInfoTable" lay-filter="dataInfoTable"></table>

                <script type="text/html" id="tool">
                    <#if hasPerm('dict:editForm')>
                        <a class="layui-btn layui-btn-normal layui-btn-xs data-count-edit"
                           lay-event="edit">修改</a>
                    </#if>
                    <#if hasPerm('dict:del')>
                        <a class="layui-btn layui-btn-xs layui-btn-danger data-count-delete"
                           lay-event="delete">删除</a>
                    </#if>
                </script>
            </div>
        </div>
    </div>
</div>

<#include "../javascript.ftlh">
<script>
    layui.use(function () {
        const $ = layui.jquery;
        const table = layui.table;
        const form = layui.form;
        const tree = layui.tree;
        const util = layui.util;
        const layer = layui.layer;

        table.render({
            elem: '#dataTable',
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
                {field: 'dictName', width: 160, title: '字典名称'},
                {field: 'dictCode', width: 160, title: '字典编码'},
                {
                    title: '状态', width: 90, templet: function (d) {
                        let checked = '';
                        if (d.status === '0') {
                            checked = 'checked';
                        }
                        return '<input type="checkbox" name="status" value="' + d.id + '" title="启用|禁用" lay-skin="switch" lay-filter="status"' + checked + '>';
                    }
                },
                {field: 'remark', width: 160, title: '备注'},
                {title: '操作', minWidth: 150, toolbar: '#tool', align: "center", fixed: 'right'},
            ]],
            limits: [10, 15, 20, 25, 50, 100],
            limit: 15,
            page: true,
        });


        table.render({
            elem: '#dataInfoTable',
            url: 'listData',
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
                {field: 'dictCode', width: 160, title: '字典编码'},
                {field: 'dataValue', width: 160, title: '字典值'},
                {field: 'dataLabel', width: 160, title: '字典名'},
                {field: 'sort', width: 80, title: '排序'},
                {
                    title: '状态', width: 90, templet: function (d) {
                        let checked = '';
                        if (d.status === '0') {
                            checked = 'checked';
                        }
                        return '<input type="checkbox" name="status" value="' + d.id + '" title="启用|禁用" lay-skin="switch" lay-filter="status2"' + checked + '>';
                    }
                },
                {field: 'remark', width: 160, title: '备注'},
                {title: '操作', minWidth: 150, toolbar: '#tool', align: "center", fixed: 'right'},
            ]],
            limits: [10, 15, 20, 25, 50, 100],
            limit: 15,
            page: true,
        });

        // 行单击事件( 双击事件为: rowDouble )
        table.on('row(dataTable)', function (obj) {
            // 标注当前点击行的选中状态
            obj.setRowChecked({
                type: 'checkbox' // radio 单选模式；checkbox 复选模式
            });
            $('button[lay-filter=data-search-btn2]').click()
        });


        //监听表格复选框选择
        table.on('checkbox(dataTable)', function (obj) {
            $('button[lay-filter=data-search-btn2]').click()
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

        // 监听搜索操作
        form.on('submit(data-search-btn2)', function (data) {
            const checkStatus = table.checkStatus('dataTable')
                , checkData = checkStatus.data;

            //执行搜索重载
            table.reloadData('dataInfoTable', {
                page: {
                    curr: 1
                }
                , where: {...data.field, dictIds: JSON.stringify(checkData.map(i => i.id))}
            });
            return false;
        });

        util.on({
            reset: function () {
                table.reloadData('dataTable', {
                    page: {
                        curr: 1
                    }
                    , where: {}
                });
            },
            reset2: function () {
                table.reloadData('dataInfoTable', {
                    page: {
                        curr: 1
                    }
                    , where: {}
                });
            }
        })
        // 状态 - 开关操作
        form.on('switch(status)', function (obj) {
            const id = this.value;
            wa.ajax('/dict/update', {id: id, status: obj.elem.checked ? '0' : '1'}, function (res) {
            }, {msg: '修改中'})
        });

        // 状态 - 开关操作
        form.on('switch(status2)', function (obj) {
            const id = this.value;
            wa.ajax('/dict/updateData', {id: id, status: obj.elem.checked ? '0' : '1'}, function (res) {
            }, {msg: '修改中'})
        });
        /**
         * toolbar监听事件
         */
        table.on('toolbar(dataTable)', function (obj) {
            if (obj.event === 'add') {  // 监听添加操作
                layer.open({
                    title: '新增字典',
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
            if (obj.event === 'refresh') {
                $('button[type=submit]').click()
            }
        });
        /**
         * toolbar监听事件
         */
        table.on('toolbar(dataInfoTable)', function (obj) {
            const checkStatus = table.checkStatus('dataTable')
                , checkData = checkStatus.data;
            if (checkData.length === 0) {
                return wa.error("请先选择字典类型")
            }
            if (obj.event === 'add') {  // 监听添加操作
                layer.open({
                    title: '新增字典选项',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: true,
                    area: ['80%', '80%'],
                    content: 'addDataForm?dictId=' + checkData[0].id,
                    end: function () {
                        table.reloadData('dataInfoTable', {})
                    }
                });
            }
            if (obj.event === 'refresh') {
                $('button[lay-filter=data-search-btn2]').click()
            }
        });

        table.on('tool(dataTable)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit') {

                layer.open({
                    title: '修改字典',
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
                layer.confirm('确认删除?', function (index) {
                    wa.ajax('/dict/del', {id: data.id}, (res) => {
                        wa.alert(res.msg, () => {
                            table.reloadData('dataTable', {})
                            layer.close(index);
                        })
                    }, {type: 'get'})


                });
            }
        });

        table.on('tool(dataInfoTable)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit') {
                layer.open({
                    title: '修改字典选项',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: true,
                    area: ['80%', '80%'],
                    content: 'editDataForm?id=' + data.id,
                    end: function () {
                        table.reloadData('dataInfoTable', {})
                    }
                });
                return false;
            }
            if (obj.event === 'delete') {
                layer.confirm('确认删除?', function (index) {
                    wa.ajax('/dictData/del', {id: data.id}, (res) => {
                        wa.alert(res.msg, () => {
                            table.reloadData('dataInfoTable', {})
                            layer.close(index);
                        })
                    }, {type: 'get'})


                });
            }
        });
    });
</script>
</body>
</html>