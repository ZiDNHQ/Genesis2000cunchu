var Type = {
    All: {
        name: "All", keyword: "*", set: function (e, a) {
            var n = a === this.keyword;
            if (n) {
                setChecked(e, this.name)
            }
            return n
        }, get: function (e) {
            return this.keyword
        }
    }, Cyclic: {
        name: "Cyclic", keyword: "-", set: function (e, a) {
            var n = a.split(this.keyword);
            var t = n.length === 2;
            if (t) {
                setChecked(e, this.name);
                var r = e + this.name + "_1";
                var i = e + this.name + "_2";
                $("#" + r).val(n[0]);
                $("#" + i).val(n[1])
            }
            return t
        }, get: function (e) {
            var a = e + this.name + "_1";
            var n = e + this.name + "_2";
            var t = $("#" + a).val();
            var r = $("#" + n).val();
            return t && r && t + this.keyword + r
        }
    }, Interval: {
        name: "Interval", keyword: "/", set: function (e, a) {
            var n = a.split(this.keyword);
            var t = n.length === 2;
            if (t) {
                setChecked(e, this.name);
                var r = e + this.name + "_1";
                var i = e + this.name + "_2";
                $("#" + r).val(n[0]);
                $("#" + i).val(n[1])
            }
            return t
        }, get: function (e) {
            var a = e + this.name + "_1";
            var n = e + this.name + "_2";
            var t = $("#" + a).val();
            var r = $("#" + n).val();
            return t && r && t + this.keyword + r
        }
    }, NotAssigned: {
        name: "NotAssigned", keyword: "?", set: function (e, a) {
            var n = a === this.keyword;
            if (n) {
                setChecked(e, this.name)
            }
            return n
        }, get: function (e) {
            return this.keyword
        }
    }, LastDayOfMonth: {
        name: "LastDayOfMonth", keyword: "L", set: function (e, a) {
            var n = a === this.keyword;
            if (n) {
                setChecked(e, this.name)
            }
            return n
        }, get: function (e) {
            return this.keyword
        }
    }, RecentDays: {
        name: "RecentDays", keyword: "W", set: function (e, a) {
            var n = a[a.length - 1] === this.keyword;
            if (n) {
                setChecked(e, this.name);
                $("#" + e + this.name + "_1").val(a.substring(0, a.length - 1))
            }
            return n
        }, get: function (e) {
            var a = e + this.name + "_1";
            var n = $("#" + a).val();
            return n && n + this.keyword
        }
    }, LastDayOfMonthRecentDays: {
        name: "LastDayOfMonthRecentDays", keyword: "LW", set: function (e, a) {
            var n = a === this.keyword;
            if (n) {
                setChecked(e, this.name)
            }
            return n
        }, get: function (e) {
            return this.keyword
        }
    }, WeeksOfWeek: {
        name: "WeeksOfWeek", keyword: "#", set: function (e, a) {
            var n = a.split(this.keyword);
            var t = n.length === 2;
            if (t) {
                setChecked(e, this.name);
                var r = e + this.name + "_1";
                var i = e + this.name + "_2";
                $("#" + r).val(n[0]);
                $("#" + i).val(n[1])
            }
            return t
        }, get: function (e) {
            var a = e + this.name + "_1";
            var n = e + this.name + "_2";
            var t = $("#" + a).val();
            var r = $("#" + n).val();
            return t && r && t + this.keyword + r
        }
    }, LastWeekOfMonth: {
        name: "LastWeekOfMonth", keyword: "L", set: function (e, a) {
            var n = a.length;
            var t = n > 1 && a[n - 1] === this.keyword;
            if (t) {
                setChecked(e, this.name);
                $("#" + e + this.name + "_1").val(a.substring(0, n - 1))
            }
            return t
        }, get: function (e) {
            var a = e + this.name + "_1";
            var n = $("#" + a).val();
            return n && n + this.keyword
        }
    }, Assigned: {
        name: "Assigned", keyword: ",", set: function (e, n) {
            var a = n || undefined;
            if (n) {
                n = n.indexOf(",") === -1 ? n : n.split(",");
                setChecked(e, this.name);
                var t = e + this.name + "_1";
                var r = $("#" + t + " .cbx");
                r.each(function (e, a) {
                    if (a.value == n) {
                        a.checked = true
                    } else {
                        a.checked = false
                    }
                })
            }
            return a
        }, get: function (e) {
            var a = e + this.name + "_1";
            var n = $("#" + a + " .cbx:checked");
            var t = new Array;
            n.each(function () {
                t.push($(this).val())
            });
            var r = t.join(",");
            return r || undefined
        }
    }
};
var TimeObject = [{radioName: "secondType", min: 0, max: 59}, {
    radioName: "minuteType",
    min: 0,
    max: 59
}, {radioName: "hourType", min: 0, max: 23}, {radioName: "dayType", min: 1, max: 31}, {
    radioName: "monthType",
    min: 1,
    max: 12
}, {radioName: "weekType", min: 1, max: 7}, {radioName: "yearType", min: 2015, max: 2100}];
var WEEK_DESCRIBE = [{RegExp: new RegExp("MON", "g"), WeekNum: 1}, {
    RegExp: new RegExp("THU", "g"),
    WeekNum: 2
}, {RegExp: new RegExp("WED", "g"), WeekNum: 3}, {
    RegExp: new RegExp("THU", "g"),
    WeekNum: 4
}, {RegExp: new RegExp("FRI", "g"), WeekNum: 5}, {
    RegExp: new RegExp("SAT", "g"),
    WeekNum: 6
}, {RegExp: new RegExp("SUN", "g"), WeekNum: 7}];
var getChecked = function (e) {
    return $("input[name='" + e + "']:checked").val()
};
var setChecked = function (e, a) {
    $("input[name='" + e + "'][value='" + a + "']").prop("checked", true)
};
$(function () {
    var e = true;
    var n = $("#result");

    function r() {
        if (!n.val()) {
            n.focus();
            showErrorBox("请输入cron表达式！");
            return false
        } else {
            $("#runTime").empty();
            $.ajax({
                type: "POST",
                dataType: "json",
                data: {crontab: n.val()},
                url: "cronExpr",
                async: false,
                success: function (e) {
                    if (e.dateList) {
                        for (var a = 0; a < e.dateList.length; a++) {
                            var n = "<tr><td>" + e.dateList[a] + "</td></tr>";
                            $("#runTime").append(n)
                        }
                    }
                }
            })
        }
    }

    var o = function () {
        var t = "";
        TimeObject.forEach(function (e) {
            var a = e.radioName;
            var n = Type[getChecked(a)].get(a);
            $("input[name=v_" + a + "]").val(n);
            n = n || "?";
            t += n + " "
        });
        if (t) {
            if (n.val() != t.trim()) {
                n.val(t.trim());
                if (e == false) {
                    r()
                }
            }
        }
    };
    var t = function () {
        var a = n.val().trim().replace(/，/g, ",").replace(/\s+/g, " ").toLocaleUpperCase();
        WEEK_DESCRIBE.forEach(function (e) {
            a = a.replace(e.RegExp, e.WeekNum)
        });
        n.val(a);
        var e = a.split(" ");
        if (e.length === 6) {
            e.push("?")
        }
        e.forEach(function (e, a) {
            var n = TimeObject[a];
            var t = n.radioName;
            for (var r in Type) {
                var i = Type[r].set(t, e);
                if (i) {
                    break
                }
            }
        })
    };
    TimeObject.forEach(function (e) {
        var a = e.radioName;
        var n = e.min;
        var t = e.max;
        var r = a + Type.Assigned.name + "_1";
        var i = $("#" + r);
        if (i) {
            for (; n <= t; n++) {
                var s = "<div class='block'><input type='checkbox' class='cbx' name='" + r + "' value='" + n + "'/>" + n + "</div>";
                i.append(s)
            }
            var v = $(".cbx");
            v.change(function () {
                o()
            })
        }
    });
    var a = $(".tab-content");
    a.find("input[type=radio]").change(function () {
        o()
    });
    a.find("input[type=number]").keyup(function () {
        o()
    });
    n.change(function () {
        var e = n.val().split(" ");
        for (var a = 0; a < e.length; a++) {
            switch (a) {
                case 0:
                    $("input[name=v_secondType]").val(e[a]);
                    break;
                case 1:
                    $("input[name=v_minuteType]").val(e[a]);
                    break;
                case 2:
                    $("input[name=v_hourType]").val(e[a]);
                    break;
                case 3:
                    $("input[name=v_dayType]").val(e[a]);
                    break;
                case 4:
                    $("input[name=v_monthType]").val(e[a]);
                    break;
                case 5:
                    $("input[name=v_weekType]").val(e[a]);
                    break;
                case 6:
                    $("input[name=v_yearType]").val(e[a]);
                    break
            }
        }
        t();
        r()
    });
    $("#analysis").click(function () {
        t()
    });
    o();
    n.val("* * * * * ? *");
    $("input[name=v_secondType]").val("*");
    $("input[name=v_minuteType]").val("*");
    $("input[name=v_hourType]").val("*");
    $("input[name=v_dayType]").val("*");
    $("input[name=v_monthType]").val("*");
    $("input[name=v_weekType]").val("?");
    $("input[name=v_yearType]").val("*");
    t();
    e = false
});