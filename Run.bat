@echo off
chcp 65001 >nul

set "SCRIPT_DIR=%~dp0"

call "%SCRIPT_DIR%Cast.bat"

call "%SCRIPT_DIR%Play.bat"