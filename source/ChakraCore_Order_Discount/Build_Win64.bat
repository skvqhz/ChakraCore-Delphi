@echo off
setlocal
cd /d "%~dp0"
set "DEMO_DCC=dcc64.exe"
where dcc64.exe >nul 2>nul
if errorlevel 1 (
  if exist "%ProgramFiles(x86)%\Embarcadero\RAD Studio\12.0\bin\rsvars.bat" call "%ProgramFiles(x86)%\Embarcadero\RAD Studio\12.0\bin\rsvars.bat"
)
if defined BDS if exist "%BDS%\bin\dcc64.exe" set "DEMO_DCC=%BDS%\bin\dcc64.exe"
if not exist "bin\Win64" mkdir "bin\Win64"
if not exist "build\Win64" mkdir "build\Win64"
"%DEMO_DCC%" -B -Q -NSSystem;Winapi -U"src" -E"bin\Win64" -N0"build\Win64" DiscountDemo.dpr
if errorlevel 1 goto failed
"%DEMO_DCC%" -B -Q -NSSystem;Winapi -U"src" -E"bin\Win64" -N0"build\Win64" DiscountTests.dpr
if errorlevel 1 goto failed
echo Built DiscountDemo.exe and DiscountTests.exe for Win64.
pause
exit /b 0
:failed
echo Build failed. Use Delphi XE5 or the RAD Studio Command Prompt.
pause
exit /b 1
