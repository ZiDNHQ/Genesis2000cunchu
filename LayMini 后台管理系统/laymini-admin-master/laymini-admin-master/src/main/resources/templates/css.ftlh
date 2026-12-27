<#--权限校验函数别名，true有权限，false无权限-->
<#function cheakPerm prem>
    <#if hasPerm('${prem}')>
        <#return true>
    </#if>
    <#return false>
</#function>
<#--全局变量简写，编写代码有提示-->
<#assign ctxPath="${request.contextPath}">

<meta name="renderer" content="webkit">
<meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
<meta name="apple-mobile-web-app-status-bar-style" content="black">
<meta name="format-detection" content="telephone=no">

<link rel="stylesheet" href="${ctxPath}/static/lib/layui/css/layui.css" media="all">
<link rel="stylesheet" href="${request.contextPath}/static/css/public.css" media="all">
<link rel="stylesheet" href="${request.contextPath}/static/lib/font-awesome-4.7.0/css/font-awesome.min.css" media="all">

<#macro ditcTag opt val>
    <#list opt as item>
        <#if item.code == val>
            ${item.desc}
        </#if>
    </#list>
</#macro>