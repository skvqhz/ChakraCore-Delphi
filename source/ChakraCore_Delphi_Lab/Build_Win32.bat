@echo off
setlocal
cd /d "%~dp0"
set "LAB_DCC=dcc32.exe"
where dcc32.exe >nul 2>nul
if errorlevel 1 (
  if defined BDS if exist "%BDS%\bin\dcc32.exe" set "LAB_DCC=%BDS%\bin\dcc32.exe"
)
if not exist "bin\Win32" mkdir "bin\Win32"
if not exist "build\Win32" mkdir "build\Win32"
"%LAB_DCC%" -B -Q -NSSystem;Winapi -U"src" -E"bin\Win32" -N0"build\Win32" ChakraLab.dpr
if errorlevel 1 (
  echo Build failed. Open ChakraLab.dpr in Delphi and select Win32.
  echo Or run this file from the RAD Studio Command Prompt.
  exit /b 1
)
echo Built bin\Win32\ChakraLab.exe
exit /b 0
