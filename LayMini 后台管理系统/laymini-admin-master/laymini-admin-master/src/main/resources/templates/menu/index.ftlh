<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <title>layui</title>
    <#include "../css.ftlh">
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
                            <label class="layui-form-label">菜单名称</label>
                            <div class="layui-input-inline">
                                <input type="text" name="name" autocomplete="off" class="layui-input">
                            </div>
                        </div>
                        <div class="layui-inline">
                            <button id="query" type="submit" class="layui-btn" lay-submit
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
            <table class="layui-hide" id="treeTable" lay-filter="treeTable"></table>
        </div>
    </div>
</div>
<script type="text/html" id="toolbar">
    <div class="layui-btn-group">
        <button class="layui-btn layui-btn-normal layui-btn-sm" lay-event="btn-expand">全部展开</button>
        <button class="layui-btn layui-btn-sm" lay-event="btn-fold">全部折叠</button>
    </div>
    <#if hasPerm('menu:addForm')>
        <button class="layui-btn layui-btn-sm layui-btn-normal" lay-event="add">新增</button>
    </#if>
</script>
<!-- 操作列 -->
<script type="text/html" id="tool">
    <#if hasPerm('menu:addForm')>
        {{# if(d.type != 'button'){}}
        <a class="layui-btn layui-btn-normal layui-btn-xs" lay-event="add-menu">新增</a>
        {{# }}}
    </#if>
    <#if hasPerm('menu:editForm')>
        <a class="layui-btn layui-btn-xs" lay-event="edit">修改</a></#if>
    <#if hasPerm('menu:del')>
        <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="del">删除</a></#if>
</script>
<#include "../javascript.ftlh">
<script>
    var treeTable;
    layui.use(function () {
        let form = layui.form;
        treeTable = layui.treeTable;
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
                {field: 'name', minWidth: 220, title: '菜单名称'},
                {
                    width: 60, align: 'center', title: '图标', templet: function (d) {
                        return '<icon class="' + d.menuIcon + '">'
                    }
                },
                {field: 'auth', minWidth: 140, title: '权限标识'},
                {field: 'url', minWidth: 140, title: '菜单url'},
                {
                    width: 70, align: 'center', title: '类别',
                    templet: function (d) {
                        if (d.type === 'menu') {
                            return '<button type="button" class="layui-btn layui-btn-normal layui-btn-xs">菜单</button>'
                        }
                        if (d.type === 'button') {
                            return '<button type="button" class="layui-btn layui-btn-xs">按钮</button>'
                        }
                        if (d.type === 'none') {
                            return '<button type="button" class="layui-btn layui-btn-xs layui-btn-disabled">隐藏</button>'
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
                {templet: '#tool', fixed: 'right', width: 210, align: 'center', title: '操作'}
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
                    title: '新增菜单',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: false,
                    area: ['80%', '80%'],
                    content: 'addForm',
                    end: function () {
                        // 添加根节点还是刷新一下数据吧
                        //   treeTable.reloadData('treeTable', {})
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
                wa.ajax('/menu/update', {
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
                wa.confirm('确定删除菜单? 包含菜单子集时将无法删除!', function (cIndex) {
                    wa.ajax('/menu/del', {id: data.id}, function (res) {
                        wa.ok2(res.msg)
                        let obj = treeTable.getNodeById('treeTable', data.id);
                        treeTable.removeNode('treeTable', obj.dataIndex);
                    }, {type: 'get'})
                })
            }
            if (layEvent === 'edit') {
                layer.open({
                    title: '修改菜单',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: false,
                    area: ['80%', '80%'],
                    content: 'editForm?id=' + data.id,
                    end: function () {
                        // treeTable.reloadData('treeTable', {})
                    }
                });
            }

            if (layEvent === 'add-menu') {
                layer.open({
                    title: '新增菜单',
                    type: 2,
                    shade: 0.2,
                    maxmin: true,
                    shadeClose: false,
                    area: ['80%', '80%'],
                    content: 'addForm?id=' + data.id,
                    end: function () {
                        //  treeTable.reloadData('treeTable', {})
                    }
                });
            }
        });
    });
</script>
</body>
</html>