@echo off
title Admin-Server
@REM 启动应用并指定配置文件
java -Dfile.encoding=utf-8 -jar  laymini-admin-0.0.1.jar --spring.profiles.active=prod
@pause