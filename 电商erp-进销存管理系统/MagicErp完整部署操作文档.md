# MagicErp 完整部署操作文档（原生部署 · 双机分离）

> 适用版本：后端 `magic-erp-api-2.1`（7.2.2）、前端 `magic-erp-ui-2.1`（manager-admin）
> 技术栈：Java 1.8 + MySQL + Redis + RabbitMQ + Nginx + Vue（Node.js 20 构建）
> 部署形态：**三台 Linux 主机（101 RabbitMQ、103 MySQL/Redis、102 应用/Nginx），全部原生安装，不使用 Docker/容器**
> 编写日期：2026-12-22（替代此前容器版文档，已按实际环境更新：RabbitMQ 在 101）
>
> **开始前必读**
> 1. 源码直接使用项目文件夹 `magic-erp-master` 中的 `magic-erp-api-2.1` 与 `magic-erp-ui-2.1`：后端已做 **RabbitMQ 4.x TTL+DLX 延迟消息改造**，前端已做 **Node 20 兼容改造**（webpack md5、`.npmrc`、`ui-*` 的 package.json），**不要重新 clone 未改造的 gitee 源码**，否则 RabbitMQ 4.x 启动会报 `unknown exchange type 'x-delayed-message'`、前端 Node 20 构建会报 `ERR_OSSL_EVP_UNSUPPORTED`。
> 2. 所有命令按标注的机器执行：**192.168.7.101 = RabbitMQ 机**，**192.168.7.103 = MySQL/Redis 机**，**192.168.7.102 = 应用/Nginx 机**，不要混用。
> 3. 若对应机器上组件已在运行且已有数据（例如 103 已有 `erp-standard` 库），**跳过对应安装/初始化步骤，只做检查与账号密码核对**；严禁对已有数据的机器执行 `rm -rf /var/lib/mysql/*`。
> 4. 现有源码 `application-local.yml` 已配置好：MySQL/Redis 指向 `192.168.7.103`，RabbitMQ 指向 `192.168.7.101`（账号 `erp/123456`）。

---

## 0. 部署总览

### 0.1 机器与职责划分

| 机器 IP | 角色 | 部署内容 |
|---|---|---|
| **192.168.7.101** | 消息中间件机 | RabbitMQ 4.4.2（generic 包，`~/rabbitmq_server-4.4.2`，Erlang 27） |
| **192.168.7.103** | 数据库 / 缓存机 | MySQL、Redis |
| **192.168.7.102** | 应用 / 前端机 | JDK 1.8、Maven（打包用）、Node.js 20（打包用）、后端 jar、Nginx + 前端 dist |

> 本文按实际环境编写：MySQL、Redis 在 `192.168.7.103`；RabbitMQ 在 `192.168.7.101`；后端与 Nginx 在 `192.168.7.102`。
> 如果机器 IP 不同，全文搜索替换 `192.168.7.101/102/103` 即可（`application-local.yml`、`envs.js`、Nginx、防火墙来源 IP 都要对应修改）。

### 0.2 架构与端口

```
                       用户浏览器
                           │ HTTP :80
                           ▼
        ┌───────────────────────────────────┐
        │ 应用机 192.168.7.102               │
        │  ┌─────────┐   ┌───────────────┐  │
        │  │  Nginx  │──▶│ 静态站点 dist  │  │
        │  │  :80    │   └───────────────┘  │
        │  └────┬────┘                      │
        │       │ /admin/、/captchas 等      │
        │       ▼                           │
        │  ┌──────────────────┐             │
        │  │ 后端 Java :9999   │             │
        │  └───┬────┬────┬────┘             │
        └──────┼────┼────┼──────────────────┘
               │    │    │
     ┌─────────┘    │    └──────────┐
     ▼              ▼               ▼
┌─────────────────┐  ┌─────────────────────────┐
│ 101 RabbitMQ机  │  │ 103 数据库/缓存机        │
│ :5672 / :15672  │  │ MySQL :3306  Redis :6379│
└─────────────────┘  └─────────────────────────┘
```

| 机器 | 组件 | 版本 | 端口 | 备注 |
|---|---|---|---|---|
| 103 | OS | Rocky Linux 9 / RHEL 9（CentOS 系） | - | 示例 IP：`192.168.7.103` |
| 103 | MySQL | 8.0（dnf 自带；5.7 亦可） | 3306 | 库名 `erp-standard`，root 密码 `123456` |
| 103 | Redis | 6.x（dnf 自带） | 6379 | 密码 `123456` |
| 101 | RabbitMQ | 4.4.2 generic 包（Erlang 27） | 5672 / 15672 | 专用账号 `erp/123456`，**无延迟插件（TTL+DLX）** |
| 102 | JDK | 1.8（8u281+） | - | 运行/编译后端 |
| 102 | Maven | 3.6.3（3.9 以下，兼容 JDK8） | - | 仅打包后端 |
| 102 | Node.js | 20.x（实测 20.19.0） | - | 仅打包前端 |
| 102 | 后端应用 | magic-erp-api-2.1 / 7.2.2 | 9999 | 产物 `server-7.2.2.jar` |
| 102 | Nginx | 1.20+ | 80 | 站点根 `/usr/share/nginx/magic-erp-admin` |

### 0.3 占位符与路径约定

| 项 | 值 |
|---|---|
| 应用机（Nginx IP） | `192.168.7.102` |
| 数据库/缓存机 | `192.168.7.103` |
| RabbitMQ 机 | `192.168.7.101` |
| 部署根目录（应用机/数据库机通用） | `/opt/magic-erp` |
| 前端站点目录（102） | `/usr/share/nginx/magic-erp-admin` |
| 后端日志（102） | `/opt/magic-erp/server/logs/erp-server.out` |

应用机目录：

```
/opt/magic-erp/
├── magic-erp-api-2.1/          # 后端源码
├── magic-erp-ui-2.1/           # 前端源码（打包 manager-admin）
├── server/
│   ├── server-7.2.2.jar        # 后端可执行 jar
│   └── logs/                   # 后端日志
└── backup/                     # 数据库备份（可选）
/usr/share/nginx/magic-erp-admin/   # 前端 dist 部署目录
/etc/nginx/conf.d/magic-erp-admin.conf
```

数据库机目录：

```
/opt/magic-erp/
└── sql/
    └── database.sql            # 从应用机/本地拷过来的初始化脚本
```

### 0.4 防火墙 / 端口互通

内网测试环境可以直接关闭三台机器的防火墙（与原部署习惯一致）：

```bash
# 三台机器都执行（如已关闭可跳过）
systemctl stop firewalld && systemctl disable firewalld
```

如果保留 firewalld，按下面放行（**端口只对应用机 102 开放**）：

