@echo off
rem Builds NetPulse Monitor.cmd (and NetPulseMonitorSvc.exe): drag src\build.ps1 onto this file, or just double-click it.
rem No administrator rights are needed (the build only writes next to the src folder).
set "NP_BUILD=%~1"
if "%NP_BUILD%"=="" set "NP_BUILD=%~dp0build.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%NP_BUILD%" -NoPause
echo.
pause
