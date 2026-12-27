# laymini-admin 项目说明

## 项目概述

laymini-admin 是一个基于 layuimini 的简单后台管理系统，采用前后端不分离架构。该项目使用 Spring Boot + MyBatis-Plus + Sa-Token + FreeMarker 技术栈，提供了完整的 RBAC 权限管理功能。

### 核心技术栈

**后端技术:**
- Spring Boot 3.5.5
- MyBatis-Plus 3.5.14
- Sa-Token 1.44.0（权限认证）
- FreeMarker（模板引擎）
- MySQL 8.0
- Quartz（任务调度）
- Caffeine（缓存）
- Hutool 5.8.40（工具类）
- 天爱滑块验证码 (tianai-captcha-springboot-starter 1.5.1)

**前端技术:**
- jQuery
- LayUI
- LayuiMini（后台管理UI框架）

## 项目特点

1. **安全性**: URL 白名单机制，只有在菜单表中维护过的 URL 才允许访问
2. **零 SQL**: 使用 MyBatis-Plus 条件构造器，避免手动编写 SQL
3. **缓存优化**: 全单表操作配合缓存机制提升性能
4. **代码简洁**: 二次开发友好，适合学习使用
5. **自动化部署**: 提供完整的打包和部署方案

## 项目结构

```
src/main/java/com/wlf/admin/
├── AdminApplication.java          # 主启动类
├── common/                        # 公共模块
│   ├── config/                    # 配置类
│   ├── filter/                    # 过滤器
│   ├── freemarker/               # FreeMarker 配置
│   ├── model/                     # 数据模型
│   ├── quartz/                    # 定时任务配置
│   ├── run/                       # 启动相关
│   ├── util/                      # 工具类
│   └── xss/                       # XSS 防护
├── system/                        # 系统管理模块
│   ├── controller/                # 控制器
│   ├── domain/                    # 实体类
│   ├── mapper/                    # 数据访问层
│   ├── model/                     # 模型
│   ├── repository/                # 仓库层
│   └── service/                   # 业务层
└── module/                        # 业务模块
    └── pay/                       # 支付模块
        ├── controller/            # 控制器
        ├── demo/                  # 示例代码
        ├── domain/                # 实体类
        ├── mapper/                # 数据访问层
        ├── service/               # 业务层
        └── task/                  # 定时任务

src/main/resources/
├── config/                        # 配置文件
│   ├── application.yml            # 主配置文件
│   ├── application-dev.yml        # 开发环境配置
│   ├── application-prod.yml       # 生产环境配置
│   └── application-test.yml       # 测试环境配置
├── db/                            # 数据库脚本
│   └── init.sql                   # 初始化脚本
├── mapper/                        # MyBatis 映射文件
├── static/                        # 静态资源
├── templates/                     # FreeMarker 模板
└── captcha-images/                # 验证码图片
```

## 构建和运行

### 环境要求

- Java 25
- Maven 3.6+
- MySQL 8.0+

### 本地开发

1. 创建数据库 `layuimini_admin`
2. 修改 `application-dev.yml` 中的数据库连接配置（默认 root/root）
3. 运行主类 `AdminApplication.java`
4. 访问 `http://localhost:8001/layuiadmin`

**默认账号密码**: 首次启动会自动创建表结构和初始数据

**注意**: 
- 项目设置时区为 Asia/Shanghai，确保数据库连接时区一致
- 日志文件默认输出到 `./logs/admin.log`
- 默认跳过测试（`<skipTests>true</skipTests>`）

### Maven 命令

```bash
# 编译打包
mvn clean package

# 跳过测试打包
mvn clean package -DskipTests

# 运行项目
mvn spring-boot:run
```

### 打包部署

项目提供了完整的打包方案：

1. 执行 `mvn clean package` 打包
2. 打包后文件位于 `target/` 目录:
   - `laymini-admin-0.0.1.jar` - 主程序包
   - `lib/` - 依赖包
   - `resources/` - 资源文件
   - `run.sh` - Linux 启动脚本
   - `start.bat` - Windows 启动脚本

#### Linux 部署

```bash
# 启动
sh run.sh start

# 停止
sh run.sh stop

# 重启
sh run.sh restart

# 状态
sh run.sh status

# 查看日志
sh run.sh log
```

**注意**: 
- Linux 脚本默认使用 Java 17，可根据实际环境修改 `JAVA_HOME` 变量
- 生产环境配置通过 `OPTION_CONFIG` 变量设置数据库连接等参数

