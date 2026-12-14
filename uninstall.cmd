@echo off

REM Uninstall the Tuelo agent on Windows: uninstall.ps1, fetched beside this file when run alone, runs the uninstall
REM Tuelo's entry in Windows' Apps list names.
REM
REM Usage:
REM   curl -fsSL https://raw.githubusercontent.com/oviano/tuelo/main/uninstall.cmd -o uninstall.cmd && uninstall.cmd && del uninstall.cmd

if not exist "%~dp0uninstall.ps1" (
    curl -fsSL https://raw.githubusercontent.com/oviano/tuelo/main/uninstall.ps1 -o "%~dp0uninstall.ps1"
    if errorlevel 1 (
        echo ERROR: Could not fetch uninstall.ps1
        exit /b 1
    )
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0uninstall.ps1"
exit /b %ERRORLEVEL%
