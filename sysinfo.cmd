@echo off
setlocal

:: sysinfo.cmd [--copy]
:: One-screen hardware/OS summary. Handy when someone asks
:: "what are your specs" - use --copy to put it on the clipboard.

set "OUT=%TEMP%\sysinfo-%RANDOM%.txt"

powershell -NoProfile -Command ^
  "$os  = Get-CimInstance Win32_OperatingSystem;" ^
  "$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1;" ^
  "$cs  = Get-CimInstance Win32_ComputerSystem;" ^
  "$gpu = Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notmatch 'Basic|Virtual|Remote' };" ^
  "$up  = (Get-Date) - $os.LastBootUpTime;" ^
  "$ip  = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -notmatch '^(127|169\.254)\.' } | Select-Object -ExpandProperty IPAddress;" ^
  "'';" ^
  "'  Machine  : {0} ({1} {2})' -f $env:COMPUTERNAME, $cs.Manufacturer, $cs.Model;" ^
  "'  OS       : {0} {1} build {2}' -f $os.Caption, $os.OSArchitecture, $os.BuildNumber;" ^
  "'  CPU      : {0} - {1}C/{2}T' -f $cpu.Name.Trim(), $cpu.NumberOfCores, $cpu.NumberOfLogicalProcessors;" ^
  "'  RAM      : {0:N1} GB total, {1:N1} GB free' -f ($cs.TotalPhysicalMemory/1GB), ($os.FreePhysicalMemory/1MB);" ^
  "foreach ($g in $gpu) { '  GPU      : {0} (driver {1})' -f $g.Name, $g.DriverVersion };" ^
  "Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object { '  Disk {0}  : {1:N0} GB free of {2:N0} GB' -f $_.DeviceID, ($_.FreeSpace/1GB), ($_.Size/1GB) };" ^
  "'  IPv4     : {0}' -f ($ip -join ', ');" ^
  "'  Uptime   : {0}d {1}h {2}m' -f $up.Days, $up.Hours, $up.Minutes;" ^
  "''" > "%OUT%"

type "%OUT%"
if /i "%~1"=="--copy" (
    clip < "%OUT%"
    echo   ^(copied to clipboard^)
)
del "%OUT%" >nul 2>&1
exit /b 0
