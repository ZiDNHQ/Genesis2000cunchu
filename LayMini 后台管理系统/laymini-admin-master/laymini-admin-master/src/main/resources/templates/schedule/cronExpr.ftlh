<!DOCTYPE html>
<html lang="zh">
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">

    <meta name="viewport" content="width=device-width,initial-scale=1,minimum-scale=1,user-scalable=yes">
    <!--<base href="/">-->
    <base href=".">
    <title>Cron表达式生成器</title>
    <meta name="keywords" content="cron,Quartz Cron,spring,java,表达式,生成器">
    <meta name="description" content="可以在线生成任务调度Quartz的Cron表达式">
    <!-- css -->
    <link id="bootstrapCss" rel="stylesheet" href="${request.contextPath}/static/lib/cronExpr/bootstrap.min.css">
    <link href="${request.contextPath}/static/lib/cronExpr/matools-main.css" rel="stylesheet" type="text/css">

    <!-- js -->
    <script type="text/javascript" src="${request.contextPath}/static/lib/cronExpr/common.js"></script>

    <style>
        input[type=number] {
            height: 25px;
            width: 70px;
        }

        .zhiding .block {
            width: 50px;
            margin-right: 10px;
            display: inline-block;
        }

        input.col {
            width: 95px;
            margin-right: 2px;
        }

        .cbx {
            margin: 4px 4px 0 0 !important
        }
    </style>
