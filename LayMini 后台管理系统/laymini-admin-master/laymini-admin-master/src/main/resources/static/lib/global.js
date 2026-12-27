// ===========================  ajax的封装  =======================================
(function () {

    /** 对ajax的再封装, 这个ajax假设你的接口会返回以下格式的内容
     {
     "code": 200,
     "msg": "ok",
     "data": []
     }
     如果返回的不是这个格式, 你可能需要改动一下源码, 要么改动服务端适应此ajax, 要么改动这个ajax适应你的服务端
     * @param {String} url 请求地址
     * @param {Object} data 请求参数
     * @param {function} success200 当返回的code码==200时的回调函数
     * @param cfg
     *     type: null|'post'|'get'
     * }} cfg，可配置项有：
     {
     msg: '',		// 默认的提示文字 填null为不提示
     type: 'get',	// 设定请求类型 默认post
     baseUrl: '',	// ajax请求拼接的父路径 默认取 wa.cfg.api_url
     sleep: 0,		// ajax模拟的延时毫秒数, 默认0
     success500: fn,	// code码等于500时的回调函数 (一般代表服务器错误)
     success403: fn,	// code码等于403时的回调函数 (一般代表无权限)
     success401: fn,	// code码等于401时的回调函数 (一般代表未登录)
     errorFn: fn,	// ajax发生错误时的回调函数 (一般是ajax请求本身发生了错误)
     complete: fn,	// ajax无论成功还是失败都会执行的回调函数
     }
     */
    wa.ajax = function (url, data, success200, cfg) {

        // 如果是简写模式(省略了data参数)
        if (typeof data === 'function') {
            cfg = success200;
            success200 = data;
            data = {};
        }

        // 默认配置
        var defaultCfg = {
            msg: '努力加载中...',	// 提示语
            baseUrl: (url.indexOf('http') === 0 ? '' : wa.cfg.api_url),// 父url，拼接在url前面
            sleep: 150,	// 休眠n毫秒处理回调函数
            type: 'post',	// 默认请求类型
            // 未携带状态码的的响应
            success: function (res) {
                return layer.alert('原始数据：' + res);
            },
            success200: success200,			// code=200, 代表成功
            success500: function (res) {		// code=500, 代表失败
                return layer.alert('请求失败：' + res.msg, {icon: 2});
            },
            success403: function (res) {		// code=403, 代表权限不足
                return layer.alert("权限不足," + res.msg, {icon: 4});
            },
            success401: function (res) {		// code=401, 代表未登录
                return layer.confirm("您当前暂未登录，是否立即登录？", {icon: 3}, function () {
                    layer.closeAll();
                    return wa.openLogin(wa.cfg.api_url + '/login');
                });
            },
            errorFn: function (xhr, type, errorThrown) {		// ajax发生异常时的默认处理函数
                if (xhr.status === 0) {
                    return layer.alert('无法连接到服务器，请检查网络', {icon: 5});
                }
                if (xhr.status === 404) {
                    return layer.alert('连接404...', {icon: 5})
                }
                return layer.alert("服务器响应异常：" + JSON.stringify(xhr), {icon: 5});
            },
            complete: function (xhr, ts) {	// 成功失败都会执行

            },
            contentType: 'form'
        }

        // 将调用者的配置和默认配置合并
        cfg = wa.extendJson(cfg, defaultCfg);

        // 打印请求地址和参数, 以便调试
        console.log("请求地址：" + cfg.baseUrl + url);
        console.log("请求参数：" + JSON.stringify(data));

        // 开始显示loading图标
        if (cfg.msg != null) {
            cfg.loadIndex = layer.msg(cfg.msg, {icon: 16, shade: 0.3, time: 1000 * 20})
        }
        if (cfg.contentType === 'json') {
            cfg.contentType = 'application/json; charset=UTF-8'
        } else {
            cfg.contentType = 'application/x-www-form-urlencoded; charset=UTF-8'
        }
        // 开始请求ajax
        return $.ajax({
            url: cfg.baseUrl + url,
            type: cfg.type,
            data: data,
            dataType: 'json', // 返回数据类型为JSON
            contentType: cfg.contentType,
            xhrFields: {
                withCredentials: true // 携带跨域cookie
            },
            crossDomain: true,
            beforeSend: function (xhr) {
                xhr.setRequestHeader('X-Requested-With', 'XMLHttpRequest');
            },
            success: function (res) {
                console.log('返回数据：', res);
                setTimeout(function () {
                    layer.close(cfg.loadIndex);
                    // 如果相应的处理函数存在
                    if (cfg['success' + res.code] !== undefined) {
                        return cfg['success' + res.code](res);
                    } else {
                        return cfg['success'](res)
                    }
                }, cfg.sleep);
            },
            error: function (xhr, type, errorThrown) {
                setTimeout(function () {
                    layer.close(cfg.loadIndex)
                    return cfg.errorFn(xhr, type, errorThrown);
                }, cfg.sleep);
            },
            complete: cfg.complete
        });

    };
})();


