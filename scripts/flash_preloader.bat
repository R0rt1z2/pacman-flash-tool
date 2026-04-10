@echo off
setlocal

set "SHOULD_PAUSE=0"
echo %CMDCMDLINE% | findstr /I /C:" /c " >nul && set "SHOULD_PAUSE=1"

set "SCRIPT_DIR=%~dp0"
set "ANTUMBRA=%SCRIPT_DIR%bin\antumbra.exe"
set "DA=%SCRIPT_DIR%bin\DA_MT6886.bin"
set "AUTH=%SCRIPT_DIR%bin\auth_sv6.auth"
set "PRELOADER_IMG=%SCRIPT_DIR%bin\preloader_raw.img"

if not exist "%ANTUMBRA%" (
    echo Error: %ANTUMBRA% not found >&2
    if "%SHOULD_PAUSE%"=="1" pause
    exit /b 1
)

if not exist "%DA%" (
    echo Error: %DA% not found >&2
    if "%SHOULD_PAUSE%"=="1" pause
    exit /b 1
)

if not exist "%AUTH%" (
    echo Error: %AUTH% not found >&2
    if "%SHOULD_PAUSE%"=="1" pause
    exit /b 1
)

if not exist "%PRELOADER_IMG%" (
    echo Error: %PRELOADER_IMG% not found >&2
    if "%SHOULD_PAUSE%"=="1" pause
    exit /b 1
)

echo Flashing preloader from %PRELOADER_IMG%...
"%ANTUMBRA%" -v download --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%" preloader "%PRELOADER_IMG%" %*
if errorlevel 1 (
    if "%SHOULD_PAUSE%"=="1" pause
    exit /b 1
)

echo Flashing preloader_backup from %PRELOADER_IMG%...
"%ANTUMBRA%" -v download --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%" preloader_backup "%PRELOADER_IMG%" %*
if errorlevel 1 (
    if "%SHOULD_PAUSE%"=="1" pause
    exit /b 1
)

echo Rebooting device...
"%ANTUMBRA%" -v reboot --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%" %*
if errorlevel 1 (
    if "%SHOULD_PAUSE%"=="1" pause
    exit /b 1
)

echo Done.
if "%SHOULD_PAUSE%"=="1" pause