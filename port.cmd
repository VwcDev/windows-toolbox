@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: port.cmd <port> [--kill]
:: Shows what's listening on / connected to a TCP or UDP port.
:: --kill ends those processes (asks first).
::
::   port 3000
::   port 30120 --kill

set "PORT=%~1"
if "%PORT%"=="" goto usage
echo %PORT%| findstr /r "^[0-9][0-9]*$" >nul || goto usage

set "PIDS= "
for /f "tokens=1,2,4,5" %%a in ('netstat -ano ^| findstr /r /c:":%PORT% "') do (
    set "local=%%b"
    if /i "%%a"=="UDP" (set "pid=%%c") else (set "pid=%%d")
    echo !local!| findstr /r /c:":%PORT%$" >nul && (
        echo !PIDS! | find " !pid! " >nul || set "PIDS=!PIDS!!pid! "
    )
)

if "%PIDS%"==" " (
    echo nothing on port %PORT%
    exit /b 0
)

echo.
echo   PID      PROCESS
echo   -------  ------------------------------
for %%p in (%PIDS%) do (
    set "name=?"
    for /f "tokens=1 delims=," %%n in ('tasklist /fi "pid eq %%p" /fo csv /nh 2^>nul') do set "name=%%~n"
    if "%%p"=="0" set "name=System Idle"
    set "col=%%p       "
    echo   !col:~0,7!  !name!
)
echo.

if /i not "%~2"=="--kill" exit /b 0

set /p "ok=kill these processes? [y/N] "
if /i not "%ok%"=="y" exit /b 0

for %%p in (%PIDS%) do (
    if %%p gtr 4 (
        taskkill /f /pid %%p >nul 2>&1 && (echo killed %%p) || (echo couldn't kill %%p - try as admin)
    )
)
exit /b 0

:usage
echo usage: %~n0 ^<port^> [--kill]
exit /b 1