```bash
# 在 103 执行
firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="192.168.7.102/32" port port="3306" protocol="tcp" accept'
firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="192.168.7.102/32" port port="6379" protocol="tcp" accept'
firewall-cmd --reload

# 在 101 执行
firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="192.168.7.102/32" port port="5672" protocol="tcp" accept'
firewall-cmd --permanent --add-port=15672/tcp      # RabbitMQ 管理界面，按需开放/限制来源
firewall-cmd --reload

# 在 102 执行
firewall-cmd --permanent --add-port=80/tcp
firewall-cmd --reload
```

> **不要**把 3306、6379、5672 对公网或整个网段随意开放；Redis/RabbitMQ 账号密码务必修改默认值。

### 0.5 部署流程一览

1. 应用机 102 准备源码、JDK 1.8、Maven、Node 20
2. 数据库机 103 安装/检查 MySQL → 建库 `erp-standard` → 导入 `sql/database.sql`
3. 数据库机 103 安装/检查 Redis（设密码 `123456`）
4. RabbitMQ 机 101 启动 RabbitMQ 4.4.2 → 开管理插件 → 建账号 `erp/123456`
5. 应用机 102 核对后端 `application-local.yml`（MySQL/Redis→103，RabbitMQ→101）→ Maven 打包 → 启动
6. 应用机 102 Node 20 打包前端 → 写入 `dist/static/js/envs.js` → 拷到 Nginx 目录
7. 应用机 102 安装配置 Nginx
8. 验证

---

## 1. 应用机 102：基础环境准备

以下操作均在 **192.168.7.102** 执行。

### 1.1 上传源码

把 `magic-erp-master` 内的两个目录上传到 `/opt/magic-erp/`：

```bash
mkdir -p /opt/magic-erp
# 本地示例：
# scp -r magic-erp-api-2.1 magic-erp-ui-2.1 root@192.168.7.102:/opt/magic-erp/
cd /opt/magic-erp
ls    # 应看到 magic-erp-api-2.1  magic-erp-ui-2.1
```

> 注意不要出现嵌套目录（如 `magic-erp-api-2.1/magic-erp-api-2.1`）。若解压产生嵌套副本，以最外层为准，删除内层副本。

### 1.2 安装常用工具

```bash
dnf install -y vim wget curl tar unzip lsof net-tools git
```

### 1.3 安装 JDK 1.8

```bash
cd /opt
wget https://shoptnt-statics.oss-cn-beijing.aliyuncs.com/jdk-8u281-linux-x64.tar.gz
tar -xzvf jdk-8u281-linux-x64.tar.gz
mv jdk1.8.0_281 /opt/jdk8

cat >> /etc/profile <<'EOF'
export JAVA_HOME=/opt/jdk8
export JRE_HOME=$JAVA_HOME/jre
export CLASSPATH=.:$JAVA_HOME/lib/dt.jar:$JAVA_HOME/lib/tools.jar:$JRE_HOME/lib
export PATH=$JAVA_HOME/bin:$JRE_HOME/bin:$PATH
EOF
source /etc/profile
java -version     # 预期 java version "1.8.0_281"
```

若机器上已有 JDK 1.8（例如 `/root/java1.8-rocky9.8`），把 `JAVA_HOME` 改为实际路径即可，**必须保证 `java -version` 是 1.8**。

### 1.4 安装 Maven 并配置阿里云镜像

```bash
cd /opt
wget https://archive.apache.org/dist/maven/maven-3/3.6.3/binaries/apache-maven-3.6.3-bin.tar.gz
tar -xzvf apache-maven-3.6.3-bin.tar.gz

cat >> /etc/profile <<'EOF'
export MAVEN_HOME=/opt/apache-maven-3.6.3
export PATH=$MAVEN_HOME/bin:$PATH
EOF
source /etc/profile
mvn -v
```

编辑 `/opt/apache-maven-3.6.3/conf/settings.xml`，在 `<mirrors>` 内加入：

```xml
<mirror>
    <id>aliyunmaven</id>
    <mirrorOf>*</mirrorOf>
    <name>阿里云公共仓库</name>
    <url>https://maven.aliyun.com/repository/public</url>
</mirror>
```

### 1.5 安装 Node.js 20

```bash
cd /usr/local
wget https://npmmirror.com/mirrors/node/v20.19.0/node-v20.19.0-linux-x64.tar.xz
tar -xvf node-v20.19.0-linux-x64.tar.xz
mv node-v20.19.0-linux-x64 node

cat >> /etc/profile <<'EOF'
export NODE_HOME=/usr/local/node
export PATH=$NODE_HOME/bin:$PATH
EOF
source /etc/profile

node -v    # 预期 v20.19.0
npm -v     # 预期 10.x
```

---

## 2. 数据库机 103：安装 MySQL 并导入数据

以下操作均在 **192.168.7.103** 执行。

### 2.1 安装 MySQL 8.0（dnf 原生安装）

先检查 103 是否已有 MySQL：

```bash
mysql --version 2>/dev/null || echo "未安装 mysql"
systemctl is-active mysqld 2>/dev/null || true
mysql -uroot -p123456 -e 'SHOW DATABASES;' 2>/dev/null || true
```

> 如果 103 上已经装好 MySQL 5.7/8.x，**跳过 2.1**，直接从 2.2 开始（已有数据的机器**切勿**执行删除数据目录的操作）。
> 如果是 CentOS 7，可用 MySQL 5.7 官方源安装（`mysql57-community-release-el7` + `yum install mysql-community-server`），后续配置相同。

**仅全新机器、确认 `/var/lib/mysql` 没有业务数据时执行：**

```bash
dnf install -y mysql-server

# 先停掉可能自动启动的服务
systemctl stop mysqld 2>/dev/null || true

# 配置文件放在 conf.d 下并用 zz- 前缀保证最后加载
cat > /etc/my.cnf.d/zz-magic-erp.cnf <<'EOF'
[mysqld]
character-set-server=utf8mb4
collation-server=utf8mb4_unicode_ci
lower_case_table_names=1
default-time-zone='+08:00'
max_connections=500
bind-address=0.0.0.0
skip-name-resolve
sql_mode=STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION

[client]
default-character-set=utf8mb4
EOF

# 以新配置重新初始化数据目录（lower_case_table_names=1 必须在初始化阶段生效）
rm -rf /var/lib/mysql/*
mkdir -p /var/lib/mysql && chown -R mysql:mysql /var/lib/mysql
mysqld --initialize-insecure --user=mysql

# 启动并设为开机自启
systemctl enable --now mysqld
systemctl status mysqld --no-pager
```

> 上述配置要点：
> - `lower_case_table_names=1`：表名大小写不敏感，避免旧 SQL 表名大小写问题；必须在初始化前配置，初始化后再改启动会报错。
> - `character-set-server=utf8mb4`：避免中文乱码。
> - `bind-address=0.0.0.0`：允许应用机 102 远程连接（用防火墙限制来源）。
> - `skip-name-resolve`：避免反向解析主机名导致连接慢。

