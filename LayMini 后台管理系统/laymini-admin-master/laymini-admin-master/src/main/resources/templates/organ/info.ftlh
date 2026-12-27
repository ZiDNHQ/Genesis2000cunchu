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
    <div class="layui-row layui-col-space5">
        <#assign weight="4">
        <div class="layui-col-xs${weight} layui-col-sm${weight} layui-col-md${weight} layui-col-lg${weight}">
            <blockquote class="layui-elem-quote">
                <div>
                    上级机构: ${parent.name}
                </div>
                <div>
                    机构名称: ${organ.name}
                </div>
                <div>
                    机构编号: ${organ.organNo}
                </div>
                <div>
                    状 态: ${organ.statusName}
                </div>
                <div>
                    排 序: ${organ.sort}
                </div>

            </blockquote>
        </div>
        <#assign weight="8">
        <div class="layui-col-xs${weight} layui-col-sm${weight} layui-col-md${weight} layui-col-lg${weight}">
            <div id="transfer"></div>
        </div>
    </div>
</div>

<#include "../javascript.ftlh">
<script>
    layui.use(function () {
        const transfer = layui.transfer;
        const listDto = ${listDto?no_esc};
        const organId = '${organ.id}';
        // 渲染
        transfer.render({
            id: 'transfer',
            elem: '#transfer',
            data: listDto.all,
            value: listDto.organUser,
            title: ['非此机构下用户', '此机构下用户'],
            showSearch: true,
            onchange: function (obj, index) {
                console.log(obj)
                console.log(index)
                console.log(organId)
                console.log(transfer.getData('transfer'))
            },
            dblclick: function (obj) {
                return false;
            }
        });
    });
</script>
</body>
</html>