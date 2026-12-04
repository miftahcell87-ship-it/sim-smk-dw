@echo off
title SIM-SMK SAS - Database Backup
echo Memulai backup database PostgreSQL SIM-SMK SAS...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0backup_database.ps1"
pause
