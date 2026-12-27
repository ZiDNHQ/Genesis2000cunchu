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
            <div class=" layui-col-xs4 layui-col-sm4 layui-col-md4 layui-col-lg4">
                <div class="layui-btn-container" style="text-align: center">
                    <#if hasPerm('role:saveRoleMenu')>
                        <button id="role-menu-save" class="layui-btn layui-btn-normal data-add-btn">
                            角色菜单保存
                        </button>
                    </#if>
                </div>
                <div id="menu-tree" style="height: calc(100vh - 80px); overflow: auto;"></div>
            </div>
            <div class="layui-col-xs8 layui-col-sm8 layui-col-md8 layui-col-lg8">
                <fieldset class="table-search-fieldset">
                    <legend>搜索信息</legend>
                    <div style="margin: 10px 10px 10px 10px">
                        <form class="layui-form layui-form-pane" action="">
                            <div class="layui-form-item">
                                <div class="layui-inline">
                                    <label class="layui-form-label">角色名</label>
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
                        <#if hasPerm('role:addForm')>
                            <button class="layui-btn layui-btn-normal layui-btn-sm data-add-btn" lay-event="add"> 新增
                            </button></#if>
                    </div>
                </script>

                <table class="layui-hide" id="dataTable" lay-filter="dataTable"></table>
                <script type="text/html" id="tool">
                    {{# if (d.id !== '1') { }}
                    <#if hasPerm('role:editForm')>
                        <a class="layui-btn layui-btn-normal layui-btn-xs data-count-edit"
                           lay-event="edit">修改</a>
                    </#if>
                    <#if hasPerm('role:del')>
                        <a class="layui-btn layui-btn-xs layui-btn-danger data-count-delete"
                           lay-event="delete">删除</a>
                    </#if>
                    {{# } }}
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
        //渲染
        tree.render({
            id: 'menu-tree',
            elem: '#menu-tree',  //绑定元素
            showCheckbox: true,
            data: ${menuTree?no_esc}
        });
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
                {type: "radio", width: 50},
                {field: 'name', width: 160, title: '角色名'},
                {field: 'homePath', width: 160, title: '首页路径', edit: 'text'},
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
                    title: '排序 <i class="layui-icon layui-icon-edit layui-font-14" style="margin-left: 5px;"></i>',
                    fieldTitle: '排序',
                    width: 90,
                    edit: 'text'
                },
                {title: '操作', minWidth: 150, toolbar: '#tool', align: "center"}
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

        // 角色菜单保存
        $('#role-menu-save').click(function () {
            let checkStatus = table.checkStatus('dataTable')
                , data = checkStatus.data;
            if (data.length === 0) {
                return wa.error('请先勾选角色');
            }
            var checkData = tree.getChecked('menu-tree');
            let arrMenu = []
            treeToArr(checkData, arrMenu);
            wa.confirm('确认编辑角色--' + data[0].name + '--对应菜单信息?', () => {
                wa.ajax('/role/saveRoleMenu', {
                    roleId: data[0].id,
                    menuIds: JSON.stringify(arrMenu.map(i => i.id))
                }, (res) => {
                    wa.alert2(res.msg, function (index) {
                        layer.close(index)
                    })
                }, {})
            })
        })

        function treeToArr(tree, arr) {
            for (let i = 0; i < tree.length; i++) {
                let t = tree[i]
                arr.push(t)
                if (t.children) {
                    treeToArr(t.children, arr)
                }
            }
        }

        /**
         * toolbar监听事件
         */
        table.on('toolbar(dataTable)', function (obj) {
            if (obj.event === 'add') {  // 监听添加操作
                layer.open({
                    title: '新增角色',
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
        table.on('edit(dataTable)', function (obj) {
            var field = obj.field; // 得到字段
            var value = obj.value; // 得到修改后的值
            var data = obj.data; // 得到所在行所有键值
            // 值的校验
            if (field === 'sort') {
                wa.ajax('/role/update', {
                    id: data.id,
                    sort: obj.value
                }, function (res) {
                    layer.msg('编辑成功', {icon: 1});
                    table.reloadData('dataTable', {})
                }, {msg: null})
            }
            if (field === 'homePath') {
                wa.ajax('/role/update', {
                    id: data.id,
                    homePath: obj.value
                }, function (res) {
                    layer.msg('编辑成功', {icon: 1});
                    // 其他更新操作
                    var update = {};
                    update[field] = value;
                    obj.update(update);
                }, {msg: null})
            }
        });

        //监听表格单选框选择
        table.on('radio(dataTable)', function (obj) {
            tree.reload('menu-tree')
            wa.ajax('/role/getMenuIdById', {id: obj.data.id}, (res) => {
                tree.setChecked('menu-tree', res.data)
            }, {type: 'get'})
        });

        table.on('tool(dataTable)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit') {

                layer.open({
                    title: '修改角色',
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
                    wa.ajax('/role/del', {id: data.id}, (res) => {
                        wa.alert(res.msg, () => {
                            table.reloadData('dataTable', {})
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