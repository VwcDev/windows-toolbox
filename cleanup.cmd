@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: cleanup.cmd [--dry-run]
:: Removes temp junk that Windows never cleans up by itself:
::   - your %TEMP%
::   - C:\Windows\Temp                     (admin)
::   - Windows Update download cache       (admin)
::   - crash dumps / WER reports
::   - DirectX shader cache
:: Files in use are skipped. Nothing personal is touched and the
:: recycle bin is left alone.

set "DRY=0"
if /i "%~1"=="--dry-run" set "DRY=1"

net session >nul 2>&1
if errorlevel 1 (set "ADMIN=0") else (set "ADMIN=1")
if "%ADMIN%"=="0" echo [i] not running as admin - system folders will be skipped
echo.

set /a TOTAL=0
call :clean "%TEMP%"                                        "user temp"
call :clean "%LOCALAPPDATA%\CrashDumps"                     "crash dumps"
call :clean "%LOCALAPPDATA%\D3DSCache"                      "shader cache"
call :clean "%LOCALAPPDATA%\Microsoft\Windows\WER"          "error reports (user)"

if "%ADMIN%"=="1" (
    call :clean "%SystemRoot%\Temp"                          "windows temp"
    call :clean "%ProgramData%\Microsoft\Windows\WER"        "error reports (system)"
    if "%DRY%"=="0" net stop wuauserv >nul 2>&1
    call :clean "%SystemRoot%\SoftwareDistribution\Download" "update cache"
    if "%DRY%"=="0" net start wuauserv >nul 2>&1
)

echo.
if "%DRY%"=="1" (
    echo  ~!TOTAL! MB can be freed. run without --dry-run to clean.
) else (
    echo  freed ~!TOTAL! MB
)
exit /b 0

:: ---------------------------------------------------------------
:clean
set "DIR=%~1"
if not exist "%DIR%\" exit /b
set "MB=0"
for /f %%m in ('powershell -NoProfile -Command "[int]((Get-ChildItem -LiteralPath '%DIR%' -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum / 1MB)"') do set "MB=%%m"

if "%DRY%"=="1" (
    set "before=!MB!"
) else (
    del /f /s /q "%DIR%\*" >nul 2>&1
    for /d %%d in ("%DIR%\*") do rd /s /q "%%d" >nul 2>&1
    set "left=0"
    for /f %%m in ('powershell -NoProfile -Command "[int]((Get-ChildItem -LiteralPath '%DIR%' -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum / 1MB)"') do set "left=%%m"
    set /a before=MB-left
)

set "label=%~2                          "
echo   !label:~0,26! !before! MB
set /a TOTAL+=before
exit /b