如果启动失败，查看错误日志：`tail -n 50 /var/log/mysqld.log`。

### 2.2 设置密码并允许应用机远程连接

`--initialize-insecure` 初始化后本地 root 为空密码，下面设置密码并创建远程 root（兼容后端默认配置 `root/123456`）：

```bash
mysql -uroot <<'SQL'
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '123456';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED WITH mysql_native_password BY '123456';
ALTER USER 'root'@'%' IDENTIFIED WITH mysql_native_password BY '123456';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
FLUSH PRIVILEGES;
SQL

# 验证本地登录
mysql -uroot -p123456 -e "SELECT VERSION(), @@lower_case_table_names;"
```

说明：
- 必须使用 `mysql_native_password`：后端使用的 `mysql-connector-java 5.1.x` 不支持 MySQL 8 默认的 `caching_sha256_password`，用默认插件会报认证失败。
- 生产环境安全性更好的做法是建专用账号并限制来源 IP（可选），例如：

```sql
CREATE USER 'erp'@'192.168.7.102' IDENTIFIED WITH mysql_native_password BY '你的强密码';
GRANT ALL PRIVILEGES ON `erp-standard`.* TO 'erp'@'192.168.7.102';
FLUSH PRIVILEGES;
```

若使用专用账号，第 5.1 节 `application-local.yml` 中 `username/password` 同步改为 `erp/你的强密码`。

### 2.3 创建数据库并导入初始数据

先把 SQL 脚本从应用机(102)拷贝到 103（在 **102** 执行）：

```bash
# 102 上执行
mkdir -p /opt/magic-erp    # 若 102 还没建
ssh root@192.168.7.103 "mkdir -p /opt/magic-erp/sql"
scp /opt/magic-erp/magic-erp-api-2.1/sql/database.sql root@192.168.7.103:/opt/magic-erp/sql/
# 若暂时没配免密，可先在本地电脑上传：scp database.sql root@192.168.7.103:/opt/magic-erp/sql/
```

回到 **103** 建库并导入：

```bash
mysql -uroot -p123456 -e 'CREATE DATABASE IF NOT EXISTS `erp-standard` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;'

mysql -uroot -p123456 --default-character-set=utf8mb4 erp-standard < /opt/magic-erp/sql/database.sql
```

验证（表数量约 84 张，管理员 `superadmin` 存在）：

```bash
mysql -uroot -p123456 -N -e 'SHOW TABLES FROM `erp-standard`;' | wc -l

mysql -uroot -p123456 -e "SELECT username, real_name FROM \`erp-standard\`.es_admin_user WHERE username='superadmin';"
```

> 库名带连字符 `-`，SQL 语句里必须用反引号包裹：`` `erp-standard` ``。
> `sql/xxl_job.sql` 属于 xxl-job 调度中心，和主业务库无关。默认配置 xxl-job-admin 指向 `127.0.0.1:8080`，不部署时只会在后端日志中周期性报连接失败，不影响登录和主业务；需要定时任务功能时再单独部署 xxl-job-admin 并导入该 SQL。

---

## 3. 数据库机 103：安装 Redis

以下操作在 **192.168.7.103** 执行。

```bash
# 先检查是否已安装/运行；已运行则核对密码即可，无需重装
redis-cli -h 127.0.0.1 -a 123456 ping 2>/dev/null || echo "Redis 未就绪或密码不是 123456"
systemctl is-active redis 2>/dev/null || true
```

仅在未安装时执行：

```bash
dnf install -y redis

# 找到配置文件（Rocky/RHEL 9 一般在 /etc/redis/redis.conf，老版本在 /etc/redis.conf）
CONF=$(ls /etc/redis/redis.conf /etc/redis.conf 2>/dev/null | head -1)
echo "配置文件: $CONF"
cp "$CONF" "${CONF}.bak"

# 允许跨机访问
sed -i 's/^bind .*/bind 0.0.0.0/' "$CONF"

# 设置密码 123456（已有 requirepass 行则替换，没有则追加）
if grep -qE '^requirepass ' "$CONF"; then
  sed -i 's/^requirepass .*/requirepass 123456/' "$CONF"
else
  echo 'requirepass 123456' >> "$CONF"
fi

systemctl enable --now redis
systemctl restart redis      # 修改配置后必须重启才生效（enable --now 对已运行服务不会重启）
systemctl status redis --no-pager
```

验证：

```bash
redis-cli -h 127.0.0.1 -a 123456 ping     # 预期 PONG（warning 可忽略）
ss -lntp | grep 6379                      # 应看到 0.0.0.0:6379 或 *:6379，而不仅是 127.0.0.1:6379
```

> 如果 103 已有 Redis 在运行且设置了密码，核对密码是否为 `123456`；不一致时改 `application-local.yml` 的 `redis.password`，不要强行改线上 Redis。
> `protected-mode` 保持默认 `yes` 即可，设置 `requirepass` 后允许远程带密码访问。

---

## 4. RabbitMQ 机 101：启动 RabbitMQ 4.4.2

以下操作在 **192.168.7.101** 执行。实际环境使用 **generic 压缩包**（`~/rabbitmq_server-4.4.2`，Erlang 27），不是 systemd 服务，所有 `rabbitmqctl/rabbitmq-plugins` 命令需在解压目录下加 `./sbin/` 前缀执行。

> 本版本后端使用 **普通 direct 交换机 + 队列 TTL + 死信交换机（DLX）** 实现延迟消息，**不需要**任何延迟消息插件，RabbitMQ 4.x 原生可用。

先检查 101 是否已有 RabbitMQ 在运行：

```bash
cd ~/rabbitmq_server-4.4.2
rpm -q erlang || rpm -ivh ~/erlang-27.3.4.21-1.el9.x86_64.rpm
hostname -f || echo "127.0.0.1 $(hostname)" >> /etc/hosts
ss -lntp | grep -E ':(5672|15672)\b'
./sbin/rabbitmqctl status | head -5
```

### 4.1 启动 broker 并开启管理插件

```bash
cd ~/rabbitmq_server-4.4.2

# 1. 开启 web 管理插件
./sbin/rabbitmq-plugins enable rabbitmq_management

# 2. 停掉旧进程（未运行可忽略）后后台启动
./sbin/rabbitmqctl stop 2>/dev/null || true
sleep 3
nohup ./sbin/rabbitmq-server > /tmp/rabbitmq.log 2>&1 &
sleep 8

# 3. 检查端口与日志
ss -lntp | grep -E ':(5672|15672)\b'
tail -n 30 /tmp/rabbitmq.log
```

### 4.2 创建专用账号 `erp/123456`