</head>
<body style="padding-top:5px" class="loading">
<div class="form-horizontal">
    <div class="row">
        <!-- Nav tabs -->
        <ul class="nav nav-tabs" role="tablist">
            <li role="presentation" class="active">
                <a href="#second" aria-controls="second" role="tab" data-toggle="tab">秒</a>
            </li>
            <li role="presentation">
                <a href="#minute" aria-controls="minute" role="tab" data-toggle="tab">分钟</a>
            </li>
            <li role="presentation">
                <a href="#hour" aria-controls="hour" role="tab" data-toggle="tab">小时</a>
            </li>
            <li role="presentation">
                <a href="#day" aria-controls="day" role="tab" data-toggle="tab">日</a>
            </li>
            <li role="presentation">
                <a href="#month" aria-controls="month" role="tab" data-toggle="tab">月</a>
            </li>
            <li role="presentation">
                <a href="#week" aria-controls="week" role="tab" data-toggle="tab">周</a>
            </li>
            <li role="presentation">
                <a href="#year" aria-controls="year" role="tab" data-toggle="tab">年</a>
            </li>
        </ul>

        <!-- Tab panes -->
        <div class="tab-content">

            <!--秒-->
            <div role="tabpanel" class="tab-pane active" id="second">
                <div class="radio">
                    <label>
                        <input type="radio" name="secondType" value="All" checked="checked">
                        每秒 允许的通配符[, - * /]
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="secondType" value="Cyclic">
                        周期从
                        <input type="number" maxlength="2" max="59" min="0" value="0" id="secondTypeCyclic_1">
                        -
                        <input type="number" maxlength="2" max="59" min="1" value="1" id="secondTypeCyclic_2">
                        秒
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="secondType" value="Interval">
                        从
                        <input type="number" maxlength="2" max="59" min="0" value="0" id="secondTypeInterval_1">
                        秒开始,每
                        <input type="number" maxlength="2" max="59" min="1" value="1" id="secondTypeInterval_2">
                        秒执行一次
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="secondType" value="Assigned">
                        指定
                    </label>
                </div>
                <div style="margin-left: 20px;">
                    <div id="secondTypeAssigned_1" class="zhiding">
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="0">0
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="1">1
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="2">2
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="3">3
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="4">4
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="5">5
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="6">6
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="7">7
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="8">8
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="9">9
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="10">10
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="11">11
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="12">12
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="13">13
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="14">14
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="15">15
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="16">16
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="17">17
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="18">18
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="19">19
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="20">20
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="21">21
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="22">22
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="23">23
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="24">24
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="25">25
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="26">26
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="27">27
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="28">28
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="29">29
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="30">30
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="31">31
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="32">32
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="33">33
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="34">34
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="35">35
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="36">36
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="37">37
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="38">38
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="39">39
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="40">40
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="41">41
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="42">42
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="43">43
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="44">44
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="45">45
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="46">46
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="47">47
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="48">48
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="49">49
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="50">50
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="51">51
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="52">52
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="53">53
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="54">54
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="55">55
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="56">56
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="57">57
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="58">58
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="secondTypeAssigned_1" value="59">59
                        </div>
                    </div>
                    <!-- <select id="secondTypeAssigned_1" class="zhiding" data-placeholder="选择指定的秒..."
                            style="width:350px;" multiple>
                    </select> -->
                </div>
            </div>

            <!--分钟-->
            <div role="tabpanel" class="tab-pane" id="minute">
                <div class="radio">
                    <label>
                        <input type="radio" name="minuteType" value="All" checked="checked">
                        每分钟 允许的通配符[, - * /]
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="minuteType" value="Cyclic">
                        周期从
                        <input type="number" maxlength="2" max="59" min="0" value="0" id="minuteTypeCyclic_1">
                        -
                        <input type="number" maxlength="2" max="59" min="1" value="1" id="minuteTypeCyclic_2">
                        分钟
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="minuteType" value="Interval">
                        从
                        <input type="number" maxlength="2" max="59" min="0" value="0" id="minuteTypeInterval_1">
                        分钟开始,每
                        <input type="number" maxlength="2" max="59" min="1" value="1" id="minuteTypeInterval_2">
                        分钟执行一次
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="minuteType" value="Assigned">
                        指定
                    </label>
                </div>
                <div style="margin-left: 20px;">

                    <div id="minuteTypeAssigned_1" class="zhiding">
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="0">0
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="1">1
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="2">2
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="3">3
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="4">4
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="5">5
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="6">6
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="7">7
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="8">8
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="9">9
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="10">10
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="11">11
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="12">12
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="13">13
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="14">14
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="15">15
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="16">16
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="17">17
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="18">18
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="19">19
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="20">20
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="21">21
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="22">22
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="23">23
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="24">24
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="25">25
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="26">26
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="27">27
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="28">28
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="29">29
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="30">30
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="31">31
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="32">32
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="33">33
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="34">34
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="35">35
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="36">36
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="37">37
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="38">38
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="39">39
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="40">40
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="41">41
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="42">42
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="43">43
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="44">44
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="45">45
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="46">46
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="47">47
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="48">48
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="49">49
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="50">50
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="51">51
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="52">52
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="53">53
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="54">54
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="55">55
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="56">56
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="57">57
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="58">58
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="minuteTypeAssigned_1" value="59">59
                        </div>
                    </div>
                    <!-- <select id="minuteTypeAssigned_1" class="zhiding" data-placeholder="选择指定的分钟..."
                            style="width:350px;" multiple>
                    </select> -->
                </div>
            </div>

            <!--小时-->
            <div role="tabpanel" class="tab-pane" id="hour">

                <div class="radio">
                    <label>
                        <input type="radio" name="hourType" value="All" checked="checked">
                        每小时 允许的通配符[, - * /]
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="hourType" value="Cyclic">
                        周期从
                        <input type="number" maxlength="2" max="23" min="0" value="0" id="hourTypeCyclic_1">
                        -
                        <input type="number" maxlength="2" max="23" min="1" value="1" id="hourTypeCyclic_2">
                        小时
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="hourType" value="Interval">
                        从
                        <input type="number" maxlength="2" max="23" min="0" value="0" id="hourTypeInterval_1">
                        时开始,每
                        <input type="number" maxlength="2" max="23" min="1" value="1" id="hourTypeInterval_2">
                        小时执行一次
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="hourType" value="Assigned">
                        指定
                    </label>
                </div>
                <div style="margin-left: 20px;">
                    <!-- <select id="hourTypeAssigned_1" class="zhiding" data-placeholder="选择指定的小时..."
                            style="width:350px;" multiple>
                    </select> -->

                    <div id="hourTypeAssigned_1" class="zhiding">
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="0">0
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="1">1
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="2">2
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="3">3
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="4">4
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="5">5
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="6">6
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="7">7
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="8">8
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="9">9
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="10">10
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="11">11
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="12">12
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="13">13
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="14">14
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="15">15
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="16">16
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="17">17
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="18">18
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="19">19
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="20">20
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="21">21
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="22">22
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="hourTypeAssigned_1" value="23">23
                        </div>
                    </div>
                </div>

            </div>


            <!--日-->
            <div role="tabpanel" class="tab-pane" id="day">

                <div class="radio">
                    <label>
                        <input type="radio" name="dayType" value="All" checked="checked">
                        每日 允许的通配符[, - * / L W]
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="dayType" value="Cyclic">
                        周期从
                        <input type="number" maxlength="2" max="31" min="1" value="1" id="dayTypeCyclic_1">
                        -
                        <input type="number" maxlength="2" max="31" min="2" value="2" id="dayTypeCyclic_2">
                        日
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="dayType" value="Interval">
                        从
                        <input type="number" maxlength="2" max="31" min="1" value="1" id="dayTypeInterval_1">
                        日开始,每
                        <input type="number" maxlength="2" max="31" min="1" value="1" id="dayTypeInterval_2">
                        日执行一次
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="dayType" value="Assigned">
                        指定
                    </label>
                </div>
                <div style="margin-left: 20px;">
                    <div id="dayTypeAssigned_1" class="zhiding">
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="1">1</div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="2">2</div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="3">3</div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="4">4</div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="5">5</div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="6">6</div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="7">7</div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="8">8</div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="9">9</div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="10">10
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="11">11
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="12">12
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="13">13
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="14">14
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="15">15
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="16">16
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="17">17
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="18">18
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="19">19
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="20">20
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="21">21
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="22">22
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="23">23
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="24">24
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="25">25
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="26">26
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="27">27
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="28">28
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="29">29
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="30">30
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="dayTypeAssigned_1" value="31">31
                        </div>
                    </div>
                    <!-- <select id="dayTypeAssigned_1" class="zhiding" data-placeholder="选择指定的日..."
                            style="width:350px;" multiple>
                    </select> -->
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="dayType" value="NotAssigned">
                        不指定
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="dayType" value="RecentDays">
                        每月
                        <input type="number" id="dayTypeRecentDays_1">
                        号最近的那个工作日
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="dayType" value="LastDayOfMonth">
                        本月最后一天
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="dayType" value="LastDayOfMonthRecentDays">
                        本月最后一个工作日
                    </label>
                </div>
            </div>


            <!--月-->
            <div role="tabpanel" class="tab-pane" id="month">
                <div class="radio">
                    <label>
                        <input type="radio" name="monthType" value="All" checked="checked">
                        每月 允许的通配符[, - * /]
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="monthType" value="Cyclic">
                        周期从
                        <input type="number" maxlength="2" max="12" min="1" value="1" id="monthTypeCyclic_1">
                        -
                        <input type="number" maxlength="2" max="12" min="1" value="2" id="monthTypeCyclic_2">
                        月
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="monthType" value="Interval">
                        从
                        <input type="number" maxlength="2" max="12" min="1" value="1" id="monthTypeInterval_1">
                        月开始,每
                        <input type="number" maxlength="2" max="12" min="1" value="1" id="monthTypeInterval_2">
                        月执行一次
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="monthType" value="Assigned">
                        指定
                    </label>
                </div>
                <div style="margin-left: 20px;">

                    <div id="monthTypeAssigned_1" class="zhiding">
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="1">1
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="2">2
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="3">3
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="4">4
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="5">5
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="6">6
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="7">7
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="8">8
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="9">9
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="10">10
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="11">11
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="monthTypeAssigned_1" value="12">12
                        </div>
                    </div>
                    <!-- <select id="monthTypeAssigned_1" class="zhiding" data-placeholder="选择指定的月..."
                            style="width:350px;" multiple>
                    </select> -->
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="monthType" value="NotAssigned">
                        不指定
                    </label>
                </div>
            </div>


            <!--周-->
            <div role="tabpanel" class="tab-pane" id="week">
                <div class="radio">
                    <label>
                        <input type="radio" name="weekType" value="All" checked="checked">
                        每周 允许的通配符[, - * / L #]
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="weekType" value="Cyclic">
                        周期从
                        <input type="number" maxlength="2" max="7" min="1" value="1" id="weekTypeCyclic_1">
                        -
                        <input type="number" maxlength="2" max="7" min="1" value="1" id="weekTypeCyclic_2">
                        周
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="weekType" value="WeeksOfWeek">
                        第
                        <input type="number" maxlength="2" max="7" min="1" value="1" id="weekTypeWeeksOfWeek_1">
                        周 的星期
                        <input type="number" maxlength="2" max="7" min="1" value="1" id="weekTypeWeeksOfWeek_2">

                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="weekType" value="Assigned">
                        指定
                    </label>
                </div>
                <div style="margin-left: 20px;">
                    <div id="weekTypeAssigned_1" class="zhiding">
                        <div class="block"><input type="checkbox" class="cbx" name="weekTypeAssigned_1" value="1">1
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="weekTypeAssigned_1" value="2">2
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="weekTypeAssigned_1" value="3">3
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="weekTypeAssigned_1" value="4">4
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="weekTypeAssigned_1" value="5">5
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="weekTypeAssigned_1" value="6">6
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="weekTypeAssigned_1" value="7">7
                        </div>
                    </div>
                    <!-- <select id="weekTypeAssigned_1" class="zhiding" data-placeholder="选择指定的周..."
                            style="width:350px;" multiple>
                    </select> -->
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="weekType" value="NotAssigned">
                        不指定
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="weekType" value="LastWeekOfMonth">
                        本月最后一个星期
                        <input type="number" id="weekTypeLastWeekOfMonth_1" value="1">

                    </label>
                </div>
            </div>


            <!--年-->
            <div role="tabpanel" class="tab-pane" id="year">

                <div class="radio">
                    <label>
                        <input type="radio" name="yearType" value="All" checked="checked">
                        每年 允许的通配符[, - * /]
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="yearType" value="NotAssigned">
                        不指定
                    </label>
                </div>
                <div class="radio">
                    <label>
                        <input type="radio" name="yearType" value="Cyclic">
                        周期从
                        <input type="number" id="yearTypeCyclic_1" value="2015">
                        -
                        <input type="number" id="yearTypeCyclic_2" value="2299">
                        年
                    </label>
                </div>

                <div class="radio">
                    <label>
                        <input type="radio" name="yearType" value="Assigned">
                        指定
                    </label>
                </div>
                <div style="margin-left: 20px;">
                    <div id="yearTypeAssigned_1" class="zhiding">
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2015">2015
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2016">2016
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2017">2017
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2018">2018
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2019">2019
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2020">2020
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2021">2021
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2022">2022
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2023">2023
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2024">2024
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2025">2025
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2026">2026
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2027">2027
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2028">2028
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2029">2029
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2030">2030
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2031">2031
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2032">2032
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2033">2033
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2034">2034
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2035">2035
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2036">2036
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2037">2037
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2038">2038
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2039">2039
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2040">2040
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2041">2041
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2042">2042
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2043">2043
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2044">2044
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2045">2045
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2046">2046
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2047">2047
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2048">2048
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2049">2049
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2050">2050
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2051">2051
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2052">2052
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2053">2053
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2054">2054
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2055">2055
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2056">2056
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2057">2057
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2058">2058
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2059">2059
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2060">2060
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2061">2061
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2062">2062
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2063">2063
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2064">2064
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2065">2065
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2066">2066
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2067">2067
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2068">2068
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2069">2069
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2070">2070
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2071">2071
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2072">2072
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2073">2073
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2074">2074
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2075">2075
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2076">2076
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2077">2077
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2078">2078
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2079">2079
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2080">2080
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2081">2081
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2082">2082
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2083">2083
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2084">2084
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2085">2085
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2086">2086
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2087">2087
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2088">2088
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2089">2089
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2090">2090
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2091">2091
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2092">2092
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2093">2093
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2094">2094
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2095">2095
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2096">2096
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2097">2097
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2098">2098
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2099">2099
                        </div>
                        <div class="block"><input type="checkbox" class="cbx" name="yearTypeAssigned_1" value="2100">2100
                        </div>
                    </div>
                </div>
            </div>

        </div>
    </div>
    <hr>
    <div class="panel panel-info">
        <div class="panel-heading">
            <h3 class="panel-title">结果</h3>
        </div>

        <div class="panel-body">
            <form class="form-inline">
                <div class="form-group">
                    <table class="table">
                        <tbody>
                        <tr>
                            <td>
                            </td>
                            <td align="center">
                                秒
                            </td>
                            <td align="center">
                                分钟
                            </td>
                            <td align="center">
                                小时
                            </td>
                            <td align="center">
                                日
                            </td>
                            <td align="center">
                                月
                                <br>
                            </td>
                            <td align="center">
                                星期
                            </td>
                            <td align="center">
                                年
                            </td>
                        </tr>
                        <tr>
                            <td>
                                表达式字段:
                            </td>
                            <td>
                                <input type="text" disabled="" name="v_secondType" class="col" value="*"
                                       readonly="readonly">
                            </td>
                            <td>
                                <input type="text" disabled="" name="v_minuteType" class="col" value="*"
                                       readonly="readonly">
                            </td>
                            <td>
                                <input type="text" disabled="" name="v_hourType" class="col" value="*"
                                       readonly="readonly">
                            </td>
                            <td>
                                <input type="text" disabled="" name="v_dayType" class="col" value="*"
                                       readonly="readonly">
                            </td>
                            <td>
                                <input type="text" disabled="" name="v_monthType" class="col" value="*"
                                       readonly="readonly">
                            </td>
                            <td>
                                <input type="text" disabled="" name="v_weekType" class="col" value="?"
                                       readonly="readonly">
                            </td>
                            <td>
                                <input type="text" disabled="" name="v_yearType" class="col" readonly="readonly">
                            </td>
                        </tr>
                        <tr>
                            <td>Cron 表达式:</td>
                            <td colspan="6">
                                <input type="text" name="cron" id="result" style="width:98%;">
                            </td>
                            <td>
                                <input type="button" class="btn btn-info btn-sm" value="反解析到UI" id="analysis">
                            </td>
                        </tr>
                        <tr>
                            <td colspan="8">最近10次运行时间:</td>
                        </tr>
                        <tr>
                            <td colspan="8" id="runTime">
                            </td>
                        </tr>
                        </tbody>
                    </table>
                </div>
            </form>
        </div>
    </div>

</div>
<script type="text/javascript" src="${request.contextPath}/static/lib/cronExpr/cron.js"></script>
</body>
</html>