#### Windows 部署

双击 `start.bat` 或在命令行执行 `java -jar laymini-admin-0.0.1.jar --spring.profiles.active=prod`

## 开发约定

### 数据库约定

- 表名使用下划线命名法
- 主键统一使用 `id`，类型为 `bigint`
- 逻辑删除字段使用 `deleted`
- 创建时间字段为 `create_time`
- 更新时间字段为 `update_time`

### 代码规范

- 使用 Lombok 简化代码
- 使用 MyBatis-Plus 条件构造器，避免手写 SQL
- 统一使用 `AjaxBean` 作为响应对象
- 使用 `@Slf4j` 进行日志记录

### 权限控制

- 基于 Sa-Token 的权限认证
- URL 级别的权限控制
- 支持角色和菜单的动态权限分配

## 常见问题

### 1. 首次启动报错

首次运行无数据库时，可能会报关于 `Sys_Map` 的异常，库表正常建立后再次运行就不会报错。

### 2. 数据库异常

如果操作过程中报表不存在等异常，可以删除 `ddl_history` 表重新启动项目，或手动执行 `src/main/resources/db/init.sql`。

### 3. FreeMarker 模板

- `freemarker_implicit.ftl` 提供 IDEA 代码提示
- `FreemarkerConfig` 配置了全局日期格式和数字格式化
- 使用 `${dateUtil.date(x)?datetime}` 处理日期
- 使用 `${x?string.@amt}` 格式化金额

### 4. 验证码配置

项目集成了天爱滑块验证码，支持多种验证方式：
- 滑块验证码
- 旋转验证码
- 文字点选验证码
- 支持二次验证功能

### 5. 时区问题

项目启动时设置时区为 Asia/Shanghai，确保数据库连接字符串包含 `serverTimezone=Asia/Shanghai` 参数以避免时区问题。

## 功能模块

1. **用户管理**: 用户增删改查、密码重置
2. **角色管理**: 角色权限分配、用户角色绑定
3. **菜单管理**: 动态菜单配置、权限控制
4. **机构管理**: 组织架构管理
5. **任务管理**: Quartz 定时任务管理
6. **字典管理**: 系统字典维护
7. **订单管理**: 示例业务模块

## 扩展开发

### 添加新模块

1. 在 `src/main/java/com/wlf/admin/module/` 下创建新模块目录
2. 按照现有模块结构创建 controller、service、mapper、domain 等
3. 在 `src/main/resources/mapper/` 下添加对应的 MyBatis 映射文件
4. 在 `src/main/resources/templates/` 下添加前端页面
5. 在菜单管理中配置新模块的访问权限

### 自定义权限

继承 `StpInterfaceImpl` 类，实现 `getPermissionList` 和 `getRoleList` 方法，自定义权限和角色获取逻辑。

## Sa-Token 配置说明

项目使用 Sa-Token 1.44.0 进行权限认证，主要配置如下：

```yaml
sa-token:
  # token 名称（同时也是 cookie 名称）
  token-name: satoken
  # token 有效期（单位：秒） 默认30天，-1 代表永久有效
  timeout: 2592000
  # token 最低活跃频率（单位：秒），如果 token 超过此时间没有访问系统就会被冻结，默认-1 代表不限制，永不冻结
  active-timeout: -1
  # 是否允许同一账号多地同时登录 （为 true 时允许一起登录, 为 false 时新登录挤掉旧登录）
  is-concurrent: true
  # 在多人登录同一账号时，是否共用一个 token （为 true 时所有登录共用一个 token, 为 false 时每次登录新建一个 token）
  is-share: true
  # token 风格（默认可取值：uuid、simple-uuid、random-32、random-64、random-128、tik）
  token-style: uuid
  # 是否输出操作日志
  is-log: true
```

## 项目打包说明

项目使用 Maven Assembly Plugin 进行打包，打包后结构：

```
target/
├── laymini-admin-0.0.1.jar        # 主程序包
├── lib/                           # 依赖包
├── resources/                     # 资源文件
│   ├── config/                    # 配置文件
│   ├── static/                    # 静态资源
│   ├── templates/                 # FreeMarker 模板
│   └── captcha-images/            # 验证码图片
├── run.sh                         # Linux 启动脚本
├── start.bat                      # Windows 启动脚本
└── laymini-admin-0.0.1-bin.zip   # 完整打包文件
```