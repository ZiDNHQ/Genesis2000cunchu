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
        <iframe src="${request.contextPath}/schedule/cronExpr" width="100%" height="900px" style="border:0px;"></iframe>
    </div>
</div>
<#include "../javascript.ftlh">
</body>
</html>