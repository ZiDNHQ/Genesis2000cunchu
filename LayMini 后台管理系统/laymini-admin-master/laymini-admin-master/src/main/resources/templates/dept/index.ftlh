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
    <input id="anchorPoint" value="" type="hidden">
    <div class="layuimini-main">
        <fieldset class="table-search-fieldset">
            <legend>搜索信息</legend>
            <div style="margin: 10px 10px 10px 10px">
                <form class="layui-form layui-form-pane" action="#" id="menuForm">
                    <div class="layui-form-item">
                        <div class="layui-inline">
                            <label class="layui-form-label">部门编号</label>
                            <div class="layui-input-inline">
                                <input type="text" name="organNo" autocomplete="off" class="layui-input">
                            </div>
                        </div>
                        <div class="layui-inline">
                            <label class="layui-form-label">部门名称</label>
                            <div class="layui-input-inline">
                                <input type="text" name="name" autocomplete="off" class="layui-input">
                            </div>
                        </div>
                        <div class="layui-inline">
                            <button type="submit" class="layui-btn" lay-submit
                                    lay-filter="data-search-btn"><i class="layui-icon"></i> 搜 索
                            </button>
                            <button type="reset" class="layui-btn layui-btn-primary" lay-reset id="clearForm"><i
                                        class="layui-icon">&#xe639;</i> 清 空
                            </button>
                        </div>
                    </div>
                </form>
            </div>
        </fieldset>
        <div>
            <table id="treeTable" class="layui-hide" lay-filter="treeTable"></table>
        </div>
    </div>
</div>
<script type="text/html" id="toolbar">
    <div class="layui-btn-group">
        <button class="layui-btn layui-btn-sm layui-btn-normal" lay-event="btn-expand">全部展开</button>
        <button class="layui-btn layui-btn-sm" lay-event="btn-fold">全部折叠</button>
    </div>
    <#if hasPerm('organ:addForm')>
        <button class="layui-btn layui-btn-sm layui-btn-normal" lay-event="add">新增</button></#if>
</script>
<!-- 操作列 -->
<script type="text/html" id="tool">
    <#if hasPerm('organ:addForm')>
        <a class="layui-btn layui-btn-normal layui-btn-xs" lay-event="add">新增子级</a></#if>
    <#if hasPerm('organ:editForm')>
        <a class="layui-btn layui-btn-xs" lay-event="edit">修改</a></#if>
    <a class="layui-btn layui-btn-primary layui-btn-xs" lay-event="more">
        更多
        <i class="layui-icon layui-icon-down"></i>
    </a>
