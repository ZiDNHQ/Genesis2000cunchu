-- MySQL dump 10.13  Distrib 8.0.19, for Win64 (x86_64)
--
-- Host: localhost    Database: layuimini_admin
-- ------------------------------------------------------
-- Server version	8.0.42

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `ddl_history`
--

--
-- Table structure for table `pay_order`
--

DROP TABLE IF EXISTS `pay_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pay_order` (
                             `id` bigint NOT NULL COMMENT '主键',
                             `organ_id` bigint DEFAULT NULL COMMENT '机构Id',
                             `order_no` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '订单编号',
                             `amount` decimal(12,2) DEFAULT NULL COMMENT '订单金额',
                             `create_time` datetime DEFAULT NULL COMMENT '入库时间',
                             PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='订单表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pay_order`
--

LOCK TABLES `pay_order` WRITE;
/*!40000 ALTER TABLE `pay_order` DISABLE KEYS */;
INSERT INTO `pay_order` VALUES (1,1920449723547238401,'233',23.45,'2023-08-15 22:58:11');
/*!40000 ALTER TABLE `pay_order` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_menu`
--

DROP TABLE IF EXISTS `role_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_menu` (
                             `id` bigint NOT NULL,
                             `role_id` bigint DEFAULT NULL COMMENT '角色ID',
                             `menu_id` bigint DEFAULT NULL COMMENT '菜单ID',
                             PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色菜单关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_menu`
--

LOCK TABLES `role_menu` WRITE;
/*!40000 ALTER TABLE `role_menu` DISABLE KEYS */;
INSERT INTO `role_menu` VALUES (1910987408014729217,1690270697349193729,1),(1910987408023117826,1690270697349193729,1730401304980135937),(1910987408031506433,1690270697349193729,1730405582696251393),(1910987408039895042,1690270697349193729,1730405702997278721),(1910987408052477953,1690270697349193729,1730406192959094786),(1910987408060866562,1690270697349193729,1730406499424305153),(1910987408069255170,1690270697349193729,1730406608140664833),(1910987408073449473,1690270697349193729,2),(1910987408086032386,1690270697349193729,1687748256899047425),(1910987408094420994,1690270697349193729,1699333579701526529),(1933724820605186049,1690270671818465281,1),(1933724820642934786,1690270671818465281,1730401304980135937),(1933724820655517697,1690270671818465281,1730406608140664833),(1933724820668100610,1690270671818465281,1730406499424305153),(1933724820680683521,1690270671818465281,1730406192959094786),(1933724820689072129,1690270671818465281,1730405702997278721),(1933724820701655041,1690270671818465281,1730405582696251393),(1933724820718432258,1690270671818465281,2),(1933724820735209474,1690270671818465281,3),(1933724820743598082,1690270671818465281,1687742518642368513),(1933724820756180993,1690270671818465281,1687747491224657921),(1933724820764569602,1690270671818465281,1687747491224657922),(1933724820777152513,1690270671818465281,1687747571235201026),(1933724820789735426,1690270671818465281,1687747706497310721),(1933724820798124033,1690270671818465281,1691442397008908289),(1933724820814901249,1690270671818465281,1687748256899047425),(1933724820827484162,1690270671818465281,1699331724879634433),(1933724820835872769,1690270671818465281,1699331634765012993),(1933724820848455681,1690270671818465281,1687749596719136769),(1933724820856844290,1690270671818465281,1699333390978818050),(1933724820869427202,1690270671818465281,1699331823957483521),(1933724820886204417,1690270671818465281,1699333493328224257),(1933724820894593026,1690270671818465281,1699333579701526529),(1933724820907175938,1690270671818465281,1699333671204462594),(1933724820915564545,1690270671818465281,1689248309803331585),(1933724820923953153,1690270671818465281,1699337115684347905),(1933724820940730369,1690270671818465281,1699336998176727041),(1933724820949118977,1690270671818465281,1699336763069210626),(1933724820957507586,1690270671818465281,1689249427161645051),(1933724820965896194,1690270671818465281,1689249427161645052),(1933724820974284802,1690270671818465281,1689249427161645053),(1933724820991062018,1690270671818465281,1689249427161645054),(1933724821003644930,1690270671818465281,1689249427161645057),(1933724821012033537,1690270671818465281,1693521909003620354),(1933724821024616450,1690270671818465281,1699338048824713217),(1933724821033005058,1690270671818465281,1699337956403224577),(1933724821045587969,1690270671818465281,1699337885301383169),(1933724821058170882,1690270671818465281,1699337802497433602),(1933724821066559490,1690270671818465281,1699337682410315777),(1933724821079142402,1690270671818465281,1931516359444185089),(1933724821091725313,1690270671818465281,1693522214067933186),(1933724821104308225,1690270671818465281,1920099962096873474),(1933724821116891137,1690270671818465281,1920850266530676738),(1933724821125279746,1690270671818465281,1931516283229487106),(1933724821137862658,1690270671818465281,1920850400781959169),(1933724821146251266,1690270671818465281,1920850347736596482),(1933724821154639874,1690270671818465281,1920850306879881218),(1933724821171417089,1690270671818465281,1920850203091828737),(1933724821184000002,1690270671818465281,1920100318071648257),(1933724821192388610,1690270671818465281,1933538059924930561),(1933724821204971522,1690270671818465281,1933538429027876866),(1933724821217554433,1690270671818465281,1696456751840272386),(1933724821230137346,1690270671818465281,1696458087516381186),(1933724821242720258,1690270671818465281,1699339220520312833),(1933724821255303169,1690270671818465281,1699341232217563137),(1933724821263691777,1690270671818465281,1699340191384248322),(1933724821276274690,1690270671818465281,1699340017987526657),(1933724821288857602,1690270671818465281,1699339729935310849),(1933724821297246210,1690270671818465281,1699339516432654338),(1933724821314023426,1690270671818465281,1699339438733172737),(1933724821326606338,1690270671818465281,1699339366851190785),(1933724821334994946,1690270671818465281,1699339312744669185),(1933724821351772162,1690270671818465281,1699341485964566529),(1933724821364355074,1690270671818465281,1699338307877511169),(1933724821376937985,1690270671818465281,1699341598753595394),(1933724821389520898,1690270671818465281,1696506156756799490),(1933724821406298114,1690270671818465281,1931511614692388866),(1933724821473406978,1690270671818465281,1696154532725149698),(1933724821485989890,1690270671818465281,1696154673804759042),(1933724821502767106,1690270671818465281,1696154839244886018),(1933724821515350018,1690270671818465281,1696119546496163841),(1933724821527932930,1690270671818465281,1696140976516505601),(1933724821540515842,1690270671818465281,1696141017230614529),(1933724821557293057,1690270671818465281,1696141071777538049);
/*!40000 ALTER TABLE `role_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_user`
--

DROP TABLE IF EXISTS `role_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_user` (
                             `id` bigint NOT NULL,
                             `role_id` bigint DEFAULT NULL COMMENT '角色ID',
                             `user_id` bigint DEFAULT NULL COMMENT '菜单ID',
                             PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色用户关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_user`
--

LOCK TABLES `role_user` WRITE;
/*!40000 ALTER TABLE `role_user` DISABLE KEYS */;
INSERT INTO `role_user` VALUES (2,1690270671818465281,1689642612652359681),(1696430726334906370,1,NULL),(1696430921382625281,1,NULL),(1921222973520867329,1,1),(1931486390643019777,1690270697349193729,1691464305255497730),(1931507736865292289,1690270671818465281,1931507736802377729);
/*!40000 ALTER TABLE `role_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `schedule_job`
--

DROP TABLE IF EXISTS `schedule_job`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `schedule_job` (
                                `id` bigint NOT NULL COMMENT '任务id',
                                `name` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '任务名称',
                                `bean_name` varchar(200) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT 'spring bean名称',
                                `params` varchar(2000) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '参数',
                                `cron_expression` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT 'cron表达式',
                                `status` tinyint(1) DEFAULT '1' COMMENT '任务状态  0：正常  1：暂停',
                                `remark` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '备注',
                                `job_type` int DEFAULT '0' COMMENT '任务类型0cron,1间隔执行',
                                `interval_unit` int DEFAULT '0' COMMENT '间隔时间单位',
                                `interval` int DEFAULT NULL COMMENT '间隔时间',
                                PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COMMENT='定时任务表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `schedule_job`
--

LOCK TABLES `schedule_job` WRITE;
/*!40000 ALTER TABLE `schedule_job` DISABLE KEYS */;
INSERT INTO `schedule_job` VALUES (1696507876475977729,'322','task_commonTask','23333','0/5 * * * * ?',1,'22222',0,0,NULL),(1696890069283004418,'错误任务','task_errorTask','3444','0/10 * * * * ?',1,'2333113311111',0,0,NULL),(1701528949726711810,'清理任务日志','task_cleanTaskLogTask','1000','0 0 0 * * ?',1,'每天零点执行一次',0,0,NULL),(1849019863900155906,'间隔任务','task_commonTask','测试间隔','',1,'',1,1,10);
/*!40000 ALTER TABLE `schedule_job` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `schedule_log`
--

DROP TABLE IF EXISTS `schedule_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `schedule_log` (
                                `id` bigint NOT NULL COMMENT '任务日志id',
                                `job_id` char(19) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '任务id',
                                `bean_name` varchar(200) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT 'spring bean名称',
                                `params` varchar(2000) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '参数',
                                `status` tinyint NOT NULL COMMENT '任务状态    0：成功    1：失败',
                                `error` varchar(2000) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '失败信息',
                                `times` int NOT NULL COMMENT '耗时(单位：毫秒)',
                                `create_time` datetime DEFAULT NULL COMMENT '创建时间',
                                PRIMARY KEY (`id`),
                                KEY `job_id` (`job_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COMMENT='定时任务日志';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `schedule_log`
--

LOCK TABLES `schedule_log` WRITE;
/*!40000 ALTER TABLE `schedule_log` DISABLE KEYS */;
INSERT INTO `schedule_log` VALUES (1720361730161741826,'1720361717276839938','task_printClassPathTask','输出路径',0,NULL,10,'2023-11-03 16:46:14'),(1931509800999804930,'1849019863900155906','task_commonTask','测试间隔',0,NULL,2,'2025-06-08 08:33:17'),(1932448228020994049,'1696507876475977729','task_commonTask','23333',0,NULL,1,'2025-06-10 22:42:15'),(1934223288381943809,'1849019863900155906','task_commonTask','测试间隔',0,NULL,0,'2025-06-15 20:15:43'),(1991865255309438978,'1696507876475977729','task_commonTask','23333',0,NULL,0,'2025-11-21 21:44:19');
/*!40000 ALTER TABLE `schedule_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_dept`
--

DROP TABLE IF EXISTS `sys_dept`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dept` (
                            `id` bigint NOT NULL,
                            `pid` bigint DEFAULT NULL,
                            `dept_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '部门编号',
                            `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '部门名称',
                            `sort` int DEFAULT NULL COMMENT '排序',
                            `remark` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
                            `status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT '0' COMMENT '状态,0启用,1禁用',
                            PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='部门表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_dept`
--

LOCK TABLES `sys_dept` WRITE;
/*!40000 ALTER TABLE `sys_dept` DISABLE KEYS */;
INSERT INTO `sys_dept` VALUES (1920849284325335042,0,'001','总公司1',0,'','0'),(1920852258716090369,1920849284325335042,'002','江南分公司',0,'','0'),(1920852373115731969,0,'101','总公司2',0,'','0'),(1920852529420664833,1920849284325335042,'003','淮南分公司',0,'','0'),(1920852629505146881,1920852373115731969,'102','河南分公司',0,'','0'),(1920852762259062786,1920852373115731969,'103','河北分公司',0,'','0');
/*!40000 ALTER TABLE `sys_dept` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_dict`
--

DROP TABLE IF EXISTS `sys_dict`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dict` (
                            `id` bigint NOT NULL COMMENT '字典id',
                            `dict_name` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典名字',
                            `dict_code` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典编码',
                            `remark` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '字典备注',
                            `status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT '0' COMMENT '状态,0启用,1禁用',
                            `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                            `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                            PRIMARY KEY (`id`),
                            UNIQUE KEY `unique_code` (`dict_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='字典表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_dict`
--

LOCK TABLES `sys_dict` WRITE;
/*!40000 ALTER TABLE `sys_dict` DISABLE KEYS */;
INSERT INTO `sys_dict` VALUES (1933783704879403009,'基础状态','status','3333','0','2025-06-14 07:08:57','2025-06-15 12:22:05'),(1934242201333293057,'房屋状态','house_status','','0','2025-06-15 13:30:52','2025-06-15 13:30:52');
/*!40000 ALTER TABLE `sys_dict` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_dict_data`
--

DROP TABLE IF EXISTS `sys_dict_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dict_data` (
                                 `id` bigint NOT NULL COMMENT '字典数据id',
                                 `dict_id` bigint NOT NULL COMMENT '字典id',
                                 `data_value` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典项值',
                                 `data_label` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典项显示名称',
                                 `remark` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
                                 `sort` int NOT NULL DEFAULT '0' COMMENT '排序',
                                 `status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT '0' COMMENT '状态,0启用,1禁用',
                                 `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                 `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                 PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='字典数据表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_dict_data`
--

LOCK TABLES `sys_dict_data` WRITE;
/*!40000 ALTER TABLE `sys_dict_data` DISABLE KEYS */;
INSERT INTO `sys_dict_data` VALUES (1934237861382127617,1933783704879403009,'0','启用','5555',0,'0','2025-06-15 13:13:37','2025-06-15 13:30:28'),(1934241267094020097,1933783704879403009,'1','禁用','233',0,'0','2025-06-15 13:27:09','2025-06-15 13:27:09'),(1934242428962365441,1934242201333293057,'0','正常','',0,'0','2025-06-15 13:31:46','2025-06-15 13:31:46'),(1934242471639408642,1934242201333293057,'1','封禁','',0,'0','2025-06-15 13:31:56','2025-06-15 13:31:56');
/*!40000 ALTER TABLE `sys_dict_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_map`
--

DROP TABLE IF EXISTS `sys_map`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_map` (
                           `map_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'map名称',
                           `map_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
                           `map_value` blob,
                           UNIQUE KEY `sys_map_UN` (`map_name`,`map_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据库模拟map';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_map`
--



--
-- Table structure for table `sys_menu`
--

DROP TABLE IF EXISTS `sys_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_menu` (
                            `id` bigint NOT NULL COMMENT '主键',
                            `pid` bigint DEFAULT NULL COMMENT '父级ID',
                            `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '名称',
                            `type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '菜单类型menu,菜单,button,按钮',
                            `menu_icon` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '图标',
                            `url` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '路径',
                            `auth` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '权限编码',
                            `target` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '_self' COMMENT '跳转方式',
                            `sort` int DEFAULT NULL COMMENT '排序',
                            `status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '0' COMMENT '状态,0启用,1禁用',
                            `remark` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注信息',
                            PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_menu`
--

LOCK TABLES `sys_menu` WRITE;
/*!40000 ALTER TABLE `sys_menu` DISABLE KEYS */;
INSERT INTO `sys_menu` VALUES (1,0,'常规选项','menu','fa fa-desktop','','','_self',0,'0',''),(2,1,'系统管理','menu','fa fa-gears','','','_self',0,'0',''),(3,2,'菜单管理','menu','','menu/main','menu:main','_self',0,'0',''),(1687742518642368513,3,'菜单主列表','button','','menu/list','menu:list','_self',0,'0',''),(1687747491224657921,3,'添加菜单表单','button','','menu/addForm','menu:addForm','_self',0,'0',''),(1687747491224657922,3,'删除菜单','button','','menu/del','menu:del','_self',0,'0',''),(1687747571235201026,3,'添加菜单','button','','menu/add','menu:add','_self',0,'0','2333'),(1687747706497310721,3,'修改菜单','button','','menu/update','menu:update','_self',0,'0',''),(1687748256899047425,2,'用户管理','menu','','user/main','user:main','_self',1,'0',''),(1687749596719136769,1687748256899047425,'用户主列表','button','','user/list','user:list','_self',0,'0',''),(1689248309803331585,2,'角色管理','menu','','role/main','role:main','_self',2,'0',''),(1689249427161645051,1689248309803331585,'添加角色','button','','role/add','role:add','_self',0,'0',''),(1689249427161645052,1689248309803331585,'添加角色表单','button','','role/addForm','role:addForm','_self',0,'0',''),(1689249427161645053,1689248309803331585,'修改角色','button','','role/update','role:update','_self',0,'0',''),(1689249427161645054,1689248309803331585,'修改角色表单','button','','role/editForm','role:editForm','_self',0,'0',''),(1689249427161645057,1689248309803331585,'列表数据','button','','role/list','role:list','_self',0,'0',''),(1691442397008908289,3,'修改菜单表单','button','','menu/editForm','menu:editForm','_self',1,'0',''),(1693521909003620354,2,'机构管理','menu','','organ/main','organ:main','_self',4,'0',''),(1693522214067933186,1693521909003620354,'列表数据','button','','organ/list','organ:list','_self',0,'0',''),(1696119546496163841,1,'多级菜单','menu','fa fa-align-justify','','','_self',3,'0',''),(1696140976516505601,1696119546496163841,'二级菜单','menu','','','','_self',0,'0',''),(1696141017230614529,1696140976516505601,'三级菜单','menu','','','','_self',0,'0',''),(1696141071777538049,1696141017230614529,'四级菜单','menu','','https://maplemei.gitee.io/xm-select/#/basic/autoRow','https::/maplemei.gitee.io/xm-select/#/basic/autoRow','_self',0,'0',''),(1696154532725149698,1,'商品系统--演示','menu','fa fa-fort-awesome','','','_self',2,'0',''),(1696154673804759042,1696154532725149698,'订单管理','menu','','pay/main','pay:main','_self',0,'0',''),(1696154839244886018,1696154673804759042,'订单列表','button','','pay/list','pay:list','_self',0,'0',''),(1696456751840272386,1,'定时任务','menu','fa fa-history','','','_self',1,'0',''),(1696458087516381186,1696456751840272386,'任务管理','menu','','schedule/main','schedule:main','_self',0,'0',''),(1696506156756799490,1696456751840272386,'cron表达式','menu','','schedule/cronForm','schedule:cronForm','_self',1,'0',''),(1699331634765012993,1687748256899047425,'用户添加表单','button','','user/addForm','user:addForm','_self',-1,'0',''),(1699331724879634433,1687748256899047425,'添加用户','button','','user/add','user:add','_self',-2,'0',''),(1699331823957483521,1687748256899047425,'用户修改表单','button','','user/editForm','user:editForm','_self',0,'0',''),(1699333390978818050,1687748256899047425,'更新用户','button','','user/update','user:update','_self',0,'0',''),(1699333493328224257,1687748256899047425,'单个删除','button','','user/del','user:del','_self',0,'0',''),(1699333579701526529,1687748256899047425,'批量删除','button','','user/delAll','user:delAll','_self',0,'0',''),(1699333671204462594,1687748256899047425,'重置密码','button','','user/reset','user:reset','_self',0,'0',''),(1699336763069210626,1689248309803331585,'根据角色获取菜单ID','button','','role/getMenuIdById','role:getMenuIdById','_self',0,'0',''),(1699336998176727041,1689248309803331585,'保存角色对应菜单','button','','role/saveRoleMenu','role:saveRoleMenu','_self',0,'0',''),(1699337115684347905,1689248309803331585,'删除角色','button','','role/del','role:del','_self',0,'0',''),(1699337682410315777,1693521909003620354,'添加表单','button','','organ/addForm','organ:addForm','_self',0,'0',''),(1699337802497433602,1693521909003620354,'修改表单','button','','organ/editForm','organ:editForm','_self',0,'0',''),(1699337885301383169,1693521909003620354,'添加机构','button','','organ/add','organ:add','_self',0,'0',''),(1699337956403224577,1693521909003620354,'更新机构','button','','organ/update','organ:update','_self',0,'0',''),(1699338048824713217,1693521909003620354,'删除机构','button','','organ/del','organ:del','_self',0,'0',''),(1699338307877511169,1696458087516381186,'列表数据','button','','schedule/list','schedule:list','_self',0,'0',''),(1699339220520312833,1696458087516381186,'添加表单','button','','schedule/addForm','schedule:addForm','_self',0,'0',''),(1699339312744669185,1696458087516381186,'修改表单','button','','schedule/editForm','schedule:editForm','_self',0,'0',''),(1699339366851190785,1696458087516381186,'添加任务','button','','schedule/add','schedule:add','_self',0,'0',''),(1699339438733172737,1696458087516381186,'修改任务','button','','schedule/update','schedule:update','_self',0,'0',''),(1699339516432654338,1696458087516381186,'删除任务','button','','schedule/del','schedule:del','_self',0,'0',''),(1699339729935310849,1696458087516381186,'启动或停止任务','button','','schedule/updateStatus','schedule:updateStatus','_self',0,'0',''),(1699340017987526657,1696458087516381186,'批量删除任务','button','','schedule/delAll','schedule:delAll','_self',0,'0',''),(1699340191384248322,1696458087516381186,'任务日志页面','button','','schedule/logForm','schedule:logForm','_self',0,'0',''),(1699341232217563137,1696458087516381186,'任务日志列表','button','','schedule/logList','schedule:logList','_self',0,'0',''),(1699341485964566529,1696458087516381186,'任务日志按日期删除','button','','schedule/logDel','schedule:logDel','_self',0,'0',''),(1699341598753595394,1696458087516381186,'任务日志勾选批量删除','button','','schedule/logDelAll','schedule:logDelAll','_self',0,'0',''),(1730401304980135937,1,'系统API','none','','/','','_self',-1,'0','隐藏类型菜单，不展示在侧边栏中，'),(1730405582696251393,1730401304980135937,'前端框架初始化','none','','init','init','_self',0,'0',''),(1730405702997278721,1730401304980135937,'首页','none','','home','home','_self',0,'0',''),(1730406192959094786,1730401304980135937,'用户修改密码','none','','userPass','userPass','_self',0,'0',''),(1730406499424305153,1730401304980135937,'用户个人设置','none','','userSetting','userSetting','_self',0,'0',''),(1730406608140664833,1730401304980135937,'清理缓存','none','','cleanCache','cleanCache','_self',0,'0',''),(1920099962096873474,2,'部门管理','menu','','dept/main','dept:main','_self',5,'0',''),(1920100318071648257,1920099962096873474,'列表数据','button','','dept/list','dept:list','_self',0,'0',''),(1920850203091828737,1920099962096873474,'添加表单','button','','dept/addForm','dept:addForm','_self',0,'0',''),(1920850266530676738,1920099962096873474,'修改表单','button','','dept/editForm','dept:editForm','_self',0,'0',''),(1920850306879881218,1920099962096873474,'添加','button','','dept/add','dept:add','_self',0,'0',''),(1920850347736596482,1920099962096873474,'更新','button','','dept/update','dept:update','_self',0,'0',''),(1920850400781959169,1920099962096873474,'删除','button','','dept/del','dept:del','_self',0,'0',''),(1931510773335977985,1696458087516381186,'运行一次','button','','schedule/run','schedule:run','_self',0,'0',''),(1931511614692388866,1696506156756799490,'解析Cron表达式','button','','schedule/cronExpr','schedule:cronExpr','_self',0,'0',''),(1931516283229487106,1920099962096873474,'部门详情','button','','dept/infoForm','dept:infoForm','_self',0,'0',''),(1931516359444185089,1693521909003620354,'机构详情','button','','organ/infoForm','organ:infoForm','_self',0,'0',''),(1933538059924930561,2,'字典数据','menu','','dict/main','dict:main','_self',6,'0',''),(1933538429027876866,1933538059924930561,'列表数据','button','','dict/list','dict:list','_self',0,'0',''),(1933775920964292609,1933538059924930561,'新增表单','button','','dict/addForm','dict:addForm','_self',0,'0',''),(1933783693949046785,1933538059924930561,'新增','button','','dict/add','dict:add','_self',0,'0',''),(1933784759587475457,1933538059924930561,'修改表单','button','','dict/editForm','dict:editForm','_self',0,'0',''),(1933784894493069314,1933538059924930561,'更新','button','','dict/update','dict:update','_self',0,'0',''),(1934226915314053121,1933538059924930561,'字典选项列表','button','','dict/listData','dict:listData','_self',0,'0',''),(1934228640456454145,1933538059924930561,'删除字典','button','','dict/del','dict:del','_self',0,'0',''),(1934234602168791042,1933538059924930561,'添加字典详情','button','','dict/addDataForm','dict:addDataForm','_self',0,'0',''),(1934237472956022786,1933538059924930561,'添加字典表单','button','','dict/addData','dict:addData','_self',0,'0',''),(1934241168557236225,1933538059924930561,'修改字典详情表单','button','','dict/editDataForm','dict:editDataForm','_self',0,'0',''),(1934242090804994049,1933538059924930561,'更新字典详情','button','','dict/updateData','dict:updateData','_self',0,'0',''),(1991866060909391874,1696154673804759042,'编辑表单','button','','pay/editForm','pay:editForm','_self',0,'0','');
/*!40000 ALTER TABLE `sys_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_organ`
--

DROP TABLE IF EXISTS `sys_organ`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_organ` (
                             `id` bigint NOT NULL,
                             `pid` bigint DEFAULT NULL,
                             `organ_no` varchar(50) DEFAULT NULL COMMENT '机构编号',
                             `name` varchar(100) DEFAULT NULL COMMENT '区域名称',
                             `sort` int DEFAULT NULL COMMENT '排序',
                             `remark` varchar(225) DEFAULT NULL,
                             `status` varchar(10) DEFAULT '0' COMMENT '状态,0启用,1禁用',
                             PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='机构表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_organ`
--

LOCK TABLES `sys_organ` WRITE;
/*!40000 ALTER TABLE `sys_organ` DISABLE KEYS */;
INSERT INTO `sys_organ` VALUES (1920449655301718017,0,'001','xx公司',1,'','0'),(1920449723547238401,1920449655301718017,'002','财务部门',0,'','0'),(1920449782837919745,1920449655301718017,'003','宣传部门',0,'','0'),(1920449835254136833,0,'101','22公司',0,'','0'),(1920449927625293825,1920449835254136833,'102','测试部门',0,'','0'),(1920998827998261250,1920449723547238401,'0021','财务1',0,'','0'),(1920998917508902914,1920449723547238401,'0022','财务2',0,'','0');
/*!40000 ALTER TABLE `sys_organ` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_role`
--

DROP TABLE IF EXISTS `sys_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role` (
                            `id` bigint NOT NULL COMMENT '主键',
                            `name` varchar(100) DEFAULT NULL COMMENT '角色名',
                            `status` varchar(10) DEFAULT '0' COMMENT '状态,0启用,1禁用',
                            `data_range` varchar(1000) DEFAULT NULL COMMENT '数据范围',
                            `home_path` varchar(100) DEFAULT NULL COMMENT '首页路径-用户配置多个角色时首页路径会随机取一个角色中的首页路径',
                            `sort` int DEFAULT NULL COMMENT '排序',
                            PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_role`
--

LOCK TABLES `sys_role` WRITE;
/*!40000 ALTER TABLE `sys_role` DISABLE KEYS */;
INSERT INTO `sys_role` VALUES (1,'超级管理员','0','home','home',0),(1690270671818465281,'测试管理员','0','home','home',0),(1690270697349193729,'路人管理员','1','home','home',0);
/*!40000 ALTER TABLE `sys_role` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_serial`
--

DROP TABLE IF EXISTS `sys_serial`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_serial` (
                              `serial_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
                              `serial_no` int DEFAULT NULL COMMENT '序列号',
                              `generate_date` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '生成时间',
                              PRIMARY KEY (`serial_type`),
                              UNIQUE KEY `sys_serial_serial_type_uindex` (`serial_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='自定义序列表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_serial`
--

LOCK TABLES `sys_serial` WRITE;
/*!40000 ALTER TABLE `sys_serial` DISABLE KEYS */;
INSERT INTO `sys_serial` VALUES ('LOGIN_NO',9,'');
/*!40000 ALTER TABLE `sys_serial` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_user`
--

DROP TABLE IF EXISTS `sys_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user` (
                            `id` bigint NOT NULL COMMENT '主键',
                            `name` varchar(100) DEFAULT NULL COMMENT '用户名',
                            `login_no` varchar(100) DEFAULT NULL COMMENT '登陆账号',
                            `pssswd` varchar(100) DEFAULT NULL COMMENT '密码',
                            `status` varchar(10) DEFAULT NULL COMMENT '用户状态',
                            `change_time` datetime DEFAULT NULL COMMENT '上次密码修改时间',
                            `login_fail_count` varchar(100) DEFAULT NULL COMMENT '登陆失败次数',
                            `create_time` datetime DEFAULT NULL COMMENT '入库时间',
                            `remark` varchar(225) DEFAULT NULL COMMENT '备注',
                            PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_user`
--

LOCK TABLES `sys_user` WRITE;
/*!40000 ALTER TABLE `sys_user` DISABLE KEYS */;
INSERT INTO `sys_user` VALUES (1,'超级管理员','001','8ad9902aecba32e2','0',NULL,'0','2023-08-10 22:19:26','上线之前必须使用非此用户登录测试，防止菜单未维护，此用户仅为开发使用。测试人员不可使用'),(1691464305255497730,'路人甲','0008','8ad9902aecba32e2','0',NULL,NULL,'2023-08-15 22:58:11',''),(1931507736802377729,'测试管理员','0009','8ad9902aecba32e2','0',NULL,NULL,'2025-06-08 08:25:05','');
/*!40000 ALTER TABLE `sys_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_dept`
--

DROP TABLE IF EXISTS `user_dept`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_dept` (
                             `id` bigint NOT NULL,
                             `user_id` bigint DEFAULT NULL COMMENT '菜单ID',
                             `dept_id` bigint DEFAULT NULL COMMENT '部门ID',
                             PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户部门关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_dept`
--

LOCK TABLES `user_dept` WRITE;
/*!40000 ALTER TABLE `user_dept` DISABLE KEYS */;
INSERT INTO `user_dept` VALUES (1921222973567004674,1,1920852258716090369),(1931486390676574209,1691464305255497730,1920852629505146881),(1931507736865292291,1931507736802377729,1920849284325335042);
/*!40000 ALTER TABLE `user_dept` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_organ`
--

DROP TABLE IF EXISTS `user_organ`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_organ` (
                              `id` bigint NOT NULL,
                              `user_id` bigint DEFAULT NULL COMMENT '菜单ID',
                              `organ_id` bigint DEFAULT NULL COMMENT '机构ID',
                              PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户机构关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_organ`
--

LOCK TABLES `user_organ` WRITE;
/*!40000 ALTER TABLE `user_organ` DISABLE KEYS */;
INSERT INTO `user_organ` VALUES (1921222973541838850,1,1920449835254136833),(1921222973550227457,1,1920449723547238401),(1931486390655602690,1691464305255497730,1920449835254136833),(1931507736865292290,1931507736802377729,1920449835254136833);
/*!40000 ALTER TABLE `user_organ` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'layuimini_admin'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-11-29 17:38:59
