@echo off
setlocal EnableExtensions

:: netfix.cmd
:: The usual "internet is broken" sequence in one go:
:: flush DNS, renew DHCP lease, reset Winsock and the TCP/IP stack.
:: Needs admin. A reboot is required for the Winsock/IP reset.

net session >nul 2>&1
if errorlevel 1 (
    echo run this as administrator ^(right click - Run as administrator^)
    pause
    exit /b 1
)

echo This will drop your connection for a few seconds and reset
echo Winsock + TCP/IP settings. Static IPs / custom DNS are kept.
set /p "ok=continue? [y/N] "
if /i not "%ok%"=="y" exit /b 0

echo.
echo [1/5] flushing DNS cache
ipconfig /flushdns >nul
echo [2/5] releasing DHCP lease
ipconfig /release >nul 2>&1
echo [3/5] renewing DHCP lease
ipconfig /renew >nul 2>&1
echo [4/5] resetting Winsock
netsh winsock reset >nul
echo [5/5] resetting TCP/IP stack
netsh int ip reset "%TEMP%\netfix-ip-reset.log" >nul

echo.
echo done. restart the PC to finish the reset.
set /p "rb=restart now? [y/N] "
if /i "%rb%"=="y" shutdown /r /t 5 /c "netfix: restarting to finish network reset"
exit /b 0
