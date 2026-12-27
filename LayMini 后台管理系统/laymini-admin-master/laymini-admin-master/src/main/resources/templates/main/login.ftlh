<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>后台管理登录</title>
    <#include "../css.ftlh">
    <!--[if lt IE 9]>
    <script src="https://cdn.staticfile.org/html5shiv/r29/html5.min.js"></script>
    <script src="https://cdn.staticfile.org/respond.js/1.4.2/respond.min.js"></script>
    <![endif]-->
    <style>
        html, body {
            width: 100%;
            height: 100%;
            overflow: hidden
        }

        body {
            background: #1E9FFF;
        }

        body:after {
            content: '';
            background-repeat: no-repeat;
            background-size: cover;
            -webkit-filter: blur(3px);
            -moz-filter: blur(3px);
            -o-filter: blur(3px);
            -ms-filter: blur(3px);
            filter: blur(3px);
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            z-index: -1;
        }

        .layui-container {
            width: 100%;
            height: 100%;
            overflow: hidden
        }

        .admin-login-background {
            width: 360px;
            height: 300px;
            position: absolute;
            left: 50%;
            top: 40%;
            margin-left: -180px;
            margin-top: -100px;
        }

        .logo-title {
            text-align: center;
            letter-spacing: 2px;
            padding: 14px 0;
        }

        .logo-title h1 {
            color: #1E9FFF;
            font-size: 25px;
            font-weight: bold;
        }

        .login-form {
            background-color: #fff;
            border: 1px solid #fff;
            border-radius: 3px;
            padding: 14px 20px;
            box-shadow: 0 0 8px #eeeeee;
        }

        .login-form .layui-form-item {
            position: relative;
        }

        .login-form .layui-form-item label {
            position: absolute;
            left: 1px;
            top: 1px;
            width: 38px;
            line-height: 36px;
            text-align: center;
            color: #d2d2d2;
        }

        .login-form .layui-form-item input {
            padding-left: 36px;
        }

        ul li {
            list-style: none;
        }

        * {
            margin: 0;
            padding: 0;
        }

        .top {
            overflow: auto;
        }

        .top li:hover {
            cursor: pointer;
        }

        .top li {
            float: left;
            height: 40px;
            width: 120px;
            margin-right: 5px;
            line-height: 40px;
            text-align: center;
            background-color: #409eff;
            color: #fff;
            font-size: 15px;
            box-sizing: border-box;
            border: 1px solid #409eff;
        }

        .captcha-iframe {
            width: 300px;
            height: 320px;
            border: none;
        }

        .after {
            color: #88949d;
        }
    </style>
</head>
<body>
<div class="layui-container">
    <div class="admin-login-background">
        <#--  <ul class="top">
              <li onclick="openCaptcha('RANDOM')">随机</li>
              <li onclick="openCaptcha('SLIDER')">滑块验证码</li>
              <li onclick="openCaptcha('ROTATE')">旋转验证码</li>
              <li onclick="openCaptcha('CONCAT')">滑动还原验证码</li>
              <li onclick="openCaptcha('WORD_IMAGE_CLICK')">点选验证码</li>
          </ul>-->
        <div id="captcha-box" style="position: fixed;z-index: 9"></div>
        <div class="layui-form login-form">
            <form class="layui-form" action="">
                <div class="layui-form-item logo-title">
                    <h1>${sysConfig.sysName}登录</h1>
                </div>
                <div class="layui-form-item">
                    <label class="layui-icon layui-icon-username" for="username"></label>
                    <input type="text" name="username" lay-verify="required|account" placeholder="用户名或者邮箱"
                           autocomplete="off" class="layui-input" value="001">
                </div>
                <div class="layui-form-item">
                    <label class="layui-icon layui-icon-password" for="password"></label>
                    <input type="password" name="password" lay-verify="required|password" placeholder="密码"
                           autocomplete="off" class="layui-input" value="000000">
                </div>
                <div class="layui-form-item">
                    <input type="checkbox" name="rememberMe" value="true" lay-skin="primary" title="记住密码">
                </div>
                <div class="layui-form-item">
                    <button class="layui-btn layui-btn layui-btn-normal layui-btn-fluid" lay-submit=""
                            lay-filter="login">登 入
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>
<#include "../javascript.ftlh">
<script src="${ctxPath}/static/lib/jq-module/jquery.particleground.min.js" charset="utf-8"></script>
<script src="${ctxPath}/static/lib/tac/load.min.js" charset="utf-8"></script>
<script>
    const openFlag = ${sysConfig.openCaptcha?c};
    const config = {
        // 生成接口
        requestCaptchaDataUrl: "captcha?type=RANDOM",
        // 验证接口
        validCaptchaUrl: "captchaCheck",
        // 验证码绑定的div块
        bindEl: "#captcha-box",
        // 验证成功回调函数
        validSuccess: (res, c, tac) => {
            // 销毁验证码服务
            tac.destroyWindow();
            loginPost(res.data.id);
        }
    }
    const style = {
        // 配置样式， logoURL地址
        logoUrl: "static/images/code-logo.png"
    }

    function openCaptcha(type) {
        config.requestCaptchaDataUrl = "gen?type=" + type

    }

    layui.use(function () {
        var form = layui.form,
            layer = layui.layer
        // 登录过期的时候，跳出ifram框架
        if (top.location !== self.location) top.location = self.location;

        // 粒子线条背景
        $(document).ready(function () {
            $('.layui-container').particleground({
                dotColor: '#7ec7fd',
                lineColor: '#7ec7fd'
            });
        });
        $('body').keypress(function (e) {
            if (e.keyCode === 13) {
                $('button[lay-filter=login]').click()
            }
        })

        // 进行登录操作
        form.on('submit(login)', function (formData) {
            data = formData.field;
            if (data.username === '') {
                layer.msg('用户名不能为空');
                return false;
            }
            if (data.password === '') {
                layer.msg('密码不能为空');
                return false;
            }
            // 创建 TAC 启动验证码服务
            if (openFlag) {
                window.initTAC('${ctxPath}/static/lib/tac', config, style)
                    .then((tac) => {
                        tac.init(); // 调用init则显示验证码
                    })
                    .catch((e) => {
                        console.log('初始化tac失败', e);
                    });
            } else {
                loginPost("");
            }

            return false;
        });
    });

    /*发起登录请求*/
    function loginPost(captchaId) {
        layer.load(2)
        $.ajax({
            url: 'login',
            type: 'post',
            data: {
                uname: $('input[name=username]').val(),
                passwd: $('input[name=password]').val(),
                remember: $('input[name=rememberMe]').val(),
                captchaId: captchaId
            },
            success: function (res) {
                layer.closeAll('loading');
                if (res.code === 200) {
                    return layer.msg(res.msg, {anim: 0, icon: 1, time: 1500}, (index) => {
                        location.href = wa.cfg.api_url + "/"
                    })
                }
                if (res.code === 402) {
                    layer.alert(res.msg, (index) => {
                        layer.close(index)
                        return location.reload()
                    })

                } else {
                    return layer.msg(res.msg, {anim: 6, icon: 2});
                }
            },
            compile: function () {
                layer.closeAll('loading');
            }
        })
    }
</script>
</body>
</html>