@echo off
setlocal
cd /d "%~dp0"
set "DEMO_DCC=dcc32.exe"
where dcc32.exe >nul 2>nul
if errorlevel 1 (
  if exist "%ProgramFiles(x86)%\Embarcadero\RAD Studio\12.0\bin\rsvars.bat" call "%ProgramFiles(x86)%\Embarcadero\RAD Studio\12.0\bin\rsvars.bat"
)
if defined BDS if exist "%BDS%\bin\dcc32.exe" set "DEMO_DCC=%BDS%\bin\dcc32.exe"
if not exist "bin\Win32" mkdir "bin\Win32"
if not exist "build\Win32" mkdir "build\Win32"
"%DEMO_DCC%" -B -Q -NSSystem;Winapi -U"src" -E"bin\Win32" -N0"build\Win32" DiscountDemo.dpr
if errorlevel 1 goto failed
"%DEMO_DCC%" -B -Q -NSSystem;Winapi -U"src" -E"bin\Win32" -N0"build\Win32" DiscountTests.dpr
if errorlevel 1 goto failed
echo Built DiscountDemo.exe and DiscountTests.exe for Win32.
pause
exit /b 0
:failed
echo Build failed. Use Delphi XE5 or the RAD Studio Command Prompt.
pause
exit /b 1
