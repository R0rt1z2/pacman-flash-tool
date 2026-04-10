@echo off
setlocal EnableExtensions EnableDelayedExpansion

set "AIO_INNER=0"
if /I "%~1"=="--_aio_inner" (
    set "AIO_INNER=1"
    shift
)

set "FORCE_NO_COLOR=0"
set "FORCE_ANSI=0"
set "FORCE_LEGACY=0"
if /I "%~1"=="--no-color" (
    set "FORCE_NO_COLOR=1"
    shift
)
if /I "%~1"=="--ansi" (
    set "FORCE_ANSI=1"
    shift
)
if /I "%~1"=="--legacy-color" (
    set "FORCE_LEGACY=1"
    shift
)

if "%AIO_INNER%"=="0" (
    echo %CMDCMDLINE% | findstr /I /C:" /c " >nul
    if not errorlevel 1 (
        start "" cmd /d /k ""%~f0" --_aio_inner"
        exit /b 0
    )
)

set "SCRIPT_DIR=%~dp0"
set "ANTUMBRA=%SCRIPT_DIR%bin\antumbra.exe"
set "DA=%SCRIPT_DIR%bin\DA_MT6886.bin"
set "AUTH=%SCRIPT_DIR%bin\auth_sv6.auth"
set "PRELOADER_IMG=%SCRIPT_DIR%bin\preloader_raw.img"
set "MTK_DRIVER_SETUP=%SCRIPT_DIR%bin\MTK Driver Setup.exe"
set "NOTICES_FILE=%SCRIPT_DIR%THIRD_PARTY_NOTICES.txt"

call :init_colors
call :check_common || goto :end

:menu
cls

if "!USE_LEGACY_COLOR!"=="1" color 0B
echo !C_INFO!Includes Penumbra by shomy and r0rt1z2.!C_RESET!
echo !C_INFO!See option 8 for licensing and third-party notices.!C_RESET!
echo.
if "!USE_LEGACY_COLOR!"=="1" color 0E
echo !C_WARN!On Windows, install MTK Driver Setup before using these tools.!C_RESET!
echo !C_WARN!If UsbDk is active on your system, uninstall/disable it first.!C_RESET!
echo.
if "!USE_LEGACY_COLOR!"=="1" color 0F
echo !C_HEADER!Choose action:!C_RESET!
echo 1^) Read partition
echo 2^) Flash partition
echo 3^) Reboot device
echo 4^) Flash preloader
echo 5^) Unlock bootloader
echo 6^) Relock bootloader
echo 7^) Install MTK Driver Setup
echo 8^) About and Licenses
echo 0^) Exit
set "CHOICE="
set /p "CHOICE=Selection: "
cls

if "%CHOICE%"=="1" cls & call :run_read & goto :after_action
if "%CHOICE%"=="2" cls & call :run_flash & goto :after_action
if "%CHOICE%"=="3" cls & call :run_reboot & call :cleanup_state & goto :after_action
if "%CHOICE%"=="4" cls & call :run_flash_preloader & call :cleanup_state & goto :after_action
if "%CHOICE%"=="5" cls & call :run_unlock_bootloader & call :cleanup_state & goto :after_action
if "%CHOICE%"=="6" cls & call :run_relock_bootloader & call :cleanup_state & goto :after_action
if "%CHOICE%"=="7" cls & call :run_mtk_driver_setup_info & goto :after_action
if "%CHOICE%"=="8" cls & call :run_show_notices & goto :after_action
if "%CHOICE%"=="0" goto :end

if "!USE_LEGACY_COLOR!"=="1" color 0C
echo !C_ERR!Invalid selection!C_RESET!
if "!USE_LEGACY_COLOR!"=="1" color 0F
pause
cls

goto :menu

:after_action
pause
cls

goto :menu

:cleanup_state
if exist ".antumbra_state" del /q ".antumbra_state"
exit /b 0

:run_read
set "PARTITION="
set "OUTPUT_FILE="
set /p "PARTITION=Partition to read: "
if "%PARTITION%"=="" (
    echo Error: partition is required
    exit /b 1
)
set /p "OUTPUT_FILE=Output file [default: %PARTITION%.bin]: "
if "%OUTPUT_FILE%"=="" set "OUTPUT_FILE=%PARTITION%.bin"
"%ANTUMBRA%" -v upload --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%" "%PARTITION%" "%OUTPUT_FILE%"
exit /b %errorlevel%

