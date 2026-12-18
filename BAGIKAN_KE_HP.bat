@echo off
title INVENTRA POLINELA - Bagikan Aplikasi ke HP
cls
echo ========================================================
echo  Menyiapkan Server Download APK untuk HP Kamu & Dosen
echo ========================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\server.ps1"
pause

