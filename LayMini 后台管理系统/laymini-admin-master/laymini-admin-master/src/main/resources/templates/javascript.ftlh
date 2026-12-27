
<script>
    var wa = {};
    // ===========================  当前环境配置  =======================================
    (function () {
        // Ajax全局前缀
        wa.cfg = {
            api_url: '${request.contextPath}',	// 所有ajax请求接口父地址
        }; // 最终环境 , 上线前请选择正确的环境
    })();
</script>
<script src="${request.contextPath}/static/lib/jquery-3.4.1/jquery-3.4.1.min.js"></script>
<script src="${request.contextPath}/static/lib/layui/layui.js" charset="utf-8"></script>
<script src="${request.contextPath}/static/lib/global.js"></script>
<script>
    layui.config({
        base:  "${request.contextPath}/static/lib/js/lay-module/",
        version: true
    }).extend({
        miniAdmin: "layuimini/miniAdmin", // layuimini后台扩展
        miniMenu: "layuimini/miniMenu", // layuimini菜单扩展
        miniTab: "layuimini/miniTab", // layuimini tab扩展
        miniTheme: "layuimini/miniTheme", // layuimini 主题扩展
        step: 'step-lay/step', // 分步表单扩展
        tableSelect: 'tableSelect/tableSelect', // table选择扩展
        iconPickerFa: 'iconPicker/iconPickerFa', // fa图标选择扩展
        echarts: 'echarts/echarts', // echarts图表扩展
        echartsTheme: 'echarts/echartsTheme', // echarts图表主题扩展
        wangEditor: 'wangEditor/wangEditor', // wangEditor富文本扩展
        layarea: 'layarea/layarea', //  省市县区三级联动下拉选择器
    });
</script>