RabbitMQ 默认的 `guest` 账号**只允许本机（127.0.0.1）连接**；应用机 102 跨机连接必须使用新账号，否则会报 `ACCESS_REFUSED`。

```bash
cd ~/rabbitmq_server-4.4.2
./sbin/rabbitmqctl add_user erp 123456 || ./sbin/rabbitmqctl change_password erp 123456
./sbin/rabbitmqctl set_user_tags erp administrator
./sbin/rabbitmqctl set_permissions -p / erp ".*" ".*" ".*"
./sbin/rabbitmqctl list_users
```

> 若提示节点未启动，等待 10 秒后重试。密码可改为自己的强密码，但第 5.1 节后端配置必须同步。

### 4.3 验证

```bash
# 本机 API 验证（应返回一段 JSON）
curl -s -u erp:123456 http://127.0.0.1:15672/api/overview | head -c 200
echo
```

管理界面：`http://192.168.7.101:15672`，账号 `erp` / `123456`。

### 4.4 旧环境升级清理（全新部署跳过）

如果 101 的 RabbitMQ 以前跑过**改造前**的 MagicErp，存在旧类型（`x-delayed-message`）交换机残留，后端启动会报：

```
PRECONDITION_FAILED - inequivalent arg 'type' for exchange 'DELAYED_EXCHANGE_XDELAY' in vhost '/'
```

处理：停止后端 → 在 101 执行下面命令删除 → 重启后端（应用会自动按新参数重建）：

```bash
cd ~/rabbitmq_server-4.4.2
./sbin/rabbitmqctl delete_exchange DELAYED_EXCHANGE_XDELAY
./sbin/rabbitmqctl delete_queue DELAY_QUEUE_IMMEDIATE
./sbin/rabbitmqctl delete_queue DELAY_QUEUE_CHAIN
# 如仍冲突，可把其余队列一并删除由应用重建：
# ./sbin/rabbitmqctl delete_queue IMMEDIATE_QUEUE_XDELAY
# ./sbin/rabbitmqctl delete_queue CHAIN_QUEUE_XDELAY
```

后端启动成功后应自动声明以下对象：

| 名称 | 类型 | 说明 |
|---|---|---|
| `DELAYED_EXCHANGE_XDELAY` | direct | 延迟消息入口交换机 |
| `TIME_TRIGGER_EXCHANGE` | direct | 死信转发交换机 |
| `DELAY_QUEUE_IMMEDIATE` / `DELAY_QUEUE_CHAIN` | queue | 延迟队列，带 `x-dead-letter-exchange=TIME_TRIGGER_EXCHANGE` |
| `IMMEDIATE_QUEUE_XDELAY` / `CHAIN_QUEUE_XDELAY` | queue | 实际消费队列 |

---

## 5. 应用机 102：配置、打包、启动后端

以下操作在 **192.168.7.102** 执行。

### 5.1 核对后端配置（源码已改好）

源码 `magic-erp-api-2.1/server/src/main/resources/application-local.yml` **已按实际环境改好**：MySQL/Redis 指向 **192.168.7.103**，RabbitMQ 指向 **192.168.7.101**。上传到 102 后核对 `/opt/magic-erp/magic-erp-api-2.1/server/src/main/resources/application-local.yml` 内容如下即可：

```yaml
spring:
  shardingsphere:
    datasource:
      names: ds0
      ds0:
        type: com.alibaba.druid.pool.DruidDataSource
        driver-class-name: com.mysql.jdbc.Driver
        url: jdbc:mysql://192.168.7.103:3306/erp-standard?useUnicode=true&characterEncoding=utf8&autoReconnect=true&rewriteBatchedStatements=true&useSSL=false
        username: root
        password: 123456

  rabbitmq:
    host: 192.168.7.101
    port: 5672
    username: erp
    password: 123456
    virtual-host: /

redis:
  type: standalone
  config:
    type: manual
  host: 192.168.7.103
  port: 6379
  password: 123456
  maxIdle: 500
  maxTotal: 500
  maxWaitMillis: -1
```

修改要点核对表：

| 配置项 | 原默认值 | 改为 | 原因 |
|---|---|---|---|
| MySQL `url` host | `127.0.0.1` | `192.168.7.103` | 数据库在 103；追加 `useSSL=false` 避免 MySQL 8 的 SSL 握手问题 |
| MySQL `username/password` | `root/123456` | 与 103 上创建的账号一致 | 2.2 节已创建远程 root/123456 |
| RabbitMQ `host` | `127.0.0.1` | `192.168.7.101` | RabbitMQ 在 101 |
| RabbitMQ `username/password` | `guest/guest` | `erp/123456` | guest 禁止远程登录，4.2 节已建专用账号 |
| Redis `host` | `127.0.0.1` | `192.168.7.103` | Redis 在 103 |
| Redis `password` | `123456` | 与 103 上 requirepass 一致 | 3 节已设置 |

同时检查 `/opt/magic-erp/magic-erp-api-2.1/server/src/main/resources/application.yml`：

| 配置项 | 默认值 | 说明 |
|---|---|---|
| `server.port` | `9999` | 后端端口，Nginx 反代端口需一致 |
| `spring.profiles.active` | `local` | 默认激活 `application-local.yml` |
| `erp.token-secret` | `85d6ce...` | 生产环境建议更换为自定义随机串 |

> 配置改完**必须重新打包** jar 才生效（配置被打进 jar 内）。

### 5.2 Maven 打包

```bash
cd /opt/magic-erp/magic-erp-api-2.1
mvn clean package -DskipTests
ls -lh server/target/server-7.2.2.jar
```

首次构建下载依赖约 3~15 分钟，见到 `BUILD SUCCESS` 即成功。产物：`server/target/server-7.2.2.jar`。

### 5.3 放置 jar 并启动

```bash
mkdir -p /opt/magic-erp/server/logs
mkdir -p /opt/erp/xxl-serverlogs
cp /opt/magic-erp/magic-erp-api-2.1/server/target/server-7.2.2.jar /opt/magic-erp/server/
```

#### 方式一：systemd 托管（推荐）

先确认 java 绝对路径：

```bash
which java      # 例如 /opt/jdk8/bin/java
```

创建 service（`ExecStart` 中的 java 路径按实际修改）：

```bash
cat > /etc/systemd/system/magic-erp.service <<'EOF'
[Unit]
Description=MagicErp API Server (port 9999)
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/magic-erp/server
ExecStart=/opt/jdk8/bin/java -Xms512m -Xmx1024m -Dfile.encoding=UTF-8 -jar /opt/magic-erp/server/server-7.2.2.jar
Restart=on-failure
RestartSec=10
SuccessExitStatus=143

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now magic-erp
systemctl status magic-erp --no-pager
```

