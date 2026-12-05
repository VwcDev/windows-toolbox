@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: dev-setup.cmd [packages.txt]
:: Installs a dev machine from a plain list of winget IDs.
:: Already-installed packages are skipped. Edit packages.txt
:: (one ID per line, # for comments) to make it yours.

where winget >nul 2>&1 || (
    echo winget not found. install "App Installer" from the Microsoft Store first.
    exit /b 1
)

set "LIST=%~1"
if "%LIST%"=="" set "LIST=%~dp0packages.txt"
if not exist "%LIST%" (
    echo list not found: %LIST%
    exit /b 1
)

set /a n=0, ok=0, skip=0, fail=0
for /f "usebackq eol=# tokens=1" %%p in ("%LIST%") do set /a n+=1

echo installing from %LIST%  ^(%n% packages^)
echo.

set /a i=0
for /f "usebackq eol=# tokens=1" %%p in ("%LIST%") do (
    set /a i+=1
    winget list -e --id %%p --accept-source-agreements >nul 2>&1
    if !errorlevel! equ 0 (
        echo [!i!/%n%] %%p - already installed
        set /a skip+=1
    ) else (
        echo [!i!/%n%] %%p - installing...
        winget install -e --id %%p --silent --accept-package-agreements --accept-source-agreements >nul 2>&1
        if !errorlevel! equ 0 (
            set /a ok+=1
        ) else (
            echo         failed ^(exit !errorlevel!^)
            set /a fail+=1
        )
    )
)

echo.
echo installed: %ok%   skipped: %skip%   failed: %fail%
if %fail% gtr 0 echo re-run as admin or install the failed ones by hand: winget install -e --id ^<id^>
exit /b 0