// ===========================  封装弹窗相关函数   =======================================
(function () {

    var me = wa;
    if (window.layer) {
        layer.ready(function () {
        });
    }


    // tips提示文字
    me.msg = function (msg, cfg) {
        msg = msg || '操作成功';
        layer.msg(msg, cfg);
    };

    // 操作成功的提示
    me.ok = function (msg) {
        msg = msg || '操作成功';
        layer.msg(msg, {anim: 0, icon: 1});
    }
    me.ok2 = function (msg) {
        msg = msg || '操作成功';
        layer.msg(msg, {anim: 0, icon: 6});
    }
    me.okFn = function (msg, fun) {
        msg = msg || '操作成功';
        layer.msg(msg, {anim: 0, icon: 1}, fun);
    }
    me.ok2Fn = function (msg, fun) {
        msg = msg || '操作成功';
        layer.msg(msg, {anim: 0, icon: 6}, fun);
    }

    // 操作失败的提示
    me.error = function (msg) {
        msg = msg || '操作失败';
        layer.msg(msg, {anim: 6, icon: 2});
    }
    me.error2 = function (msg) {
        msg = msg || '操作失败';
        layer.msg(msg, {anim: 6, icon: 5});
    }

    // alert弹窗 [text=提示文字, okFn=点击确定之后的回调函数]
    me.alert = function (text, okFn) {
        // 开始弹窗
        layer.alert(text, function (index) {
            layer.close(index);
            if (okFn) {
                okFn();
            }
        });
    };
    // alert弹窗(3秒自动关闭) [text=提示文字, okFn=点击确定之后的回调函数]
    me.alert2 = function (text, okFn) {
        layer.alert(text, {
            time: 3 * 1000,
            icon: 1,
            success: function (layero, index) {
                var timeNum = this.time / 1000, setText = function (start) {
                    layer.title('<span>提示 </span><span class="layui-font-red">' + (start ? timeNum : --timeNum) + '</span> 秒后自动关闭', index);
                };
                setText(!0);
                this.timer = setInterval(setText, 1000);
                if (timeNum <= 0) clearInterval(this.timer);
            },
            end: function () {
                okFn()
                clearInterval(this.timer);
            }
        }, function (index) {
            layer.close(index);
        });
    };
    // 询问框 [text=提示文字, okFn=点击确定之后的回调函数]
    me.confirm = function (text, okFn) {
        layer.confirm(text, {}, function (index) {
            layer.close(index);
            if (okFn) {
                okFn();
            }
        }.bind(this));
    };

    // 输入框 [title=提示文字, okFn=点击确定后的回调函数, formType=输入框类型(0=文本,1=密码,2=多行文本域) 可省略, value=默认值 可省略 ]
    me.prompt = function (title, okFn, formType, value) {
        layer.prompt({
            title: title,
            formType: formType,
            value: value
        }, function (pass, index) {
            layer.close(index);
            if (okFn) {
                okFn(pass);
            }
        });
    }

    // 打开loading
    me.loading = function (msg) {
        layer.closeAll();	// 开始前先把所有弹窗关了
        return layer.msg(msg, {icon: 16, shade: 0.3, time: 1000 * 20})
    };

    // 隐藏loading
    me.hideLoading = function () {
        layer.closeAll();
    };

    // ============== 一些常用弹窗 =====================

    // 大窗显示一个图片
    // 参数: src=地址、w=宽度(默认80%)、h=高度(默认80%)
    me.showImage = function (src, w, h) {
        w = w || '80%';
        h = h || '80%';
        var content = '<div style="height: 100%; overflow: hidden !important;">' +
            '<img src="' + src + ' " style="width: 100%; height: 100%;"  alt=""/>' +
            '</div>';
        layer.open({
            type: 1,
            title: false,
            shadeClose: true,
            closeBtn: 0,
            area: [w, h], //宽高
            content: content
        });
    }

    // 预览一组图片
    // srcList=图片路径数组(可以是json样，也可以是逗号切割式), index=打开立即显示哪张(可填下标, 也可填写src路径)
    me.showImageList = function (srcList, index) {
        // 如果填的是个string
        srcList = srcList || [];
        if (typeof srcList === 'string') {
            try {
                srcList = JSON.parse(srcList);
            } catch (e) {
                try {
                    srcList = srcList.split(',');	// 尝试字符串切割
                } catch (e) {
                    srcList = [];
                }
            }
        }
        // 如果填的是路径
        index = index || 0;
        if (typeof index === 'string') {
            index = srcList.indexOf(index);
            index = (index === -1 ? 0 : index);
        }

        // 开始展示
        var arr_list = [];
        srcList.forEach(function (item) {
            arr_list.push({
                alt: '左右键切换',
                pid: 1,
                src: item,
                thumb: item
            })
        })
        layer.photos({
            photos: {
                title: '',
                id: new Date().getTime(),
                start: index,
                data: arr_list
            }
            , anim: 5 //0-6的选择，指定弹出图片动画类型，默认随机（请注意，3.0之前的版本用shift参数）
        });
    }

    // 显示一个iframe
    // 参数: 标题，地址，宽，高 , 点击遮罩是否关闭, 默认false
    me.showIframe = function (title, url, w, h, shadeClose) {
        // 参数修正
        w = w || '95%';
        h = h || '95%';
        shadeClose = (shadeClose === undefined ? false : shadeClose);
        // 弹出面板
        var index = layer.open({
            type: 2,
            title: title,	// 标题
            shadeClose: shadeClose,	// 是否点击遮罩关闭
            maxmin: true, // 显示最大化按钮
            shade: 0.8,		// 遮罩透明度
            scrollbar: false,	// 屏蔽掉外层的滚动条
            moveOut: true,		// 是否可拖动到外面
            area: [w, h],	// 大小
            content: url,	// 传值
            // 解决拉伸或者最大化的时候，iframe高度不能自适应的问题
            resizing: function (layero) {
                solveLayerBug(index);
            }
        });
        // 解决拉伸或者最大化的时候，iframe高度不能自适应的问题
        $('#layui-layer' + index + ' .layui-layer-max').click(function () {
            setTimeout(function () {
                solveLayerBug(index);
            }, 200)
        })
    }
    me.showView = me.showIframe;

    // 显示一个iframe, 底部按钮方式
    // 参数: 标题，地址，点击确定按钮执行的代码(在子窗口执行)，宽，高
    me.showIframe2 = function (title, url, evalStr, w, h) {
        // 参数修正
        w = w || '95%';
        h = h || '95%';
        // 弹出面板
        var index = layer.open({
            type: 2,
            title: title,	// 标题
            closeBtn: (title ? 1 : 0),	// 是否显示关闭按钮
            btn: ['确定', '取消'],
            shadeClose: false,	// 是否点击遮罩关闭
            maxmin: true, // 显示最大化按钮
            shade: 0.8,		// 遮罩透明度
            scrollbar: false,	// 屏蔽掉外层的滚动条
            moveOut: true,		// 是否可拖动到外面
            area: [w, h],	// 大小
            content: url,	// 传值
            // 解决拉伸或者最大化的时候，iframe高度不能自适应的问题
            resizing: function (layero) {

            },
            yes: function (index, layero) {
                var iframe = document.getElementById('layui-layer-iframe' + index);
                var iframeWindow = iframe.contentWindow;
                iframeWindow.eval(evalStr);
            }
        });
    }

    // 当前iframe关闭自身  (在iframe中调用)
    me.closeCurrIframe = function () {
        try {
            var index = parent.layer.getFrameIndex(window.name); //先得到当前iframe层的索引
            parent.layer.close(index); //再执行关闭
        } catch (e) {

        }
    }
    me.closeCurrView = me.closeCurrIframe;

})();