日常管理：`systemctl start|stop|restart|status magic-erp`。

#### 方式二：nohup 后台启动

```bash
cd /opt/magic-erp/server
nohup java -Xms512m -Xmx1024m -Dfile.encoding=UTF-8 -jar server-7.2.2.jar > logs/start.out 2>&1 &
echo $! > server.pid
# 停止：kill $(cat /opt/magic-erp/server/server.pid)
```

### 5.4 检查后端启动

```bash
# 1. 端口连通性（三个都应输出 OK）
timeout 2 bash -c "</dev/tcp/192.168.7.103/3306" && echo "3306 OK" || echo "3306 FAIL"
timeout 2 bash -c "</dev/tcp/192.168.7.103/6379" && echo "6379 OK" || echo "6379 FAIL"
timeout 2 bash -c "</dev/tcp/192.168.7.101/5672" && echo "5672 OK" || echo "5672 FAIL"

# 2. 端口监听
ss -lntp | grep -E '9999|6998'

# 3. 日志（启动约 20~60 秒）
tail -n 100 /opt/magic-erp/server/logs/erp-server.out
# 出现 "Started Application in xx seconds" 即成功

# 4. Swagger 接口文档
curl -I http://127.0.0.1:9999/swagger-ui.html
```

若连接 103/101 端口失败：回到 0.4 检查防火墙、对应机器上服务是否运行、103 的 `bind-address`/`bind` 是否监听 0.0.0.0。
若日志报 RabbitMQ `ACCESS_REFUSED` / MySQL `Access denied`：核对 5.1 配置与对应机器上账号密码是否一致（MySQL/Redis 在 103，RabbitMQ 在 101）。

---

## 6. 应用机 102：前端打包与部署

以下操作在 **192.168.7.102** 执行。

### 6.1 安装依赖并打包

```bash
cd /opt/magic-erp/magic-erp-ui-2.1/manager-admin
npm install          # 约 1800+ 包，耗时视网络 2~10 分钟，镜像已在 .npmrc 配好 npmmirror
npm run build:prod
```

成功标志：输出 `Build complete.`，生成 `dist/`（约 16MB，包含 `.gz` 预压缩文件）。

> `.npmrc` 中以下配置**不要删除**：`registry=https://registry.npmmirror.com`、`sass_binary_site=https://npmmirror.com/mirrors/node-sass/`、`legacy-peer-deps=true`、`install-links=true`。
> 如果构建报 `ERR_OSSL_EVP_UNSUPPORTED` / `digital envelope routines::unsupported`，先执行 `export NODE_OPTIONS=--openssl-legacy-provider` 再执行 `npm run build:prod`。
> 仓库根目录 `magic-erp-ui-2.1/package-lock.json` 是无对应 package.json 的孤儿文件，可删可不删。

### 6.2 写入运行时环境变量 `envs.js`（关键步骤）

前端运行时接口地址来自 `window.__ENV__`。**为空对象 `{}` 时前端会回退到官方演示地址 `https://api.magicerp.cloud`，导致所有接口请求发到外网。**

构建产物中的目标文件是 `dist/static/js/envs.js`（源模板为 `manager-admin/static/js/envs.js`，打包时由 CopyWebpackPlugin 拷贝进 dist）。

**写入以下内容（IP 为 Nginx 所在机器 192.168.7.102）：**

```bash
cd /opt/magic-erp/magic-erp-ui-2.1/manager-admin

cat > dist/static/js/envs.js <<'EOF'
window.__ENV__ = { API_ADMIN: 'http://192.168.7.102', DOMAIN_ADMIN: 'http://192.168.7.102' }
EOF

cat dist/static/js/envs.js
# 预期：window.__ENV__ = { API_ADMIN: 'http://192.168.7.102', DOMAIN_ADMIN: 'http://192.168.7.102' }
```

要求：
- `API_ADMIN`、`DOMAIN_ADMIN` 都填 `http://<Nginx所在IP>`（**不能写 127.0.0.1**，不能以 `/` 结尾，不是 80 端口需加 `:端口`）。
- 单行、字段名大小写一致、地址用单引号。
- **每次重新执行 `npm run build:prod` 后 `dist` 会被重建、envs.js 恢复为空对象，必须重新写入。**

### 6.3 拷贝静态文件到 Nginx 工作目录

```bash
mkdir -p /usr/share/nginx/magic-erp-admin
rm -rf /usr/share/nginx/magic-erp-admin/*
cp -r /opt/magic-erp/magic-erp-ui-2.1/manager-admin/dist/. /usr/share/nginx/magic-erp-admin/

ls /usr/share/nginx/magic-erp-admin
cat /usr/share/nginx/magic-erp-admin/static/js/envs.js

# Rocky/RHEL 开启 SELinux 时修正文件上下文
restorecon -Rv /usr/share/nginx/magic-erp-admin
```

---

## 7. 应用机 102：Nginx 安装与配置

以下操作在 **192.168.7.102** 执行。

### 7.1 安装 Nginx

```bash
dnf install -y nginx
nginx -v
nginx -V 2>&1 | grep -o gzip_static      # 确认有 http_gzip_static_module
```

> 若 `nginx -V` 输出中没有 `gzip_static`，把下面配置里的 `gzip_static on;` 一行删掉（不影响功能，只是不直接用预压缩的 .gz 文件）。

### 7.2 写入站点配置

内容与本工作区提供的 `magic-erp-admin.conf` 一致：

```bash
cat > /etc/nginx/conf.d/magic-erp-admin.conf <<'EOF'
server {
    listen 80 default_server;
    server_name _;

    root /usr/share/nginx/magic-erp-admin;
    index index.html;
    gzip_static on;

    # 后端限制上传 20MB，Nginx 默认 1MB 需要同步放开
    client_max_body_size 20m;

    # 后端 API：带 /admin/ 前缀的接口
    location /admin/ {
        proxy_pass http://127.0.0.1:9999;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_read_timeout 300s;
    }

    # 后端 API：根路径级接口（验证码、登录校验方式、站点信息、地区、上传、富文本）
    location ~ ^/(captchas|regions|ueditor|uploaders|site-show|validator) {
        proxy_pass http://127.0.0.1:9999;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_read_timeout 300s;
    }

    # 运行时环境变量文件不缓存
    location = /static/js/envs.js {
        add_header Cache-Control "no-cache, no-store, must-revalidate";
    }

    # 前端 history 路由回退
    location / {
        try_files $uri $uri/ /index.html;
    }
}
EOF

# 移除默认站点，避免 default_server 重复冲突
rm -f /etc/nginx/conf.d/default.conf
```

配置要点：

