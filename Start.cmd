@echo off
setlocal
pushd "%~dp0" || exit /b 1
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -File "%~dp0scripts\Setup.ps1"
set RESULT=%ERRORLEVEL%
if not "%RESULT%"=="0" echo Setup did not complete. See docs\setup.md for managed devices.
popd
pause
exit /b %RESULT%
