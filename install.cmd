@echo off
setlocal enabledelayedexpansion

REM Install tuelo-agent from GitHub Releases.
REM
REM Usage:
REM   curl -fsSL https://tuelo.app/install.cmd -o install.cmd && install.cmd && del install.cmd
REM   install.cmd --version 0.9.0

REM --- Parse arguments ---

set "VERSION="
:parse_args
if "%~1"=="" goto :args_done
if /i "%~1"=="--version" (
    set "VERSION=%~2"
    shift
    shift
    goto :parse_args
)
echo Unknown option: %~1
exit /b 1
:args_done

REM A PC that has Tuelo for Windows, which has the agent in it, is told so and left as it is: by the word its install
REM folder's release.txt says as its system or, with no release in place, the one beside its uninstaller, the whole word,
REM as install.ps1 reads it. One that is there and cannot be read ends the install, as nothing goes on without knowing

set "SYSTEM="
set "MARKER=%ProgramW6432%\Tuelo\release.txt"
if not exist "!MARKER!" if exist "%ProgramW6432%\Tuelo Releases" set "MARKER=%ProgramW6432%\Tuelo Uninstall\release.txt"
if exist "!MARKER!" (
    type "!MARKER!" >nul 2>&1 || goto :unreadable
    for /f "usebackq tokens=1,*" %%a in ("!MARKER!") do if "%%a"=="system" set "SYSTEM=%%b"
)
if "!SYSTEM!"=="windows-app-x86_64" (
    echo This PC has Tuelo, which has the Tuelo Agent in it. To update it, choose Update in Tuelo. To have the Tuelo Agent alone, remove Tuelo first.
    exit /b 1
)

goto :readable
:unreadable
echo ERROR: Could not read !MARKER!, so nothing was installed.
exit /b 1
:readable

REM --- Detect architecture ---

set "ARCH=x86_64"
if /i "%PROCESSOR_ARCHITECTURE%"=="ARM64" set "ARCH=arm_64"

REM Each fetch is asked for up to four times, 1, 2 and 4 seconds apart, as install.sh asks: curl asks again for no answer
REM and for a server in passing trouble, never for a file not published or a certificate not trusted. Each file must have
REM come, curl's end alone is not enough: told to ask again, curl 8.14.1 ends with 0 after a failure it asks nothing again
REM for. The archive's extraction finds half a one

set "AGAIN=--retry 3 --retry-max-time 60 --connect-timeout 10"

REM --- Get latest version if not specified ---

set "REPO=oviano/tuelo"
set "TMPDIR=%TEMP%\tuelo-install"
if exist "!TMPDIR!" rmdir /s /q "!TMPDIR!"
mkdir "!TMPDIR!"

REM The fetch stands in no if's block: cmd loses the 1 of an exit /b in a block inside another, where lines follow in
REM the outer one, and ends with 0, as if all went well
if not "!VERSION!"=="" goto :version_known
echo Fetching latest release...
curl -fsSL %AGAIN% "https://api.github.com/repos/%REPO%/releases/latest" -o "!TMPDIR!\release.json"
if !ERRORLEVEL! equ 0 dir "!TMPDIR!\release.json" >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo ERROR: Could not fetch latest release
    exit /b 1
)
for /f "tokens=2 delims=:," %%a in ('findstr /c:"\"tag_name\"" "!TMPDIR!\release.json"') do (
    set "TAG=%%~a"
    set "TAG=!TAG: =!"
    set "TAG=!TAG:"=!"
    set "VERSION=!TAG:v=!"
)
del "!TMPDIR!\release.json"
:version_known

if "!VERSION!"=="" (
    echo ERROR: Could not determine latest version
    exit /b 1
)

echo Installing tuelo-agent v!VERSION!...

REM --- Download tarball ---

set "ARCHIVE=tuelo-agent-!VERSION!-windows-!ARCH!.tar.gz"
set "URL=https://github.com/%REPO%/releases/download/v!VERSION!/!ARCHIVE!"

echo Downloading !URL!...
curl -fsSL %AGAIN% "!URL!" -o "!TMPDIR!\!ARCHIVE!"
if !ERRORLEVEL! equ 0 dir "!TMPDIR!\!ARCHIVE!" >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo ERROR: Download failed. Check the version and platform.
    echo Available releases: https://github.com/%REPO%/releases
    rmdir /s /q "!TMPDIR!"
    exit /b 1
)

REM --- Extract ---

tar xzf "!TMPDIR!\!ARCHIVE!" -C "!TMPDIR!"
if !ERRORLEVEL! neq 0 (
    echo ERROR: Extraction failed
    rmdir /s /q "!TMPDIR!"
    exit /b 1
)

REM --- Run local installer ---

if not exist "!TMPDIR!\install-windows.cmd" (
    echo ERROR: install-windows.cmd not found in tarball
    rmdir /s /q "!TMPDIR!"
    exit /b 1
)

call "!TMPDIR!\install-windows.cmd"
set "INSTALL_RESULT=!ERRORLEVEL!"

REM --- Clean up ---

rmdir /s /q "!TMPDIR!"
exit /b !INSTALL_RESULT!