| 配置 | 作用 |
|---|---|
| `location /admin/` → `127.0.0.1:9999` | 业务接口反向代理 |
| `location ~ ^/(captchas\|regions\|ueditor\|uploaders\|site-show\|validator)` → `127.0.0.1:9999` | 根路径接口代理，**漏配会导致验证码不显示 / 提示"图片验证码不正确"** |
| `try_files $uri $uri/ /index.html` | Vue history 路由刷新回退 |
| `gzip_static on` | 直接返回 webpack 预生成的 `.gz` 文件 |
| `location = /static/js/envs.js` 禁缓存 | 换环境后避免浏览器读到旧 envs.js |

### 7.3 检查并启动

```bash
nginx -t                   # 必须 syntax is ok / test is successful
systemctl enable --now nginx
systemctl reload nginx     # 后续改配置用 reload 即可
```

**SELinux 注意（Rocky/RHEL 开启 SELinux 时必须处理，否则 Nginx 反代 127.0.0.1:9999 会 502，错误日志提示 Permission denied）：**

```bash
setsebool -P httpd_can_network_connect 1
# 若提示 setsebool: command not found，说明系统未启用 SELinux 策略工具，可忽略
```

80 端口被占用时：`ss -lntp | grep ':80'` 停掉占用进程（如自带 httpd/默认站点），或改用其它端口并同步调整访问地址。

---

## 8. 部署验证

### 8.1 命令行验证

**在 103（MySQL / Redis 机）：**

```bash
systemctl is-active mysqld redis                      # 两个都应输出 active
mysql -uroot -p123456 -N -e 'SHOW TABLES FROM `erp-standard`;' | wc -l    # 约 84
redis-cli -h 127.0.0.1 -a 123456 ping                                     # PONG
```

**在 101（RabbitMQ 机）：**

```bash
cd ~/rabbitmq_server-4.4.2
ss -lntp | grep -E ':(5672|15672)\b'                 # 两个端口都在监听
./sbin/rabbitmqctl list_users                        # 有 erp
curl -s -u erp:123456 http://127.0.0.1:15672/api/overview | head -c 120
```

**在 102（应用机）：**

```bash
systemctl is-active magic-erp nginx                   # 两个都应输出 active
ss -lntp | grep -E ':(80|9999)\b'

# 后端接口文档
curl -I http://127.0.0.1:9999/swagger-ui.html

# 前端首页（经 Nginx）
curl -I http://192.168.7.102/

# 前端 envs.js（必须与写入值一致）
curl -s http://192.168.7.102/static/js/envs.js
```

**后端启动后回到 101 确认 RabbitMQ 对象已自动创建：**

```bash
cd ~/rabbitmq_server-4.4.2
./sbin/rabbitmqctl list_exchanges | grep -E 'XDELAY|TIME_TRIGGER'
./sbin/rabbitmqctl list_queues name | grep -E 'XDELAY|TIME_TRIGGER'
```

应看到：交换机 `DELAYED_EXCHANGE_XDELAY`、`TIME_TRIGGER_EXCHANGE`；队列 `DELAY_QUEUE_IMMEDIATE`、`DELAY_QUEUE_CHAIN`、`IMMEDIATE_QUEUE_XDELAY`、`CHAIN_QUEUE_XDELAY`。

### 8.2 浏览器验证

| # | 验证项 | 预期结果 |
|---|---|---|
| 1 | 打开 `http://192.168.7.102/` | 出现 MagicErp 登录页 |
| 2 | 登录页验证码图片 | 正常显示，点击可刷新 |
| 3 | F12 → Network → `envs.js` | 内容为 `window.__ENV__ = { API_ADMIN: 'http://192.168.7.102', DOMAIN_ADMIN: 'http://192.168.7.102' }` |
| 4 | F12 → Network | 无发往 `api.magicerp.cloud` 的请求 |
| 5 | 默认账号登录 | 账号 `superadmin` / 密码 `111111`（官方 README 默认值，如已改密以实际为准） |
| 6 | 登录后刷新任意子页面 | 不出现 404（history 回退生效） |
| 7 | `http://192.168.7.101:15672` | 用 `erp/123456` 登录，Exchanges/Queues 中可见第 4.4 节对象 |
| 8 | 图片上传 / 富文本编辑 | 正常（验证 20MB 限制与 `/uploaders`、`/ueditor` 代理） |

全部通过即部署完成。

---

## 9. 常用运维操作

### 9.1 启停服务

```bash
# 103 MySQL / Redis 机
systemctl start|stop|restart|status mysqld
systemctl start|stop|restart|status redis

# 101 RabbitMQ 机（generic 包，非 systemd）
cd ~/rabbitmq_server-4.4.2
./sbin/rabbitmqctl stop                     # 停止
nohup ./sbin/rabbitmq-server > /tmp/rabbitmq.log 2>&1 &   # 后台启动
./sbin/rabbitmqctl status                   # 查看状态

# 102 应用机
systemctl start|stop|restart|status magic-erp
systemctl restart nginx
nginx -t && nginx -s reload
```

### 9.2 更新后端

```bash
# 102 上执行
cd /opt/magic-erp/magic-erp-api-2.1
# 修改代码/配置后重新打包
mvn clean package -DskipTests
systemctl stop magic-erp
cp server/target/server-7.2.2.jar /opt/magic-erp/server/
systemctl start magic-erp
tail -f /opt/magic-erp/server/logs/erp-server.out
```

### 9.3 更新前端

```bash
# 102 上执行
cd /opt/magic-erp/magic-erp-ui-2.1/manager-admin
npm run build:prod
cat > dist/static/js/envs.js <<'EOF'
window.__ENV__ = { API_ADMIN: 'http://192.168.7.102', DOMAIN_ADMIN: 'http://192.168.7.102' }
EOF
rm -rf /usr/share/nginx/magic-erp-admin/*
cp -r dist/. /usr/share/nginx/magic-erp-admin/
nginx -s reload
```

> 仅修改了 `envs.js` 中的 IP 时，直接编辑 `/usr/share/nginx/magic-erp-admin/static/js/envs.js` 即可，无需重新构建。

### 9.4 数据库备份

```bash
# 103 上执行
mkdir -p /opt/magic-erp/backup
mysqldump -uroot -p123456 --default-character-set=utf8mb4 --single-transaction erp-standard \
  > /opt/magic-erp/backup/erp-standard-$(date +%F_%H%M).sql
ls -lh /opt/magic-erp/backup/
```

---

## 10. 常见问题排查