:run_flash
set "PARTITION="
set "INPUT_FILE="
set /p "PARTITION=Partition to flash: "
if "%PARTITION%"=="" (
    echo Error: partition is required
    exit /b 1
)
set /p "INPUT_FILE=Input file path: "
if "%INPUT_FILE%"=="" (
    echo Error: input file is required
    exit /b 1
)
if not exist "%INPUT_FILE%" (
    echo Error: %INPUT_FILE% not found
    exit /b 1
)
"%ANTUMBRA%" -v download --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%" "%PARTITION%" "%INPUT_FILE%"
exit /b %errorlevel%

:run_reboot
"%ANTUMBRA%" -v reboot --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%"
exit /b %errorlevel%

:run_flash_preloader
if not exist "%PRELOADER_IMG%" (
    echo Error: %PRELOADER_IMG% not found
    exit /b 1
)
"%ANTUMBRA%" -v download --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%" preloader "%PRELOADER_IMG%"
if errorlevel 1 exit /b 1
"%ANTUMBRA%" -v download --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%" preloader_backup "%PRELOADER_IMG%"
if errorlevel 1 exit /b 1
"%ANTUMBRA%" -v reboot --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%"
exit /b %errorlevel%

:run_unlock_bootloader
"%ANTUMBRA%" -v seccfg --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%" unlock
if errorlevel 1 exit /b 1
"%ANTUMBRA%" -v reboot --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%"
exit /b %errorlevel%

:run_relock_bootloader
"%ANTUMBRA%" -v seccfg --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%" lock
if errorlevel 1 exit /b 1
"%ANTUMBRA%" -v reboot --da "%DA%" --auth "%AUTH%" --pl "%PRELOADER_IMG%"
exit /b %errorlevel%

:run_mtk_driver_setup_info
echo MTK Driver Setup is required on Windows for proper device detection.
echo If UsbDk is currently installed/active, uninstall or disable it first.

if not exist "%MTK_DRIVER_SETUP%" (
    echo Error: %MTK_DRIVER_SETUP% not found
    exit /b 1
)

echo Launching:
echo %MTK_DRIVER_SETUP%
echo If prompted, allow administrator privileges.
start "" /wait "%MTK_DRIVER_SETUP%"
if errorlevel 1 (
    echo MTK Driver Setup failed or was canceled.
    exit /b 1
)

echo MTK Driver Setup finished.
exit /b 0

:run_show_notices
if not exist "%NOTICES_FILE%" (
    echo Error: %NOTICES_FILE% not found
    exit /b 1
)

cls
type "%NOTICES_FILE%"
echo.
echo.
exit /b 0

:check_common
if not exist "%ANTUMBRA%" (
    if "!USE_LEGACY_COLOR!"=="1" color 0C
    echo !C_ERR!Error: %ANTUMBRA% not found!C_RESET!
    if "!USE_LEGACY_COLOR!"=="1" color 0F
    pause
    exit /b 1
)
if not exist "%DA%" (
    if "!USE_LEGACY_COLOR!"=="1" color 0C
    echo !C_ERR!Error: %DA% not found!C_RESET!
    if "!USE_LEGACY_COLOR!"=="1" color 0F
    pause
    exit /b 1
)
if not exist "%AUTH%" (
    if "!USE_LEGACY_COLOR!"=="1" color 0C
    echo !C_ERR!Error: %AUTH% not found!C_RESET!
    if "!USE_LEGACY_COLOR!"=="1" color 0F
    pause
    exit /b 1
)
exit /b 0

:init_colors
set "C_RESET="
set "C_HEADER="
set "C_INFO="
set "C_WARN="
set "C_ERR="
set "USE_LEGACY_COLOR=1"
set "USE_ANSI_COLOR=1"

if "%FORCE_NO_COLOR%"=="1" set "USE_LEGACY_COLOR=0"
if "%FORCE_NO_COLOR%"=="1" set "USE_ANSI_COLOR=0"
if "%FORCE_LEGACY%"=="1" set "USE_ANSI_COLOR=0"

if "%USE_ANSI_COLOR%"=="1" (
    for /f %%e in ('echo prompt $E^| cmd') do set "ESC=%%e"
    set "C_RESET=!ESC![0m"
    set "C_HEADER=!ESC![96m"
    set "C_INFO=!ESC![94m"
    set "C_WARN=!ESC![93m"
    set "C_ERR=!ESC![91m"
    set "USE_LEGACY_COLOR=0"
)

if "%FORCE_LEGACY%"=="1" set "USE_LEGACY_COLOR=1"

exit /b 0

:end
endlocal
pause