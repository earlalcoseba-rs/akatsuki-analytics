@echo off
setlocal
pushd "%~dp0" || exit /b 1
if exist "%~dp0scripts\Setup.ps1" goto run
echo The kit files are missing. Extract the whole ZIP first, then open Start.cmd in the extracted folder.
popd
pause
exit /b 1
:run
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -File "%~dp0scripts\Setup.ps1"
set RESULT=%ERRORLEVEL%
if not "%RESULT%"=="0" echo Setup did not complete. If Windows says that running scripts is disabled, see "Scripts are blocked" in docs\setup.md.
popd
pause
exit /b %RESULT%