| 现象 / 报错 | 原因 | 解决方法 |
|---|---|---|
| 后端启动报 MySQL 连接超时 / `Connection refused` | 102 到 103 的 3306 不通；MySQL 只监听 127.0.0.1；防火墙拦截 | 在 102 用 `bash -c "</dev/tcp/192.168.7.103/3306"` 测试；103 上 `ss -lntp \| grep 3306` 确认监听 `0.0.0.0:3306`；检查 `bind-address` 与 firewalld |
| 后端报 MySQL `Public Key Retrieval is not allowed` / 认证插件错误 / `Unable to load authentication plugin 'caching_sha2_password'` | MySQL 8 账号使用了默认 `caching_sha2_password`，老驱动（5.1.x）不支持 | 按 2.2 节重新执行 `ALTER USER ... IDENTIFIED WITH mysql_native_password BY '123456';`；JDBC URL 加 `useSSL=false`。仍异常则换 MySQL 5.7 |
| 报 `Unknown database 'erp-standard'` | 未建库或库名写错 | 按 2.3 节用反引号 `` `erp-standard` `` 建库并导入 |
| MySQL 启动失败，日志提示 `Different lower_case_table_names settings` | 数据目录初始化时 `lower_case_table_names` 与当前配置不一致 | 仅全新机器可按 2.1 节删数据目录重新初始化；已有数据机器必须把配置改回与初始化时一致（通常为 0） |
| 中文乱码 | 导入脚本时字符集不对 | 用 `--default-character-set=utf8mb4` 重新导入；确认库和表为 utf8mb4 |
| 后端启动报 RabbitMQ `ACCESS_REFUSED` / `Login was refused` | 用了 guest 账号跨机连接，或账号密码不对，或 host 写错 | 101 上 `cd ~/rabbitmq_server-4.4.2 && ./sbin/rabbitmqctl list_users` 确认有 `erp`；确认 5.1 配置 `host: 192.168.7.101`、`erp/123456`；101 需放通 5672 |
| 启动报 `PRECONDITION_FAILED - inequivalent arg 'type' for exchange 'DELAYED_EXCHANGE_XDELAY'` | RabbitMQ 存在旧版 `x-delayed-message` 交换机残留 | 按 4.4 节删除旧交换机/延迟队列后重启后端 |
| RabbitMQ 服务起不来 | 主机名无法解析 / 端口被占 / Erlang 未装 | 101 上执行 `hostname -f`，必要时 `/etc/hosts` 加 `127.0.0.1 <主机名>`；`ss -lntp \| grep -E '5672\|15672'`；`tail -n 50 /tmp/rabbitmq.log` |
| RabbitMQ 101 连不上 5672 | 101 防火墙拦截或 broker 只用 nohup 在前台会话启动、退出登录后结束 | 101 放通 5672/15672 或关 firewalld；用 `nohup ... &` 启动并用 `ss -lntp` 确认监听 |
| 后端 Redis 连接失败 / `NOAUTH` | Redis 密码不对、没设 requirepass，或 102 连不上 6379 | 103 上 `redis-cli -h 127.0.0.1 -a 123456 ping`；确认配置 `bind 0.0.0.0` 与密码一致；检查防火墙 |
| 登录页能开，但**验证码不显示**或提示"图片验证码不正确" | Nginx 未代理根路径接口 `/captchas` 等 | 检查 `magic-erp-admin.conf` 第二个 `location ~ ^/(captchas\|regions\|...)`；`nginx -t && nginx -s reload` |
| 前端请求发到 `api.magicerp.cloud` | `envs.js` 为空或未拷到 Nginx 目录 | 重新写入 `dist/static/js/envs.js` 并拷贝到 `/usr/share/nginx/magic-erp-admin/static/js/envs.js`；浏览器 Ctrl+F5 |
| 前端资源 404 / 白屏 | dist 没拷全、或资源公共路径异常 | `ls /usr/share/nginx/magic-erp-admin/static`；`ui-domain/alias.js` 中生产环境 `admin` 为空字符串，公共路径为 `/` |
| 刷新子页面 404 | 缺少 history 回退 | 确认 `location / { try_files $uri $uri/ /index.html; }` |
| Nginx 502 Bad Gateway | 后端没起来 / 端口不对 / SELinux 拦截 | `systemctl status magic-erp`；`ss -lntp \| grep 9999`；`setsebool -P httpd_can_network_connect 1`；查看 `logs/erp-server.out` |
| 上传大文件失败 413 | Nginx 请求体限制 | 确认配置里 `client_max_body_size 20m;` 并 reload |
| 前端构建报 `ERR_OSSL_EVP_UNSUPPORTED` | Node 20（OpenSSL 3）与旧 webpack 插件兼容问题 | 先 `export NODE_OPTIONS=--openssl-legacy-provider` 再 `npm run build:prod`（本仓库已修复 md5 配置，通常不会出现） |
| `npm install` 中 node-sass 失败 | 镜像被改或 Node 版本不是 20 | 恢复 `.npmrc` 中 `sass_binary_site=https://npmmirror.com/mirrors/node-sass/`；确认 `node -v` 为 v20.x；删 `node_modules` 重装 |
| 日志反复报连接 `127.0.0.1:8080` 失败 | 未部署 xxl-job-admin | 不影响主业务；需要定时任务时另行部署 xxl-job-admin 2.0.0 并导入 `sql/xxl_job.sql` |

---

## 附录 A：`envs.js` 说明

- 源模板：`magic-erp-ui-2.1/manager-admin/static/js/envs.js`（默认 `window.__ENV__ = {}`）
- 构建时经 `CopyWebpackPlugin` 拷贝到 `dist/static/js/envs.js`
- `index.html` 首先加载 `/static/js/envs.js`，前端 `ui-domain/api.js`、`ui-domain/domain.js` 读取：
  - `window.__ENV__.API_ADMIN || 'https://api.magicerp.cloud'`
  - `window.__ENV__.DOMAIN_ADMIN || 'https://www.magicerp.cloud'`
- 正式环境必须写入：

```js
window.__ENV__ = { API_ADMIN: 'http://<Nginx所在IP>', DOMAIN_ADMIN: 'http://<Nginx所在IP>' }
```

## 附录 B：核心文件清单

| 路径 | 所在机器 | 说明 |
|---|---|---|
| `magic-erp-api-2.1/server/src/main/resources/application.yml` | 102 | 主配置（端口 9999、profile=local、token 密钥） |
| `magic-erp-api-2.1/server/src/main/resources/application-local.yml` | 102 | MySQL/Redis→103、RabbitMQ→101 |
| `magic-erp-api-2.1/server/target/server-7.2.2.jar` | 102 | 后端打包产物 |
| `magic-erp-api-2.1/sql/database.sql` | 103 `/opt/magic-erp/sql/` | 业务库初始化脚本 |
| `magic-erp-ui-2.1/manager-admin/dist/` | 102 | 前端构建产物 |
| `/usr/share/nginx/magic-erp-admin/` | 102 | Nginx 前端站点目录 |
| `/etc/nginx/conf.d/magic-erp-admin.conf` | 102 | Nginx 站点配置 |
| `/opt/magic-erp/server/logs/erp-server.out` | 102 | 后端运行日志 |
| `/etc/my.cnf.d/zz-magic-erp.cnf` | 103 | MySQL 配置 |
| `/etc/redis/redis.conf`（或 `/etc/redis.conf`） | 103 | Redis 配置 |