// ===========================  常用util函数封装   =======================================
(function () {

    // 超级对象
    var me = wa;

    // ===========================  常用util函数封装   =======================================
    if (true) {
        /**
         * 通过JS动态构建表单，携带token下载文件
         * @param url 下载地址
         * @param data 请求参数
         * @param {"POST","GET"}type 请求方式
         */
        me.downLoadFile = function (url, data, type) {
            let form = document.createElement('form');
            if (data instanceof Object) {
                for (let key in data) {
                    let input = document.createElement('input');
                    input.name = key;
                    input.value = data[key];
                    form.appendChild(input)
                }
            }
            form.target = "iframeName"
            form.style.display = 'none';
            form.method = type || "POST";//请求方式
            form.action = url; //下载文件地址
            document.body.appendChild(form);
            form.submit();
            document.body.removeChild(form);
        }
        // 从url中查询到指定参数值
        me.p = function (name, defaultValue) {
            var query = window.location.search.substring(1);
            var vars = query.split("&");
            for (var i = 0; i < vars.length; i++) {
                var pair = vars[i].split("=");
                if (pair[0] === name) {
                    return pair[1];
                }
            }
            return (defaultValue === undefined ? null : defaultValue);
        }
        me.q = function (name, defaultValue) {
            var query = window.location.search.substring(1);
            var vars = query.split("&");
            for (var i = 0; i < vars.length; i++) {
                var pair = vars[i].split("=");
                if (pair[0] === name) {
                    return pair[1];
                }
            }
            return (defaultValue === undefined ? null : defaultValue);
        }

        // 判断一个变量是否为null
        // 返回true或false，如果return_obj有值，则在true的情况下返回return_obj
        me.isNull = function (obj, return_obj) {
            var flag = [null, undefined, '', 'null', 'undefined'].indexOf(obj) !== -1;
            if (return_obj === undefined) {
                return flag;
            } else {
                if (flag) {
                    return return_obj;
                } else {
                    return obj;
                }
            }
        }

        // 将时间戳转化为指定时间
        // way：方式（1=年月日，2=年月日时分秒）默认1,  也可以指定格式：yyyy-MM-dd HH:mm:ss
        me.forDate = function (inputTime, way) {
            if (me.isNull(inputTime) == true) {
                return "";
            }
            var date = new Date(inputTime);
            var y = date.getFullYear();
            var m = date.getMonth() + 1;
            m = m < 10 ? ('0' + m) : m;
            var d = date.getDate();
            d = d < 10 ? ('0' + d) : d;
            var h = date.getHours();
            h = h < 10 ? ('0' + h) : h;
            var minute = date.getMinutes();
            var second = date.getSeconds();
            minute = minute < 10 ? ('0' + minute) : minute;
            second = second < 10 ? ('0' + second) : second;
            var ms = date.getMilliseconds();

            way = way || 1;
            // way == 1  年月日
            if (way === 1) {
                return y + '-' + m + '-' + d;
            }
            // way == 1  年月日时分秒
            if (way === 2) {
                return y + '-' + m + '-' + d + ' ' + h + ':' + minute + ':' + second;
            }
            // way == 具体格式   标准格式: yyyy-MM-dd HH:mm:ss
            if (typeof way == 'string') {
                return way.replace("yyyy", y).replace("MM", m).replace("dd", d).replace("HH", h).replace("mm", minute).replace("ss", second).replace("ms", ms);
            }
            return y + '-' + m + '-' + d;
        };
        // 时间日期
        me.forDatetime = function (inputTime) {
            return me.forDate(inputTime, 2);
        }

        // 将时间转化为 个性化 如：3小时前,
        // d1 之于 d2 ，d2不填则默认取当前时间
        me.forDate2 = function (d, d2) {

            var hou = "前";

            if (d == null || d == '') {
                return '';
            }
            if (d2 == null || d2 == '') {
                d2 = new Date();
            }
            d2 = new Date(d2).getTime();

            var timestamp = new Date(d).getTime() - 1000;
            var mistiming = Math.round((d2 - timestamp) / 1000);
            if (mistiming < 0) {
                mistiming = 0 - mistiming;
                hou = '后'
            }
            var arrr = ['年', '月', '周', '天', '小时', '分钟', '秒'];
            var arrn = [31536000, 2592000, 604800, 86400, 3600, 60, 1];
            for (var i = 0; i < arrn.length; i++) {
                var inm = Math.floor(mistiming / arrn[i]);
                if (inm != 0) {
                    return inm + arrr[i] + hou;
                }
            }
        }

        // 综合以上两种方式，进行格式化
        // 小于24小时的走forDate2，否则forDat
        me.forDate3 = function (d, way) {
            if (d == null || d == '') {
                return '';
            }
            var cha = new Date().getTime() - new Date(d).getTime();
            cha = (cha > 0 ? cha : 0 - cha);
            if (cha < (86400 * 1000)) {
                return me.forDate2(d);
            }
            return me.forDate(d, way);
        }

        // 返回时间差, 此格式数组：[x, x, x, 天, 时, 分, 秒]
        me.getSJC = function (small_time, big_time) {
            var date1 = new Date(small_time); //开始时间
            var date2 = new Date(big_time); //结束时间
            var date3 = date2.getTime() - date1.getTime(); //时间差秒
            //计算出相差天数
            var days = Math.floor(date3 / (24 * 3600 * 1000));

            //计算出小时数
            var leave1 = date3 % (24 * 3600 * 1000); //计算天数后剩余的毫秒数
            var hours = Math.floor(leave1 / (3600 * 1000));

            //计算相差分钟数
            var leave2 = leave1 % (3600 * 1000); //计算小时数后剩余的毫秒数
            var minutes = Math.floor(leave2 / (60 * 1000));

            //计算相差秒数
            var leave3 = leave2 % (60 * 1000); //计算分钟数后剩余的毫秒数
            var seconds = Math.round(leave3 / 1000);

            // 返回数组
            return [0, 0, 0, days, hours, minutes, seconds];
        }

        // 将日期，加上指定天数
        me.dateAdd = function (d, n) {
            var s = new Date(d).getTime();
            s += 86400000 * n;
            return new Date(s);
        }

        // 转化json，出错返回默认值
        me.JSONParse = function (obj, default_obj) {
            try {
                return JSON.parse(obj) || default_obj;
            } catch (e) {
                return default_obj || {};
            }
        }

        // 截取指定长度字符，默认50
        me.maxLength = function (str, length) {
            length = length || 50;
            if (!str) {
                return "";
            }
            return (str.length > length) ? str.substr(0, length) + ' ...' : str;
        },

            // 过滤掉标签
            me.text = function (str) {
                if (!str) {
                    return "";
                }
                return str.replace(/<[^>]+>/g, "");
            }

        // 为指定集合的每一项元素添加上is_update属性
        me.listAU = function (list) {
            list.forEach(function (ts) {
                ts.is_update = false;
            })
            return list;
        }

        // 获得一段文字中所有图片的路径
        me.getSrcList = function (str) {
            try {
                var imgReg = /<img.*?(?:>|\/>)/gi;	//匹配图片（g表示匹配所有结果i表示区分大小写）
                var srcReg = /src=[\'\"]?([^\'\"]*)[\'\"]?/i;	//匹配src属性
                var arr = str.match(imgReg);	// 图片数组
                var srcList = [];
                for (var i = 0; i < arr.length; i++) {
                    var src = arr[i].match(srcReg);
                    srcList.push(src[1]);
                }
                return srcList;
            } catch (e) {
                return [];
            }
        }

        // 无精度损失的乘法
        me.accMul = function (arg1, arg2) {
            var m = 0,
                s1 = arg1.toString(),
                s2 = arg2.toString(),
                t;

            t = s1.split(".");
            // 判断有没有小数位，避免出错
            if (t[1]) {
                m += t[1].length
            }

            t = s2.split(".");
            if (t[1]) {
                m += t[1].length
            }

            return Number(s1.replace(".", "")) * Number(s2.replace(".", "")) / Math.pow(10, m)
        }

        // 正则验证是否为手机号
        me.isPhone = function (str) {
            str = str + '';
            if ((/^1[34578]\d{9}$/.test(str))) {
                return true;
            }
            return false;
        }
        // 产生随机字符串
        me.randomString = function (len) {
            len = len || 32;
            var $chars = 'ABCDEFGHJKMNPQRSTWXYZabcdefhijkmnprstwxyz2345678';
            /****默认去掉了容易混淆的字符oOLl,9gq,Vv,Uu,I1****/
            var maxPos = $chars.length;
            var str = '';
            for (i = 0; i < len; i++) {
                str += $chars.charAt(Math.floor(Math.random() * maxPos));
            }
            return str;
        }

        // 刷新页面
        me.f5 = function () {
            location.reload();
        }
        // 刷新当前Tab

        // 动态加载js
        me.loadJS = function (src, onload) {
            var script = document.createElement("script");
            script.setAttribute("type", "text/javascript");
            script.src = src;
            script.onload = onload;
            document.body.appendChild(script);
        }

        // 产生随机数字
        me.randomNum = function (min, max) {
            return parseInt(Math.random() * (max - min + 1) + min, 10);
        }

        // 打开页面
        me.open = function (url) {
            window.open(url);
        }
        // 处理图片路径，如果不是全路径则补全，反之保持原样
        me.getImgPath = function (path) {
            return path.indexOf('http') === -1 ? me.cfg.api_url + path : path
        }

        // == if 结束
    }

    // ===========================  数组操作   =======================================
    if (true) {

        // 从数组里获取数据,根据指定数据
        me.getArrayField = function (arr, prop) {
            var propArr = [];
            for (var i = 0; i < arr.length; i++) {
                propArr.push(arr[i][prop]);
            }
            return propArr;
        }

        // 从数组里获取数据,根据指定数据
        me.arrayGet = function (arr, prop, value) {
            for (var i = 0; i < arr.length; i++) {
                if (arr[i][prop] == value) {
                    return arr[i];
                }
            }
            return null;
        }

        // 从数组删除指定记录
        me.arrayDelete = function (arr, item) {
            if (item instanceof Array) {
                for (let i = 0; i < item.length; i++) {
                    let ite = item[i];
                    let index = arr.indexOf(ite);
                    if (index > -1) {
                        arr.splice(index, 1);
                    }
                }
            } else {
                var index = arr.indexOf(item);
                if (index > -1) {
                    arr.splice(index, 1);
                }
            }
        }

        // 从数组删除指定id的记录
        me.arrayDeleteById = function (arr, id) {
            var item = me.arrayGet(arr, 'id', id);
            me.arrayDelete(arr, item);
        }

        // 将数组B添加到数组A的开头
        me.unshiftArray = function (arrA, arrB) {
            if (arrB) {
                arrB.reverse().forEach(function (ts) {
                    arrA.unshift(ts);
                })
            }
            return arrA;
        }

        // 将数组B添加到数组A的末尾
        me.pushArray = function (arrA, arrB) {
            if (arrB) {
                arrB.forEach(function (ts) {
                    arrA.push(ts);
                })
            }
            return arrA;
        }

        // == if 结束
    }

    // ===========================  浏览器相关   =======================================
    if (true) {

        // set cookie 值
        me.setCookie = function setCookie(cname, cvalue, exdays) {
            exdays = exdays || 30;
            var d = new Date();
            d.setTime(d.getTime() + (exdays * 24 * 60 * 60 * 1000));
            var expires = "expires=" + d.toGMTString();
            document.cookie = cname + "=" + escape(cvalue) + "; " + expires + "; path=/";
        }

        // get cookie 值
        me.getCookie = function (objName) {
            var arrStr = document.cookie.split("; ");
            for (var i = 0; i < arrStr.length; i++) {
                var temp = arrStr[i].split("=");
                if (temp[0] == objName) {
                    return unescape(temp[1])
                }
                ;
            }
            return "";
        }

        // 复制指定文本
        me.copyText = function (str) {
            var oInput = document.createElement('input');
            oInput.value = str;
            document.body.appendChild(oInput);
            oInput.select(); // 选择对象
            document.execCommand("Copy"); // 执行浏览器复制命令
            oInput.className = 'oInput';
            oInput.style.display = 'none';
        }

        // jquery序列化表单增强版： 排除空值
        me.serializeNotNull = function (selected) {
            var serStr = $(selected).serialize();
            return serStr.split("&").filter(function (str) {
                return !str.endsWith("=")
            }).join("&");
        }

        // 将cookie序列化为k=v形式
        me.strCookie = function () {
            return document.cookie.replace(/; /g, "&");
        }

        // 回到顶部
        me.goTop = function () {
            function smoothscroll() {
                var currentScroll = document.documentElement.scrollTop || document.body.scrollTop;
                if (currentScroll > 0) {
                    window.requestAnimationFrame(smoothscroll);
                    window.scrollTo(0, currentScroll - (currentScroll / 5));
                }
            };
            smoothscroll();
        }


        // == if 结束
    }

    // =========================== javascript对象操作   =======================================
    if (true) {
        // 去除json对象中的空值
        me.removeNull = function (obj) {
            var newObj = {};
            if (obj != undefined && obj != null) {
                for (var key in obj) {
                    if (obj[key] === undefined || obj[key] === null || obj[key] === '') {
                        //
                    } else {
                        newObj[key] = obj[key];
                    }
                }
            }
            return newObj;
        }

        // JSON 浅拷贝, 返回拷贝后的obj
        me.copyJSON = function (obj) {
            if (obj === null || obj === undefined) {
                return obj;
            }
            var new_obj = {};
            for (var key in obj) {
                new_obj[key] = obj [key];
            }
            return new_obj;
        }

        // json合并, 将 defaulet配置项 转移到 user配置项里 并返回 user配置项
        me.extendJson = function (userOption, defaultOption) {
            if (!userOption) {
                return defaultOption;
            }

            for (var key in defaultOption) {
                if (userOption[key] === undefined) {
                    userOption[key] = defaultOption[key];
                } else if (userOption[key] == null) {

                } else if (typeof userOption[key] == "object") {
                    me.extendJson(userOption[key], defaultOption[key]); //深度匹配
                }
            }
            return userOption;
        }

        // == if 结束
    }

    // ===========================  本地集合存储   =======================================
    if (true) {

        // 获取指定key的list
        me.keyListGet = function (key) {
            try {
                var str = localStorage.getItem('LIST_' + key);
                if (str === undefined || str === '' || str === 'undefined' || typeof (JSON.parse(str)) == 'string') {
                    //alert('key' + str);
                    str = '[]';
                }
                return JSON.parse(str);
            } catch (e) {
                return [];
            }
        }

        me.keyListSet = function (key, list) {
            localStorage.setItem('LIST_' + key, JSON.stringify(list));
        }

        me.keyListHas = function (key, item) {
            var arr2 = me.keyListGet(key);
            return arr2.indexOf(item) !== -1;
        }

        me.keyListAdd = function (key, item) {
            var arr = me.keyListGet(key);
            arr.push(item);
            me.keyListSet(key, arr);
        }

        me.keyListRemove = function (key, item) {
            var arr = me.keyListGet(key);
            var index = arr.indexOf(item);
            if (index > -1) {
                arr.splice(index, 1);
            }
            me.keyListSet(key, arr);
        }

        // == if 结束

        // 往域对象中存值，解决跨页面传值的问题
        me.setItem = function (key, value) {
            sessionStorage.setItem(key, JSON.stringify(value));
        }
        // 域对象中取值
        me.getItem = function (key) {
            let value = sessionStorage.getItem(key);
            return JSON.parse(value);
        }
        // 域对象中删除值
        me.removeItem = function (key) {
            sessionStorage.removeItem(key)
        }
    }

    me.openLogin = function (login_url) {
        layer.open({
            type: 2,
            // title: '登录',
            title: false,
            closeBtn: false,
            shadeClose: true,
            shade: 0.8,
            // area: ['90%', '100%'],
            area: ['70%', '80%'],
            // area: ['450px', '360px'],
            resize: false,
            content: login_url || 'login.html'
        });
    }

    /**
     * layui自定义表单验证
     * @param form
     */
    me.verify = function (form) {
        form.verify({
            integer: function (value, item) {
                // 整数
                var reg = /^[\+|\-]?[0-9]*$/;
                if (!reg.test(value)) {
                    return me.getPrompt(item) + '必须是整数';
                }
            },
            positiveInteger: function (value, item) {
                // 正整数
                var reg = /^\+?[1-9][0-9]*$/;
                if (!reg.test(value)) {
                    return me.getPrompt(item) + '必须是正整数';
                }
            },
            length: function (value, item) {
                // 长度
                if (value.length > $(item).attr("length")) {
                    return me.getPrompt(item) + '不能超过' + $(item).attr("length") + '个字';
                }
            },
            ge: function (value, item) {
                // 小于等于最大值
                if (Number(value) > Number($(item).attr("ge"))) {
                    return me.getPrompt(item) + '不能大于' + $(item).attr("ge");
                }
            },
            decimal: function (value, item) {
                if (!value) {
                    return;
                }
                var reg = /^((([0-9]{1,3})([,][0-9]{3})*)|([0-9]+))?([\.]([0-9]+))?$/;
                if (!reg.test(value)) {
                    return "请输入有效数字";
                }
                var pointIndex = value.indexOf(".");
                var decimalDigits = $(item).attr('decimal-digits');
                var decimalInteger = $(item).attr('decimal-integer');
                var integerSize;
                if (pointIndex !== -1) {
                    // 有小数点
                    var pointSize = value.length - pointIndex - 1;
                    if (pointIndex !== -1 && pointSize > decimalDigits) {
                        return me.getPrompt(item) + '的小数位数不能超过' + decimalDigits + '位';
                    }
                    integerSize = value.length - pointSize - 1;
                } else {
                    integerSize = value.length;
                }
                if (integerSize > decimalInteger) {
                    return me.getPrompt(item) + '的整数位数不能超过' + decimalInteger + '位';
                }
            },
            lt: function (value, item) {
                // 大于最小值
                if (Number(value) <= Number($(item).attr("lt"))) {
                    return me.getPrompt(item) + '不能小于等于' + $(item).attr("lt");
                }
            },
            le: function (value, item) {
                // 大于等于最小值
                if (Number(value) < Number($(item).attr("le"))) {
                    return me.getPrompt(item) + '不能小于' + $(item).attr("le");
                }
            }
        });
    }

    /**
     * 获取提示信息
     * @param item 对象
     * @return string
     */
    me.getPrompt = function (item) {
        if ($(item).attr('title') != null && $(item).attr('title') !== '') {
            return $(item).attr('title');
        } else if ($(item).parent().prev().text() !== "") {
            return $(item).parent().prev().text();
        }
        // 其它
        return "";
    }
    // 获取机构选择器
    me.organSelect = function (el, data) {
        return xmSelect.render({
            el: el,
            model: {
                label: {
                    type: 'block',
                    block: {
                        //最大显示数量, 0:不限制
                        showCount: 1,
                        //是否显示删除图标
                        showIcon: true,
                    }
                }
            },
            toolbar: {
                show: true,
                showIcon: false,
                list: ['ALL', 'CLEAR', 'REVERSE']
            },
            autoRow: true,
            tree: {
                show: true,
                strict: true,
                expandedKeys: true,
            },
            filterable: true,
            clickClose: false,
            data: data,
            height: '400px',
        });
    }
    // laydate组件Shortcuts参数
    me.dateShortcuts = function () {
        return [
            {
                text: "最近三天",
                value: function () {
                    return me.getDateRange(new Date(), 3, true);
                }
            },
            {
                text: "最近7天",
                value: function () {
                    return me.getDateRange(new Date(), 7, true);
                }
            },
            {
                text: "最近30天",
                value: function () {
                    return me.getDateRange(new Date(), 30, true);
                }
            },
            {
                text: "最近90天",
                value: function () {
                    return me.getDateRange(new Date(), 30, true);
                }
            },
            {
                text: "最近1年",
                value: function () {
                    return me.getDateRange(new Date(), 365, true);
                }
            },
            {
                text: "最近2年",
                value: function () {
                    return me.getDateRange(new Date(), 365 * 2, true);
                }
            },
            {
                text: "最近3年",
                value: function () {
                    return me.getDateRange(new Date(), 365 * 3, true);
                }
            },
        ]
    }
    /**
     * 获取最近时间
     * @param dateNow ：时间基点
     * @param intervalDays ：间隔天数
     * @param bolPastTime  ：Boolean,判断在参数date之前，还是之后，就是前几天或者后几天
     * @returns {*[]}
     */
    me.getDateRange = function (dateNow, intervalDays, bolPastTime) {
        let oneDayTime = 24 * 60 * 60 * 1000;
        let list = [];
        let lastDay;
        if (bolPastTime) {
            lastDay = new Date(dateNow.getTime() - intervalDays * oneDayTime);
            list.push(lastDay);
            list.push(dateNow);
        } else {
            lastDay = new Date(dateNow.getTime() + intervalDays * oneDayTime);
            list.push(dateNow);
            list.push(lastDay);
        }
        return list;
    }
})();

