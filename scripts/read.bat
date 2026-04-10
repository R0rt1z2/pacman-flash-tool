@echo off
setlocal

set "SHOULD_PAUSE=0"
echo %CMDCMDLINE% | findstr /I /C:" /c " >nul && set "SHOULD_PAUSE=1"

set "SCRIPT_DIR=%~dp0"
set "ANTUMBRA=%SCRIPT_DIR%bin\antumbra.exe"
set "DA=%SCRIPT_DIR%bin\DA_MT6886.bin"
set "AUTH=%SCRIPT_DIR%bin\auth_sv6.auth"
set "PRELOADER_IMG=%SCRIPT_DIR%bin\preloader_raw.img"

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

if "%~1"=="" (
    set /p "PARTITION=Enter partition to read: "
) else (
    set "PARTITION=%~1"
)

if "%PARTITION%"=="" (
    echo Error: partition is required. >&2
    echo Usage: %~nx0 ^<partition^> [output_file] >&2
    if "%SHOULD_PAUSE%"=="1" pause
    exit /b 1
)

if "%~2"=="" (
    set /p "OUTPUT_FILE=Enter output file [default: %PARTITION%.bin]: "
    if "%OUTPUT_FILE%"=="" set "OUTPUT_FILE=%PARTITION%.bin"
) else (
    set "OUTPUT_FILE=%~2"
)

"%ANTUMBRA%" -v upload --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%" "%PARTITION%" "%OUTPUT_FILE%"
if "%SHOULD_PAUSE%"=="1" pause