## 附录 C：三机部署速查（复制即用版）

**在 192.168.7.103（MySQL / Redis 机）执行：**

```bash
# ---- 0. 先检查已有服务：已有数据/已运行的组件跳过对应安装与初始化，只核对账号密码 ----
systemctl is-active mysqld redis 2>/dev/null
mysql -uroot -p123456 -N -e 'SHOW TABLES FROM `erp-standard`;' 2>/dev/null | wc -l   # 已有约 84 张表则说明库已就绪
redis-cli -h 127.0.0.1 -a 123456 ping 2>/dev/null

# ---- MySQL 8.0（仅全新机器执行本段；103 已有 erp-standard 数据时跳过）----
dnf install -y mysql-server
systemctl stop mysqld 2>/dev/null || true
cat > /etc/my.cnf.d/zz-magic-erp.cnf <<'EOF'
[mysqld]
character-set-server=utf8mb4
collation-server=utf8mb4_unicode_ci
lower_case_table_names=1
default-time-zone='+08:00'
max_connections=500
bind-address=0.0.0.0
skip-name-resolve
sql_mode=STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION
[client]
default-character-set=utf8mb4
EOF
# ⚠️ 仅全新机器（确认 /var/lib/mysql 无业务数据）才执行下面三行初始化
rm -rf /var/lib/mysql/*
mkdir -p /var/lib/mysql && chown -R mysql:mysql /var/lib/mysql
mysqld --initialize-insecure --user=mysql
systemctl enable --now mysqld
mysql -uroot <<'SQL'
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '123456';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED WITH mysql_native_password BY '123456';
ALTER USER 'root'@'%' IDENTIFIED WITH mysql_native_password BY '123456';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
FLUSH PRIVILEGES;
SQL
mysql -uroot -p123456 -e 'CREATE DATABASE IF NOT EXISTS `erp-standard` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;'
# 已有 erp-standard 数据时跳过下面这行导入（会 DROP 重建表）
mysql -uroot -p123456 --default-character-set=utf8mb4 erp-standard < /opt/magic-erp/sql/database.sql

# ---- Redis（已运行且密码为 123456 时跳过）----
dnf install -y redis
CONF=$(ls /etc/redis/redis.conf /etc/redis.conf 2>/dev/null | head -1)
sed -i 's/^bind .*/bind 0.0.0.0/' "$CONF"
grep -qE '^requirepass ' "$CONF" && sed -i 's/^requirepass .*/requirepass 123456/' "$CONF" || echo 'requirepass 123456' >> "$CONF"
systemctl enable --now redis
systemctl restart redis
redis-cli -h 127.0.0.1 -a 123456 ping
ss -lntp | grep 6379
```

**在 192.168.7.101（RabbitMQ 机）执行：**

```bash
cd ~/rabbitmq_server-4.4.2
rpm -q erlang || rpm -ivh ~/erlang-27.3.4.21-1.el9.x86_64.rpm
hostname -f || echo "127.0.0.1 $(hostname)" >> /etc/hosts

./sbin/rabbitmq-plugins enable rabbitmq_management
./sbin/rabbitmqctl stop 2>/dev/null || true
sleep 3
nohup ./sbin/rabbitmq-server > /tmp/rabbitmq.log 2>&1 &
sleep 8
ss -lntp | grep -E ':(5672|15672)\b'

./sbin/rabbitmqctl add_user erp 123456 || ./sbin/rabbitmqctl change_password erp 123456
./sbin/rabbitmqctl set_user_tags erp administrator
./sbin/rabbitmqctl set_permissions -p / erp ".*" ".*" ".*"
curl -s -u erp:123456 http://127.0.0.1:15672/api/overview | head -c 120
```

**在 192.168.7.102（应用 / Nginx 机）执行：**

```bash
# 前置：源码已放 /opt/magic-erp/{magic-erp-api-2.1,magic-erp-ui-2.1}；已装好 JDK1.8、Maven、Node20
# application-local.yml 已改为 MySQL/Redis→192.168.7.103，RabbitMQ→192.168.7.101

# ---- 0. 连通性 ----
timeout 2 bash -c "</dev/tcp/192.168.7.103/3306" && echo "3306 OK" || echo "3306 FAIL"
timeout 2 bash -c "</dev/tcp/192.168.7.103/6379" && echo "6379 OK" || echo "6379 FAIL"
timeout 2 bash -c "</dev/tcp/192.168.7.101/5672" && echo "5672 OK" || echo "5672 FAIL"

# ---- 1. 后端打包并启动 ----
cd /opt/magic-erp/magic-erp-api-2.1
mvn clean package -DskipTests
mkdir -p /opt/magic-erp/server/logs /opt/erp/xxl-serverlogs
cp server/target/server-7.2.2.jar /opt/magic-erp/server/
cd /opt/magic-erp/server
nohup java -Xms512m -Xmx1024m -Dfile.encoding=UTF-8 -jar server-7.2.2.jar > logs/start.out 2>&1 &

# ---- 2. 前端打包 + 写 envs.js + 拷贝 ----
cd /opt/magic-erp/magic-erp-ui-2.1/manager-admin
npm install && npm run build:prod
cat > dist/static/js/envs.js <<'EOF'
window.__ENV__ = { API_ADMIN: 'http://192.168.7.102', DOMAIN_ADMIN: 'http://192.168.7.102' }
EOF
mkdir -p /usr/share/nginx/magic-erp-admin
rm -rf /usr/share/nginx/magic-erp-admin/*
cp -r dist/. /usr/share/nginx/magic-erp-admin/

# ---- 3. Nginx ----
dnf install -y nginx
cp /opt/magic-erp/magic-erp-admin.conf /etc/nginx/conf.d/magic-erp-admin.conf   # 把随附 conf 上传到该路径，或按第 7.2 节手工写入
rm -f /etc/nginx/conf.d/default.conf
setsebool -P httpd_can_network_connect 1 2>/dev/null
nginx -t && systemctl enable --now nginx && systemctl reload nginx
```

## 附录 D：若机器 IP 与本文不同

- MySQL/Redis 与 RabbitMQ 不在同一台机器时，只需改 `application-local.yml` 中对应的 `host`；各组件所在机器按第 2/3/4 节操作并只对 102 放行端口。
- 若全部部署在同一台机器（单机部署），把 `application-local.yml` 中 `192.168.7.103` 与 `192.168.7.101` 全部换成 `127.0.0.1`，在该机器上执行全部步骤即可（RabbitMQ 若为 RPM 安装则用 `systemctl`/不带 `./sbin/` 的命令）。