</script>
<#include "../javascript.ftlh">
<script>
    var treeTable;
    layui.use(function () {
        const $ = layui.jquery;
        const form = layui.form;
        treeTable = layui.treeTable;
        dropdown = layui.dropdown;
        treeTable.render({
            id: 'treeTable',
            elem: '#treeTable',
            url: 'list',
            method: 'post',
            scrollPos: 'fixed',
            height: 'full-' + parseInt(60 + $('fieldset').height()),
            toolbar: '#toolbar',
            defaultToolbar: ['filter', {
                title: "刷新",
                layEvent: "refresh",
                icon: 'layui-icon-refresh'
            }],
            tree: {
                data: {
                    rootPid: "0"
                }
            },
            cols: [[
                {type: 'numbers'},
                {field: 'name', minWidth: 200, title: '部门名称'},
                {field: 'organNo', width: 100, title: '部门编号'},
                {
                    width: 80, align: 'center', title: '状态',
                    templet: function (d) {
                        if (d.status === '0') {
                            return '<span>启用</span>'
                        }
                        if (d.status === '1') {
                            return '<span style="color: red">禁用</span>'
                        }
                    }
                },
                {
                    field: 'sort',
                    title: '排序 <i class="layui-icon layui-icon-tips layui-font-14" lay-event="email-tips" title="新增修改过后排序不正确时,点击右上角刷新按钮刷新即可" style="margin-left: 5px;"></i>',
                    fieldTitle: '排序',
                    width: 100,
                    align: 'center',
                    edit: 'text'
                },
                {field: 'remark', title: '备注'},
                {templet: '#tool', fixed: 'right', width: 220, align: 'center', title: '操作'}
            ]],
        })

        treeTable.on("toolbar(treeTable)", function (obj) {
            var layEvent = obj.event;
            if (layEvent === 'btn-expand') {
                treeTable.expandAll('treeTable', true); // 展开全部节点
            }
            if (layEvent === 'btn-fold') {
                treeTable.expandAll('treeTable', false); // 折叠全部节点
            }
            if (layEvent === 'add') {
                layer.open({
                    title: '新增部门',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: false,
                    area: ['80%', '80%'],
                    content: 'addForm',
                    end: function () {
                        treeTable.reloadData('treeTable', {})
                    }
                });
            }
            if (layEvent === 'refresh') {
                $('button[type=submit]').click()
            }
        });

        form.on("submit(data-search-btn)", function (data) {
            treeTable.reloadData('treeTable', {
                where: data.field
            })
            return false;
        });

        treeTable.on('edit(treeTable)', function (obj) {
            var field = obj.field; // 得到字段
            var value = obj.value; // 得到修改后的值
            var data = obj.data; // 得到所在行所有键值
            // 值的校验
            if (field === 'sort') {
                wa.ajax('/organ/update', {
                    id: data.id,
                    sort: obj.value
                }, function (res) {
                    layer.msg('编辑成功', {icon: 1});
                }, {msg: null})
            }

            // 其他更新操作
            var update = {};
            update[field] = value;
            obj.update(update);
        });

        //监听工具条
        treeTable.on('tool(treeTable)', function (obj) {
            var data = obj.data;
            var layEvent = obj.event;
            if (layEvent === 'del') {
                wa.confirm('确定删除部门? 包含部门子集时将无法删除!', function (cIndex) {
                    wa.ajax('/organ/del', {id: data.id}, function (res) {
                        wa.alert(res.msg, function (index) {
                            layer.close(index);
                            let obj = treeTable.getNodeById('treeTable', data.id);
                            treeTable.removeNode('treeTable', obj.dataIndex);
                        })
                    }, {type: 'get'})
                })
            }
            if (layEvent === 'edit') {
                layer.open({
                    title: '修改部门',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: false,
                    area: ['80%', '80%'],
                    content: 'editForm?id=' + data.id,
                    end: function () {
                    }
                });
            }

            if (layEvent === 'add') {
                layer.open({
                    title: '新增部门',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: false,
                    area: ['80%', '80%'],
                    content: 'addForm?id=' + data.id,
                    end: function () {
                    }
                });
            }
            if (layEvent === 'more') {
                // 更多 - 下拉菜单
                dropdown.render({
                    elem: this, // 触发事件的 DOM 对象
                    show: true, // 外部事件触发即显示
                    data: [
                        {
                            title: '详情',
                            id: 'detail'
                        },
                        <#if hasPerm('organ:del')>
                        {
                            title: '删除',
                            id: 'del'
                        },
                        </#if>
                    ],
                    click: function (menudata) {
                        if (menudata.id === 'detail') {
                            layer.open({
                                title: '部门详情',
                                type: 2,
                                shade: 0.2,
                                maxmin: true,
                                shadeClose: false,
                                area: ['80%', '90%'],
                                content: 'infoForm?id=' + data.id,
                                end: function () {
                                }
                            });
                        } else if (menudata.id === 'del') {
                            wa.confirm('确定删除部门? 包含部门子集时将无法删除!', function (cIndex) {
                                wa.ajax('/organ/del', {id: data.id}, function (res) {
                                    wa.alert(res.msg, function (index) {
                                        layer.close(index);
                                        let obj = treeTable.getNodeById('treeTable', data.id);
                                        treeTable.removeNode('treeTable', obj.dataIndex);
                                    })
                                }, {type: 'get'})
                            })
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