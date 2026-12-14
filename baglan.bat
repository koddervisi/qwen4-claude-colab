@echo off
chcp 65001 >nul
title Yazilimci Dervis - Qwen4-35B + Claude Code
powershell -NoLogo -ExecutionPolicy Bypass -File "%~dp0baglan.ps1"
if %errorlevel% neq 0 pause
